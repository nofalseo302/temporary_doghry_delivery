import 'dart:async';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:delivery/core/services/navigation/background_location_manager.dart';
import 'package:delivery/core/services/navigation/enhanced_camera_controller.dart';
import 'package:delivery/core/services/navigation/efficient_polyline_manager.dart';
import 'package:delivery/core/services/navigation/navigation_isolate_service.dart';
import 'package:delivery/core/helpers/debugging_helper.dart';

/// ============================================================================
/// NAVIGATION MANAGER
/// ============================================================================
/// High-level coordinator for the entire navigation system.
/// Integrates location tracking, camera control, and polyline management.
///
/// ARCHITECTURE:
/// ┌─────────────────────────────────────────────────────────────────┐
/// │                     NavigationManager                           │
/// │  (Coordinates all navigation components)                        │
/// ├─────────────────────────────────────────────────────────────────┤
/// │                                                                 │
/// │  ┌──────────────────┐  ┌───────────────────┐  ┌──────────────┐ │
/// │  │ BackgroundLocation│  │EnhancedCamera    │  │ Efficient    │ │
/// │  │ Manager          │──▶│Controller        │  │ Polyline     │ │
/// │  │                  │  │                   │  │ Manager      │ │
/// │  │ • GPS tracking   │  │ • Smooth follow   │  │ • Route viz  │ │
/// │  │ • Background     │  │ • Tilt/rotate     │  │ • Object pool│ │
/// │  │ • Single stream  │  │ • Auto-recenter   │  │ • Isolate    │ │
/// │  └──────────────────┘  └───────────────────┘  └──────────────┘ │
/// │           │                                          │         │
/// │           │         ┌───────────────────┐            │         │
/// │           └────────▶│ NavigationIsolate │◀───────────┘         │
/// │                     │ Service           │                      │
/// │                     │ • Off-thread calc │                      │
/// │                     │ • Route splitting │                      │
/// │                     └───────────────────┘                      │
/// └─────────────────────────────────────────────────────────────────┘
///
/// USAGE:
/// ```dart
/// // Initialize once at app startup
/// final navManager = NavigationManager();
/// await navManager.initialize();
///
/// // Attach map controller
/// void onMapCreated(GoogleMapController controller) {
///   navManager.attachMap(controller);
/// }
///
/// // Start navigation
/// await navManager.startNavigation(
///   routePoints: routeFromDirectionsAPI,
///   destination: destinationLatLng,
/// );
///
/// // In your widget build:
/// GoogleMap(
///   polylines: navManager.polylines,
///   markers: navManager.markers,
///   onCameraMoveStarted: navManager.onUserGesture,
///   onCameraIdle: navManager.onCameraIdle,
/// )
///
/// // Stop navigation
/// await navManager.stopNavigation();
/// ```
/// ============================================================================

/// Navigation status enum
enum NavigationStatus {
  idle,
  initializing,
  navigating,
  rerouting,
  paused,
  arrived,
  error,
}

/// Navigation event for listeners
class NavigationEvent {
  final NavigationEventType type;
  final dynamic data;
  final DateTime timestamp;

  NavigationEvent({
    required this.type,
    this.data,
  }) : timestamp = DateTime.now();
}

enum NavigationEventType {
  started,
  locationUpdate,
  routeProgress,
  offRoute,
  rerouting,
  arrived,
  stopped,
  error,
}

/// Callback types
typedef NavigationEventCallback = void Function(NavigationEvent event);
typedef ProgressCallback = void Function(double drivenMeters, double remainingMeters);

/// Main navigation manager - coordinates all navigation components
class NavigationManager {
  // Core services
  late final BackgroundLocationManager _locationManager;
  late final EnhancedNavigationCameraController _cameraController;
  late final EfficientPolylineManager _polylineManager;
  late final NavigationIsolateService _isolateService;

  // State
  NavigationStatus _status = NavigationStatus.idle;
  LatLng? _destination;
  LatLng? _currentLocation;
  List<LatLng> _fullRoute = [];
  int _furthestPointIndex = 0;
  double _drivenDistance = 0;
  double _remainingDistance = 0;

  // Listeners
  final List<NavigationEventCallback> _eventListeners = [];
  final List<ProgressCallback> _progressListeners = [];
  Function()? _locationListenerRemover;

  // Markers
  final Map<String, Marker> _markers = {};

  // Configuration
  static const double _arrivalThresholdMeters = 50.0;
  static const double _offRouteThresholdMeters = 30.0;

  // Initialization flag
  bool _isInitialized = false;

  // ============================================================================
  // PUBLIC GETTERS
  // ============================================================================

  /// Current navigation status
  NavigationStatus get status => _status;

  /// Whether navigation is active
  bool get isNavigating => _status == NavigationStatus.navigating;

  /// Whether manager is initialized
  bool get isInitialized => _isInitialized;

  /// Current delivery location
  LatLng? get currentLocation => _currentLocation;

  /// Navigation destination
  LatLng? get destination => _destination;

  /// Driven distance in meters
  double get drivenDistance => _drivenDistance;

  /// Remaining distance in meters
  double get remainingDistance => _remainingDistance;

  /// Progress percentage (0-100)
  double get progressPercentage {
    final total = _drivenDistance + _remainingDistance;
    if (total == 0) return 0;
    return (_drivenDistance / total) * 100;
  }

  /// Current polylines for GoogleMap widget
  Set<Polyline> get polylines => _polylineManager.polylines;

  /// Current markers for GoogleMap widget
  Set<Marker> get markers => _markers.values.toSet();

  /// Camera controller for advanced camera operations
  EnhancedNavigationCameraController get cameraController => _cameraController;

  // ============================================================================
  // INITIALIZATION
  // ============================================================================

  /// Initialize the navigation manager
  /// Call once at app startup
  Future<bool> initialize({
    LocationTrackingConfig? locationConfig,
  }) async {
    if (_isInitialized) {
      DebugHelper.logInfo('NavigationManager: Already initialized');
      return true;
    }

    try {
      DebugHelper.logInfo('NavigationManager: Initializing...');

      // Initialize isolate service first (used by other services)
      _isolateService = NavigationIsolateService();
      await _isolateService.initialize();

      // Initialize location manager
      _locationManager = BackgroundLocationManager.instance;
      final locationInitialized = await _locationManager.initialize(
        config: locationConfig,
      );
      if (!locationInitialized) {
        DebugHelper.logError('Failed to initialize location manager');
        return false;
      }

      // Initialize camera controller
      _cameraController = EnhancedNavigationCameraController();

      // Initialize polyline manager
      _polylineManager = EfficientPolylineManager();
      await _polylineManager.initialize();

      _isInitialized = true;
      DebugHelper.logInfo('NavigationManager: Initialized successfully');
      return true;
    } catch (e) {
      DebugHelper.logError('NavigationManager initialization failed', error: e);
      return false;
    }
  }

  /// Attach to a GoogleMapController
  /// Call this in GoogleMap.onMapCreated callback
  void attachMap(GoogleMapController controller) {
    _cameraController.attach(controller);
    DebugHelper.logInfo('NavigationManager: Map attached');
  }

  /// Detach from map
  void detachMap() {
    _cameraController.detach();
  }

  // ============================================================================
  // NAVIGATION CONTROL
  // ============================================================================

  /// Start navigation to a destination
  ///
  /// [routePoints] - List of LatLng points forming the route
  /// [destination] - Final destination
  /// [startTracking] - Whether to start location tracking (default: true)
  Future<bool> startNavigation({
    required List<LatLng> routePoints,
    required LatLng destination,
    bool startTracking = true,
  }) async {
    if (!_isInitialized) {
      DebugHelper.logError('NavigationManager: Not initialized');
      return false;
    }

    if (routePoints.isEmpty) {
      DebugHelper.logError('NavigationManager: Route is empty');
      return false;
    }

    try {
      _status = NavigationStatus.initializing;
      _destination = destination;
      _fullRoute = routePoints;
      _furthestPointIndex = 0;
      _drivenDistance = 0;

      // Calculate initial remaining distance
      _remainingDistance = await _isolateService.calculateRouteDistance(routePoints);

      // Set up polyline manager
      await _polylineManager.setRoute(routePoints);

      // Add destination marker
      _addDestinationMarker(destination);

      // Start location tracking if requested
      if (startTracking) {
        final trackingStarted = await _locationManager.startTracking(
          config: LocationTrackingConfig.navigation,
        );
        if (!trackingStarted) {
          DebugHelper.logError('Failed to start location tracking');
          _status = NavigationStatus.error;
          return false;
        }

        // Listen for location updates
        _locationListenerRemover = _locationManager.addListener(_onLocationUpdate);
      }

      // Set camera to navigation mode
      await _cameraController.setMode(CameraMode.navigation);

      _status = NavigationStatus.navigating;
      _emitEvent(NavigationEventType.started);

      DebugHelper.logInfo('NavigationManager: Navigation started');
      return true;
    } catch (e) {
      DebugHelper.logError('Failed to start navigation', error: e);
      _status = NavigationStatus.error;
      _emitEvent(NavigationEventType.error, data: e.toString());
      return false;
    }
  }

  /// Stop navigation
  Future<void> stopNavigation() async {
    if (_status == NavigationStatus.idle) return;

    DebugHelper.logInfo('NavigationManager: Stopping navigation');

    // Remove location listener
    _locationListenerRemover?.call();
    _locationListenerRemover = null;

    // Stop location tracking
    await _locationManager.stopTracking();

    // Clear polylines
    _polylineManager.clear();

    // Clear markers
    _markers.clear();

    // Reset state
    _status = NavigationStatus.idle;
    _destination = null;
    _fullRoute = [];
    _furthestPointIndex = 0;
    _drivenDistance = 0;
    _remainingDistance = 0;

    // Set camera to overview mode
    await _cameraController.setMode(CameraMode.overview);

    _emitEvent(NavigationEventType.stopped);
  }

  /// Pause navigation (keeps tracking but disables camera follow)
  void pauseNavigation() {
    if (_status != NavigationStatus.navigating) return;

    _status = NavigationStatus.paused;
    _cameraController.disableAutoFollow();
    DebugHelper.logInfo('NavigationManager: Navigation paused');
  }

  /// Resume navigation
  Future<void> resumeNavigation() async {
    if (_status != NavigationStatus.paused) return;

    _status = NavigationStatus.navigating;
    await _cameraController.recenter();
    DebugHelper.logInfo('NavigationManager: Navigation resumed');
  }

  /// Recenter camera on delivery
  Future<void> recenterCamera() async {
    await _cameraController.recenter();
  }

  /// Show full route overview
  Future<void> showRouteOverview() async {
    if (_fullRoute.isNotEmpty) {
      await _cameraController.showRoute(_fullRoute);
    }
  }

  // ============================================================================
  // GESTURE HANDLERS (pass to GoogleMap widget)
  // ============================================================================

  /// Call when user starts interacting with map
  void onUserGesture() {
    _cameraController.onUserGesture();
  }

  /// Call when camera becomes idle
  void onCameraIdle() {
    _cameraController.onCameraIdle();
  }

  // ============================================================================
  // EVENT LISTENERS
  // ============================================================================

  /// Add navigation event listener
  Function() addEventListener(NavigationEventCallback callback) {
    _eventListeners.add(callback);
    return () => _eventListeners.remove(callback);
  }

  /// Add progress listener (called with driven/remaining distances)
  Function() addProgressListener(ProgressCallback callback) {
    _progressListeners.add(callback);
    return () => _progressListeners.remove(callback);
  }

  // ============================================================================
  // PRIVATE METHODS
  // ============================================================================

  /// Handle location update from location manager
  void _onLocationUpdate(LocationData location) {
    _currentLocation = location.position;

    // Update camera
    _cameraController.updatePosition(
      position: location.position,
      bearing: location.bearing,
      speed: location.speed,
    );

    // Update route progress (run in background for large routes)
    _updateRouteProgress(location.position);

    // Emit location event
    _emitEvent(NavigationEventType.locationUpdate, data: location);
  }

  /// Update route progress based on current location
  Future<void> _updateRouteProgress(LatLng currentLocation) async {
    if (_fullRoute.isEmpty) return;

    try {
      // Use isolate for route splitting
      final result = await _isolateService.splitRoute(
        fullRoute: _fullRoute,
        currentLocation: currentLocation,
        previousFurthestIndex: _furthestPointIndex,
      );

      // Only update if progress changed
      if (result.furthestIndex > _furthestPointIndex) {
        _furthestPointIndex = result.furthestIndex;

        // Update polylines
        _polylineManager.updateProgress(
          currentLocation: currentLocation,
          furthestPointIndex: _furthestPointIndex,
        );

        // Calculate distances
        _drivenDistance = await _polylineManager.getDrivenDistance();
        _remainingDistance = await _polylineManager.getRemainingDistance();

        // Notify progress listeners
        _notifyProgressListeners();

        // Check if arrived
        if (_remainingDistance < _arrivalThresholdMeters) {
          _handleArrival();
        }
      }

      // Check if off-route
      _checkOffRoute(currentLocation, result.remainingPath);
    } catch (e) {
      DebugHelper.logError('Route progress update failed', error: e);
    }
  }

  /// Check if delivery is off-route
  void _checkOffRoute(LatLng currentLocation, List<LatLng> remainingPath) {
    if (remainingPath.isEmpty) return;

    // Find minimum distance to route
    double minDistance = double.infinity;
    for (final point in remainingPath.take(20)) { // Check first 20 points
      final distance = _calculateDistance(currentLocation, point);
      if (distance < minDistance) {
        minDistance = distance;
      }
    }

    if (minDistance > _offRouteThresholdMeters) {
      _emitEvent(NavigationEventType.offRoute, data: minDistance);
    }
  }

  /// Handle arrival at destination
  void _handleArrival() {
    _status = NavigationStatus.arrived;
    _emitEvent(NavigationEventType.arrived);
    DebugHelper.logInfo('NavigationManager: Arrived at destination!');
  }

  /// Add destination marker
  void _addDestinationMarker(LatLng destination) {
    _markers['destination'] = Marker(
      markerId: const MarkerId('destination'),
      position: destination,
      infoWindow: const InfoWindow(title: 'Destination'),
      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
    );
  }

  /// Emit navigation event to all listeners
  void _emitEvent(NavigationEventType type, {dynamic data}) {
    final event = NavigationEvent(type: type, data: data);
    for (final listener in _eventListeners) {
      try {
        listener(event);
      } catch (e) {
        DebugHelper.logError('Event listener error', error: e);
      }
    }
  }

  /// Notify progress listeners
  void _notifyProgressListeners() {
    for (final listener in _progressListeners) {
      try {
        listener(_drivenDistance, _remainingDistance);
      } catch (e) {
        DebugHelper.logError('Progress listener error', error: e);
      }
    }
  }

  /// Calculate distance between two points (simple Haversine)
  double _calculateDistance(LatLng p1, LatLng p2) {
    const earthRadius = 6371000.0;
    final lat1Rad = p1.latitude * 3.14159265359 / 180;
    final lat2Rad = p2.latitude * 3.14159265359 / 180;
    final deltaLat = (p2.latitude - p1.latitude) * 3.14159265359 / 180;
    final deltaLng = (p2.longitude - p1.longitude) * 3.14159265359 / 180;

    final a = _sin(deltaLat / 2) * _sin(deltaLat / 2) +
        _cos(lat1Rad) * _cos(lat2Rad) * _sin(deltaLng / 2) * _sin(deltaLng / 2);
    final c = 2 * _atan2(_sqrt(a), _sqrt(1 - a));

    return earthRadius * c;
  }

  double _sin(double x) {
    // Taylor series approximation
    double result = x;
    double term = x;
    for (int i = 1; i < 10; i++) {
      term *= -x * x / ((2 * i) * (2 * i + 1));
      result += term;
    }
    return result;
  }

  double _cos(double x) {
    double result = 1;
    double term = 1;
    for (int i = 1; i < 10; i++) {
      term *= -x * x / ((2 * i - 1) * (2 * i));
      result += term;
    }
    return result;
  }

  double _sqrt(double x) {
    if (x <= 0) return 0;
    double guess = x / 2;
    for (int i = 0; i < 15; i++) {
      guess = (guess + x / guess) / 2;
    }
    return guess;
  }

  double _atan2(double y, double x) {
    if (x > 0) return _atan(y / x);
    if (x < 0 && y >= 0) return _atan(y / x) + 3.14159265359;
    if (x < 0 && y < 0) return _atan(y / x) - 3.14159265359;
    if (x == 0 && y > 0) return 3.14159265359 / 2;
    if (x == 0 && y < 0) return -3.14159265359 / 2;
    return 0;
  }

  double _atan(double x) {
    if (x.abs() > 1) {
      return (x > 0 ? 1 : -1) * 3.14159265359 / 2 - _atan(1 / x);
    }
    double result = x;
    double term = x;
    for (int i = 1; i < 15; i++) {
      term *= -x * x;
      result += term / (2 * i + 1);
    }
    return result;
  }

  // ============================================================================
  // DISPOSAL
  // ============================================================================

  /// Dispose all resources
  /// Call when navigation manager is no longer needed
  Future<void> dispose() async {
    await stopNavigation();
    _cameraController.dispose();
    _polylineManager.dispose();
    _isolateService.dispose();
    await _locationManager.dispose();
    _eventListeners.clear();
    _progressListeners.clear();
    _isInitialized = false;
    DebugHelper.logInfo('NavigationManager: Disposed');
  }
}
