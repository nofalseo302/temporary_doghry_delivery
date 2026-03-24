import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../core/services/location_service.dart';
import '../../../core/services/navigation_camera_controller.dart';
import '../data/repositories/directions_repo.dart';
import 'map_state.dart';

/// Callback type for getting localized strings
typedef LocalizedStringsGetter = ({
  String yourLocation,
  String youAreHere,
  String pickupLocation,
  String pickupCustomer,
  String destinationLocation,
  String tripDestination,
  String usingDefaultLocation,
  String failedToStartLocationTracking,
  String failedToFetchRoute,
});

/// Map Cubit - manages all map state and business logic
///
/// IMPORTANT: Camera updates are handled by NavigationCameraController,
/// NOT in the UI build method. This prevents jitter and ensures smooth
/// navigation experience.
class MapCubit extends Cubit<MapState> {
  MapCubit({
    required this.locationService,
    required this.directionsRepo,
    NavigationCameraController? cameraController,
    LocalizedStringsGetter? getLocalizedStrings,
  })  : _cameraController = cameraController ?? NavigationCameraController(),
        _localizedStrings = getLocalizedStrings,
        super(MapState.initial()) {
    // NOTE: Location listeners are set up in HomeScreen.initState()
    // This ensures proper cleanup and prevents duplicate listeners
    // V2 LocationService uses addListener() instead of onLocationUpdate callback
  }

  final LocationService locationService;
  final DirectionsRepository directionsRepo;
  final NavigationCameraController _cameraController;
  LocalizedStringsGetter? _localizedStrings;
  
  // Cache for delivery icons with different bearings (to avoid recreating on every update)
  final Map<int, BitmapDescriptor> _driverIconCache = {}; // Key: bearing rounded to nearest 5 degrees

  // ─── Public Getters ───────────────────────────────────────────────────────

  /// Get the camera controller for use in MapView
  NavigationCameraController get cameraController => _cameraController;

  /// Check if camera is following delivery
  bool get isFollowingCamera => _cameraController.isFollowing;

  // Default localized strings (fallback to English)
  LocalizedStringsGetter get _strings => _localizedStrings ?? (
    yourLocation: 'Your Location',
    youAreHere: 'You are here',
    pickupLocation: 'Pickup Location',
    pickupCustomer: 'Pickup Customer',
    destinationLocation: 'Destination Location',
    tripDestination: 'Trip Destination',
    usingDefaultLocation: 'Using default location',
    failedToStartLocationTracking: 'Failed to start location tracking',
    failedToFetchRoute: 'Failed to fetch route',
  );

  /// Update localized strings (called from widget when context is available)
  void updateLocalizedStrings(LocalizedStringsGetter strings) {
    _localizedStrings = strings;
    _updateMarkers(); // Recreate markers with new strings
  }

  void setMapReady() => emit(state.copyWith(isMapReady: true));

  // ─── Initialization Methods ──
  Future<void> _loadDriverIcon() async {
    // Pre-create default delivery icon (without bearing) for cache
    await _createDriverMarkerWithArrow(
      bearing: null,
      size: 40.0,
    );
    _updateMarkers();
  }

  /// Create delivery marker with arrow pointing in direction of movement
  /// bearing: Direction in degrees (0-360), null = no arrow
  Future<BitmapDescriptor> _createDriverMarkerWithArrow({
    double? bearing,
    required double size,
  }) async {
    // Round bearing to nearest 5 degrees for caching
    final cacheKey = bearing != null ? ((bearing / 5).round() * 5).toInt() : -1;
    
    // Check cache first
    if (_driverIconCache.containsKey(cacheKey)) {
      return _driverIconCache[cacheKey]!;
    }

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final center = Offset(size, size);
    
    // Draw outer circle (blue background)
    final outerPaint = Paint()
      ..color = Colors.blue
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, size * 0.5, outerPaint);
    
    // Draw inner circle (white)
    final innerPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, size * 0.35, innerPaint);
    
    // Draw arrow if bearing is provided
    if (bearing != null && bearing >= 0 && bearing <= 360) {
      final arrowPaint = Paint()
        ..color = Colors.blue
        ..style = PaintingStyle.fill;
      
      // Convert bearing to radians (bearing is 0-360, 0 = North)
      // Arrow should point in the direction of movement
      final bearingRad = (bearing * math.pi / 180.0);
      
      // Arrow points upward by default (0° = North)
      // Arrow tip is at the top, pointing in the direction of bearing
      final arrowLength = size * 0.5; // Longer arrow for better visibility
      final arrowWidth = size * 0.25; // Wider arrow base
      
      // Create arrow path (triangle pointing up)
      final arrowPath = Path();
      
      // Arrow tip (pointing in direction of bearing)
      final tipX = center.dx + arrowLength * math.sin(bearingRad);
      final tipY = center.dy - arrowLength * math.cos(bearingRad);
      
      // Arrow base left point (perpendicular to bearing direction)
      final baseLeftX = center.dx - arrowWidth * 0.5 * math.cos(bearingRad);
      final baseLeftY = center.dy - arrowWidth * 0.5 * math.sin(bearingRad);
      
      // Arrow base right point (perpendicular to bearing direction)
      final baseRightX = center.dx + arrowWidth * 0.5 * math.cos(bearingRad);
      final baseRightY = center.dy + arrowWidth * 0.5 * math.sin(bearingRad);
      
      arrowPath.moveTo(tipX, tipY);
      arrowPath.lineTo(baseLeftX, baseLeftY);
      arrowPath.lineTo(baseRightX, baseRightY);
      arrowPath.close();
      
      canvas.drawPath(arrowPath, arrowPaint);
    }

    final picture = recorder.endRecording();
    final imageSize = (size * 2).toInt();
    final image = await picture.toImage(imageSize, imageSize);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);

    final descriptor = BitmapDescriptor.fromBytes(bytes!.buffer.asUint8List());
    
    // Cache the icon
    _driverIconCache[cacheKey] = descriptor;
    
    // Limit cache size (keep last 72 icons = 360/5)
    if (_driverIconCache.length > 72) {
      final oldestKey = _driverIconCache.keys.first;
      _driverIconCache.remove(oldestKey);
    }
    
    return descriptor;
  }

  Future<void> initialize() async {
    emit(state.copyWith(isLoading: true));
    await _loadDriverIcon();
    try {
      final location = await locationService.getCurrentLocation();
      if (location != null) {
        emit(state.copyWith(
          driverLocation: location.position,
          cameraPosition: CameraPosition(target: location.position, zoom: 15.0),
          isLoading: false,
        ));
        _updateMarkers();
        await startLocationTracking();
      } else {
        const defaultLocation = LatLng(30.4697, 30.9390);
        emit(state.copyWith(
          driverLocation: defaultLocation,
          cameraPosition: const CameraPosition(target: LatLng(30.4697, 30.9390), zoom: 15.0),
          isLoading: false,
        ));
        _updateMarkers();
      }
    } catch (e) {
      const defaultLocation = LatLng(30.4697, 30.9390);
      emit(state.copyWith(
        driverLocation: defaultLocation,
        cameraPosition: const CameraPosition(target: LatLng(30.4697, 30.9390), zoom: 15.0),
        isLoading: false,
        errorMessage: _strings.usingDefaultLocation,
      ));
      _updateMarkers();
    }
  }

  // ─── Location Tracking Methods ──
  Future<void> startLocationTracking() async {
    if (locationService.isTracking) return;
    final success = await locationService.startTracking();
    if (!success) {
      emit(state.copyWith(errorMessage: _strings.failedToStartLocationTracking));
    }
  }

  void stopLocationTracking() {
    locationService.stopTracking();
  }

  void _handleLocationUpdate(EnhancedLocation location) {
    // Use smoothed position if available for better accuracy
    final position = location.smoothedPosition ?? location.position;
    
    // Get bearing from location if available
    final bearing = location.bearing;
    
    emit(state.copyWith(
      driverLocation: position,
      driverBearing: bearing,
    ));
    // Update markers asynchronously
    _updateMarkers();
  }

  /// Public method to handle location update (called from HomeController)
  void handleLocationUpdate(EnhancedLocation location) {
    _handleLocationUpdate(location);
  }

  // ─── Trip Methods ──
  Future<void> setTripLocations({
    required LatLng pickup,
    required LatLng destination,
  }) async {
    emit(state.copyWith(
      pickupLocation: pickup,
      destinationLocation: destination,
      hasTripActive: true,
      hasArrivedAtPickup: false,
      isLoading: true,
    ));

    await _fetchAndDrawRoute(
      origin: state.driverLocation ?? pickup,
      destination: pickup,
      isToPickup: true,
    );
    _updateMarkers();
  }

  /// Restore trip route when app is reopened
  /// This method is called when a trip is loaded from cache
  Future<void> restoreTripRoute({
    required LatLng pickup,
    required LatLng destination,
    required bool hasArrivedAtPickup,
  }) async {
    emit(state.copyWith(
      pickupLocation: pickup,
      destinationLocation: destination,
      hasTripActive: true,
      hasArrivedAtPickup: hasArrivedAtPickup,
      isLoading: true,
    ));

    // Determine which route to draw based on whether delivery has arrived at pickup
    if (hasArrivedAtPickup) {
      // Driver was going to destination - draw route from current location to destination
      await _fetchAndDrawRoute(
        origin: state.driverLocation ?? pickup,
        destination: destination,
        isToPickup: false,
      );
    } else {
      // Driver was going to pickup - draw route from current location to pickup
      await _fetchAndDrawRoute(
        origin: state.driverLocation ?? pickup,
        destination: pickup,
        isToPickup: true,
      );
    }
    _updateMarkers();
  }

  Future<void> markArrivedAtPickup() async {
    if (!state.hasTripActive || state.destinationLocation == null) return;
    emit(state.copyWith(hasArrivedAtPickup: true, isLoading: true));
    await _fetchAndDrawRoute(
      origin: state.driverLocation ?? state.pickupLocation!,
      destination: state.destinationLocation!,
      isToPickup: false,
    );
    _updateMarkers();
  }
  
  /// Navigate to a stop location
  Future<void> navigateToStop(LatLng stopLocation) async {
    if (state.driverLocation == null) return;
    emit(state.copyWith(isLoading: true));
    await _fetchAndDrawRoute(
      origin: state.driverLocation!,
      destination: stopLocation,
      isToPickup: false,
    );
    _updateMarkers();
  }
  
  /// Navigate to final destination
  Future<void> navigateToDestination(LatLng destination) async {
    if (state.driverLocation == null) return;
    emit(state.copyWith(
      destinationLocation: destination,
      isLoading: true,
    ));
    await _fetchAndDrawRoute(
      origin: state.driverLocation!,
      destination: destination,
      isToPickup: false,
    );
    _updateMarkers();
  }

  void clearTrip() {
    emit(state.clearTrip());
    _updateMarkers();
  }

  // ─── Camera Methods ──
  Future<void> animateCameraToLocation(LatLng target) async {
    emit(state.copyWith(
      cameraPosition: CameraPosition(target: target, zoom: 17.0, tilt: 45.0),
    ));
    Future.delayed(const Duration(milliseconds: 300), () {
      if (state.cameraPosition?.target == target) {
        emit(state.copyWith(cameraPosition: null));
      }
    });
  }

  void setCameraMode(CameraMode mode) {
    emit(state.copyWith(cameraMode: mode));
  }

  // ─── Route Methods ──
  Future<void> _fetchAndDrawRoute({
    required LatLng origin,
    required LatLng destination,
    required bool isToPickup,
    bool useCache = true,
  }) async {
    final result = await directionsRepo.getDirections(
      origin: origin,
      destination: destination,
      useCache: useCache,
    );

    if (result.isSuccess && result.data != null) {
      final routeInfo = result.data!;
      final polyline = Polyline(
        polylineId: PolylineId(isToPickup ? 'route_to_pickup' : 'route_to_destination'),
        points: routeInfo.polylinePoints,
        color: isToPickup ? Colors.blue : Colors.green,
        width: 6,
        geodesic: true,
      );
      emit(state.copyWith(
        routePoints: routeInfo.polylinePoints,
        polylines: {polyline},
        isLoading: false,
        clearError: true,
      ));
    } else {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: result.error ?? _strings.failedToFetchRoute,
      ));
    }
  }

  // ─── Markers Methods ──
  Future<void> _updateMarkers() async {
    final Set<Marker> newMarkers = {};
    if (state.driverLocation != null) {
      // Create delivery icon with arrow pointing in direction of movement
      final driverIcon = await _createDriverMarkerWithArrow(
        bearing: state.driverBearing,
        size: 50.0, // Increased size for better visibility
      );
      
      newMarkers.add(
        Marker(
          markerId: const MarkerId('delivery'),
          position: state.driverLocation!,
          icon: driverIcon,
          anchor: const Offset(0.5, 0.5), // Center the marker on the location
          infoWindow: InfoWindow(title: _strings.yourLocation, snippet: _strings.youAreHere),
        ),
      );
    }

    if (state.hasTripActive && !state.hasArrivedAtPickup && state.pickupLocation != null) {
      newMarkers.add(
        Marker(
          markerId: const MarkerId('pickup'),
          position: state.pickupLocation!,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
          infoWindow: InfoWindow(title: _strings.pickupLocation, snippet: _strings.pickupCustomer),
        ),
      );
    }

    if (state.hasTripActive && state.destinationLocation != null) {
      newMarkers.add(
        Marker(
          markerId: const MarkerId('destination'),
          position: state.destinationLocation!,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
          infoWindow: InfoWindow(title: _strings.destinationLocation, snippet: _strings.tripDestination),
        ),
      );
    }

    // Always emit to ensure markers are updated
    emit(state.copyWith(markers: newMarkers));
  }

  @override
  Future<void> close() {
    locationService.dispose();
    directionsRepo.dispose();
    return super.close();
  }
}
