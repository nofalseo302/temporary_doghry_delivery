import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';

/// ============================================================================
/// NAVIGATION CAMERA CONTROLLER
/// ============================================================================
/// Production-ready camera controller for delivery/navigation apps.
///
/// BEHAVIOR (Simulates Google Maps Navigation):
/// - Driver location ALWAYS stays visible and centered
/// - Map moves smoothly with delivery
/// - Camera tilted at 60°, zoomed at 17.5-18
/// - Bearing calculated from movement direction
/// - Forward offset shows road ahead
///
/// FEATURES:
/// - Single Geolocator subscription (no conflicts)
/// - Throttled updates (distance + time based)
/// - Auto-follow with manual override
/// - Smooth camera animations
/// - No UI thread blocking
/// ============================================================================

/// Callback for location updates
typedef OnLocationUpdate = void Function(LatLng position, double? bearing, double? speed);

/// Navigation camera controller with auto-follow and smooth animations
class NavigationCameraController {
  GoogleMapController? _mapController;

  // ============================================================================
  // CAMERA SETTINGS (Google Maps Navigation style)
  // ============================================================================
  static const double navigationZoom = 17.5;
  static const double navigationTilt = 60.0;
  static const double forwardOffsetMeters = 30.0; // Show road ahead
  static const Duration animationDuration = Duration(milliseconds: 500);

  // ============================================================================
  // THROTTLING SETTINGS
  // ============================================================================
  static const double minDistanceMeters = 5.0; // Minimum 5 meters before update
  static const Duration minTimeInterval = Duration(seconds: 2); // Or every 2 seconds
  static const double bearingChangeThreshold = 5.0; // Minimum bearing change in degrees

  // ============================================================================
  // STATE
  // ============================================================================
  bool _isAutoFollowEnabled = true;
  bool _isUserInteracting = false;
  bool _isDisposed = false;

  // Position tracking
  LatLng? _currentPosition;
  LatLng? _previousPosition;
  LatLng? _lastCameraPosition;
  double _currentBearing = 0.0;
  double _lastAppliedBearing = 0.0;
  DateTime? _lastUpdateTime;

  // Geolocator subscription (SINGLE subscription)
  StreamSubscription<Position>? _positionSubscription;

  // External listeners
  final List<OnLocationUpdate> _locationListeners = [];

  // Auto-recenter timer
  Timer? _autoRecenterTimer;
  static const Duration autoRecenterDelay = Duration(seconds: 8);

  // ============================================================================
  // PUBLIC GETTERS
  // ============================================================================

  /// Whether auto-follow is currently enabled
  bool get isAutoFollowEnabled => _isAutoFollowEnabled && !_isUserInteracting;

  /// Current delivery position
  LatLng? get currentPosition => _currentPosition;

  /// Current bearing (direction of movement)
  double get currentBearing => _currentBearing;

  /// Whether the controller has a map attached
  bool get isAttached => _mapController != null;

  // ============================================================================
  // INITIALIZATION
  // ============================================================================

  /// Attach to a GoogleMapController
  /// Call this in GoogleMap.onMapCreated
  void attachMap(GoogleMapController controller) {
    _mapController = controller;

    // If we already have a position, move camera there
    if (_currentPosition != null && _isAutoFollowEnabled) {
      _updateCamera(animate: false);
    }
  }

  /// Detach from map controller
  void detachMap() {
    _mapController = null;
  }

  /// Start listening to location updates
  /// IMPORTANT: This creates the ONLY Geolocator subscription
  Future<bool> startLocationUpdates() async {
    if (_positionSubscription != null) {
      // Already listening
      return true;
    }

    // Check permissions
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return false;
      }
    }
    if (permission == LocationPermission.deniedForever) {
      return false;
    }

    // Configure location settings for navigation
    final locationSettings = AndroidSettings(
      accuracy: LocationAccuracy.bestForNavigation,
      distanceFilter: 0, // We handle filtering ourselves
      forceLocationManager: false,
      intervalDuration: const Duration(milliseconds: 500),
    );

    // Start the SINGLE position stream
    _positionSubscription = Geolocator.getPositionStream(
      locationSettings: locationSettings,
    ).listen(
      _onPositionUpdate,
      onError: (error) {
        debugPrint('Location error: $error');
      },
      cancelOnError: false,
    );

    return true;
  }

  /// Stop location updates
  void stopLocationUpdates() {
    _positionSubscription?.cancel();
    _positionSubscription = null;
  }

  /// Add a listener for location updates
  void addLocationListener(OnLocationUpdate listener) {
    _locationListeners.add(listener);
  }

  /// Remove a location listener
  void removeLocationListener(OnLocationUpdate listener) {
    _locationListeners.remove(listener);
  }

  // ============================================================================
  // LOCATION UPDATE HANDLING
  // ============================================================================

  /// Handle position update from Geolocator
  void _onPositionUpdate(Position position) {
    if (_isDisposed) return;

    final newPosition = LatLng(position.latitude, position.longitude);

    // Store previous position for bearing calculation
    _previousPosition = _currentPosition;
    _currentPosition = newPosition;

    // Calculate bearing from movement
    if (_previousPosition != null) {
      final calculatedBearing = calculateBearing(_previousPosition!, newPosition);

      // Only update bearing if we moved enough (reduces jitter)
      final distance = calculateDistance(_previousPosition!, newPosition);
      if (distance > 2.0) { // Only update bearing if moved > 2 meters
        _currentBearing = _smoothBearing(_currentBearing, calculatedBearing);
      }
    } else if (position.heading >= 0) {
      // Use GPS heading for first position
      _currentBearing = position.heading;
    }

    // Notify external listeners
    for (final listener in _locationListeners) {
      listener(newPosition, _currentBearing, position.speed);
    }

    // Update camera if auto-follow is enabled and conditions are met
    if (_isAutoFollowEnabled && !_isUserInteracting) {
      _throttledCameraUpdate(newPosition);
    }
  }

  /// Throttled camera update - prevents too frequent updates
  void _throttledCameraUpdate(LatLng newPosition) {
    final now = DateTime.now();

    // Check if we should update based on time
    bool shouldUpdateByTime = _lastUpdateTime == null ||
        now.difference(_lastUpdateTime!) >= minTimeInterval;

    // Check if we should update based on distance
    bool shouldUpdateByDistance = _lastCameraPosition == null ||
        calculateDistance(_lastCameraPosition!, newPosition) >= minDistanceMeters;

    // Check if bearing changed significantly
    bool shouldUpdateByBearing =
        (_lastAppliedBearing - _currentBearing).abs() > bearingChangeThreshold ||
        (360 - (_lastAppliedBearing - _currentBearing).abs()) < bearingChangeThreshold;

    // Update if ANY condition is met
    if (shouldUpdateByTime || shouldUpdateByDistance || shouldUpdateByBearing) {
      _updateCamera(animate: true);
      _lastUpdateTime = now;
    }
  }

  // ============================================================================
  // CAMERA CONTROL
  // ============================================================================

  /// Update camera to follow delivery
  Future<void> _updateCamera({bool animate = true}) async {
    if (_mapController == null || _currentPosition == null) return;

    // Calculate camera target with forward offset
    final target = _calculateForwardOffset(_currentPosition!, _currentBearing);

    final cameraPosition = CameraPosition(
      target: target,
      zoom: navigationZoom,
      tilt: navigationTilt,
      bearing: _currentBearing,
    );

    try {
      if (animate) {
        await _mapController!.animateCamera(
          CameraUpdate.newCameraPosition(cameraPosition),
        );
      } else {
        await _mapController!.moveCamera(
          CameraUpdate.newCameraPosition(cameraPosition),
        );
      }

      _lastCameraPosition = _currentPosition;
      _lastAppliedBearing = _currentBearing;
    } catch (e) {
      debugPrint('Camera update error: $e');
    }
  }

  /// Calculate position with forward offset (shows road ahead)
  LatLng _calculateForwardOffset(LatLng position, double bearing) {
    // Convert bearing to radians
    final bearingRad = bearing * math.pi / 180;

    // Earth radius in meters
    const earthRadius = 6371000.0;

    // Calculate offset (move camera target BEHIND delivery so delivery appears ahead)
    final latOffset = -forwardOffsetMeters * math.cos(bearingRad) / earthRadius * (180 / math.pi);
    final lngOffset = -forwardOffsetMeters * math.sin(bearingRad) /
        (earthRadius * math.cos(position.latitude * math.pi / 180)) * (180 / math.pi);

    return LatLng(
      position.latitude + latOffset,
      position.longitude + lngOffset,
    );
  }

  /// Smooth bearing transition to prevent camera spinning
  double _smoothBearing(double currentBearing, double newBearing) {
    // Calculate the shortest angle difference
    double diff = newBearing - currentBearing;

    // Normalize to -180 to 180
    while (diff > 180) diff -= 360;
    while (diff < -180) diff += 360;

    // Reject sudden large changes (likely GPS error)
    if (diff.abs() > 45) {
      return currentBearing;
    }

    // Apply smoothing (70% new value, 30% old value)
    final smoothed = currentBearing + diff * 0.7;

    // Normalize to 0-360
    return (smoothed + 360) % 360;
  }

  // ============================================================================
  // USER INTERACTION HANDLING
  // ============================================================================

  /// Call this when user starts interacting with map (pan/zoom gesture)
  void onUserInteractionStart() {
    _isUserInteracting = true;
    _isAutoFollowEnabled = false;
    _cancelAutoRecenterTimer();
  }

  /// Call this when camera becomes idle after user interaction
  void onCameraIdle() {
    if (_isUserInteracting) {
      _isUserInteracting = false;
      _startAutoRecenterTimer();
    }
  }

  /// Call this during camera movement
  void onCameraMove(CameraPosition position) {
    // Can be used for additional tracking if needed
  }

  /// Start timer to auto-recenter after user inactivity
  void _startAutoRecenterTimer() {
    _cancelAutoRecenterTimer();

    _autoRecenterTimer = Timer(autoRecenterDelay, () {
      if (!_isUserInteracting && !_isAutoFollowEnabled && !_isDisposed) {
        enableAutoFollow();
      }
    });
  }

  /// Cancel auto-recenter timer
  void _cancelAutoRecenterTimer() {
    _autoRecenterTimer?.cancel();
    _autoRecenterTimer = null;
  }

  /// Enable auto-follow mode (recenter on delivery)
  void enableAutoFollow() {
    _isAutoFollowEnabled = true;
    _isUserInteracting = false;
    _cancelAutoRecenterTimer();

    if (_currentPosition != null) {
      _updateCamera(animate: true);
    }
  }

  /// Disable auto-follow mode
  void disableAutoFollow() {
    _isAutoFollowEnabled = false;
  }

  /// Recenter camera on delivery position immediately
  Future<void> recenter() async {
    enableAutoFollow();
  }

  // ============================================================================
  // UTILITY FUNCTIONS
  // ============================================================================

  /// Calculate bearing between two points (in degrees, 0-360)
  static double calculateBearing(LatLng from, LatLng to) {
    final lat1 = from.latitude * math.pi / 180;
    final lat2 = to.latitude * math.pi / 180;
    final deltaLng = (to.longitude - from.longitude) * math.pi / 180;

    final y = math.sin(deltaLng) * math.cos(lat2);
    final x = math.cos(lat1) * math.sin(lat2) -
        math.sin(lat1) * math.cos(lat2) * math.cos(deltaLng);

    final bearing = math.atan2(y, x) * 180 / math.pi;

    // Normalize to 0-360
    return (bearing + 360) % 360;
  }

  /// Calculate distance between two points in meters (Haversine formula)
  static double calculateDistance(LatLng from, LatLng to) {
    const earthRadius = 6371000.0;

    final lat1 = from.latitude * math.pi / 180;
    final lat2 = to.latitude * math.pi / 180;
    final deltaLat = (to.latitude - from.latitude) * math.pi / 180;
    final deltaLng = (to.longitude - from.longitude) * math.pi / 180;

    final a = math.sin(deltaLat / 2) * math.sin(deltaLat / 2) +
        math.cos(lat1) * math.cos(lat2) *
        math.sin(deltaLng / 2) * math.sin(deltaLng / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));

    return earthRadius * c;
  }

  // ============================================================================
  // CLEANUP
  // ============================================================================

  /// Dispose all resources
  void dispose() {
    _isDisposed = true;
    stopLocationUpdates();
    _cancelAutoRecenterTimer();
    _locationListeners.clear();
    _mapController = null;
  }
}


/// ============================================================================
/// NAVIGATION MAP SCREEN - INTEGRATION EXAMPLE
/// ============================================================================
/// Complete example showing how to integrate NavigationCameraController
/// with a Google Maps widget for a delivery/navigation app.
/// ============================================================================

class NavigationMapScreen extends StatefulWidget {
  final LatLng? destination;
  final List<LatLng>? routePoints;

  const NavigationMapScreen({
    super.key,
    this.destination,
    this.routePoints,
  });

  @override
  State<NavigationMapScreen> createState() => _NavigationMapScreenState();
}

class _NavigationMapScreenState extends State<NavigationMapScreen>
    with WidgetsBindingObserver {

  // Camera controller instance
  final NavigationCameraController _cameraController = NavigationCameraController();

  // Map controller
  GoogleMapController? _mapController;

  // State
  LatLng? _driverPosition;
  double _driverBearing = 0;
  bool _isAutoFollowEnabled = true;
  bool _isInitialized = false;
  Set<Polyline> _polylines = {};
  Set<Marker> _markers = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeNavigation();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cameraController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Handle app lifecycle changes
    if (state == AppLifecycleState.resumed) {
      // Re-enable auto-follow when app comes to foreground
      if (_isAutoFollowEnabled) {
        _cameraController.enableAutoFollow();
      }
    }
  }

  /// Initialize navigation and start location tracking
  Future<void> _initializeNavigation() async {
    // Add listener for location updates
    _cameraController.addLocationListener(_onLocationUpdate);

    // Start location updates (SINGLE subscription)
    final started = await _cameraController.startLocationUpdates();

    if (started) {
      setState(() => _isInitialized = true);

      // Setup route if provided
      if (widget.routePoints != null && widget.routePoints!.isNotEmpty) {
        _setupRoute(widget.routePoints!);
      }

      // Setup destination marker if provided
      if (widget.destination != null) {
        _setupDestinationMarker(widget.destination!);
      }
    } else {
      // Handle permission denied
      _showPermissionDeniedDialog();
    }
  }

  /// Handle location updates
  void _onLocationUpdate(LatLng position, double? bearing, double? speed) {
    setState(() {
      _driverPosition = position;
      _driverBearing = bearing ?? _driverBearing;
      _isAutoFollowEnabled = _cameraController.isAutoFollowEnabled;
    });
  }

  /// Setup route polyline
  void _setupRoute(List<LatLng> routePoints) {
    setState(() {
      _polylines = {
        Polyline(
          polylineId: const PolylineId('navigation_route'),
          points: routePoints,
          color: Colors.blue,
          width: 5,
          patterns: const [],
        ),
      };
    });
  }

  /// Setup destination marker
  void _setupDestinationMarker(LatLng destination) {
    setState(() {
      _markers = {
        Marker(
          markerId: const MarkerId('destination'),
          position: destination,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
          infoWindow: const InfoWindow(title: 'Destination'),
        ),
      };
    });
  }

  /// Show permission denied dialog
  void _showPermissionDeniedDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Location Permission Required'),
        content: const Text('Please enable location permission to use navigation.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // ============================================================
          // GOOGLE MAP with proper event handlers
          // ============================================================
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: _driverPosition ?? const LatLng(0, 0),
              zoom: NavigationCameraController.navigationZoom,
              tilt: NavigationCameraController.navigationTilt,
            ),

            // Map created callback
            onMapCreated: (GoogleMapController controller) {
              _mapController = controller;
              _cameraController.attachMap(controller);
            },

            // IMPORTANT: Handle user interaction
            onCameraMoveStarted: () {
              // Detect if user is manually moving the map
              _cameraController.onUserInteractionStart();
              setState(() => _isAutoFollowEnabled = false);
            },

            // IMPORTANT: Handle camera movement
            onCameraMove: (CameraPosition position) {
              _cameraController.onCameraMove(position);
            },

            // IMPORTANT: Handle camera idle
            onCameraIdle: () {
              _cameraController.onCameraIdle();
            },

            // Map settings for navigation
            myLocationEnabled: true,
            myLocationButtonEnabled: false, // We use custom recenter button
            zoomControlsEnabled: false,
            compassEnabled: true,
            mapToolbarEnabled: false,
            buildingsEnabled: true,
            trafficEnabled: false,

            // Route and markers
            polylines: _polylines,
            markers: _markers,
          ),

          // ============================================================
          // TOP INFO BAR
          // ============================================================
          Positioned(
            top: MediaQuery.of(context).padding.top + 16,
            left: 16,
            right: 16,
            child: _buildInfoBar(),
          ),

          // ============================================================
          // RECENTER BUTTON (shows when auto-follow is disabled)
          // ============================================================
          if (!_isAutoFollowEnabled)
            Positioned(
              right: 16,
              bottom: 120,
              child: FloatingActionButton(
                heroTag: 'recenter',
                onPressed: () {
                  _cameraController.recenter();
                  setState(() => _isAutoFollowEnabled = true);
                },
                backgroundColor: Colors.white,
                child: const Icon(Icons.my_location, color: Colors.blue),
              ),
            ),

          // ============================================================
          // BOTTOM PANEL
          // ============================================================
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _buildBottomPanel(),
          ),
        ],
      ),
    );
  }

  /// Build info bar showing current status
  Widget _buildInfoBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(
            _isAutoFollowEnabled ? Icons.navigation : Icons.navigation_outlined,
            color: _isAutoFollowEnabled ? Colors.blue : Colors.grey,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _isAutoFollowEnabled ? 'Navigating' : 'Map moved - Tap to recenter',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: _isAutoFollowEnabled ? Colors.black : Colors.orange,
                  ),
                ),
                if (_driverPosition != null)
                  Text(
                    'Bearing: ${_driverBearing.toStringAsFixed(0)}°',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Build bottom panel with navigation info
  Widget _buildBottomPanel() {
    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        MediaQuery.of(context).padding.bottom + 16,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Current position info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Current Location',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
                Text(
                  _driverPosition != null
                      ? '${_driverPosition!.latitude.toStringAsFixed(5)}, ${_driverPosition!.longitude.toStringAsFixed(5)}'
                      : 'Waiting for GPS...',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          // End navigation button
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('End'),
          ),
        ],
      ),
    );
  }
}
