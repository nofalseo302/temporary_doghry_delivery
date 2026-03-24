import 'dart:async';
import 'dart:math' as math;
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:delivery/core/helpers/debugging_helper.dart';

/// Navigation camera mode
enum NavigationCameraMode {
  /// Camera follows delivery with navigation settings (tilt, zoom, bearing)
  following,
  /// Camera is idle - user has manually panned/zoomed
  idle,
  /// Camera is in overview mode showing full route
  overview,
}

/// Configuration for navigation camera behavior
class NavigationCameraConfig {
  /// Zoom level during navigation (higher = closer)
  final double navigationZoom;

  /// Camera tilt in degrees (0 = top-down, 90 = horizon)
  final double navigationTilt;

  /// Zoom level when idle/overview
  final double idleZoom;

  /// Camera tilt when idle
  final double idleTilt;

  /// Forward offset in meters (camera positioned behind delivery)
  final double forwardOffsetMeters;

  /// Minimum distance (meters) to trigger camera update
  final double minDistanceThreshold;

  /// Minimum bearing change (degrees) to trigger camera update
  final double minBearingThreshold;

  /// Minimum time between camera updates
  final Duration throttleInterval;

  /// Animation duration for camera movements
  final Duration animationDuration;

  /// Time after user interaction before auto-recenter
  final Duration autoRecenterDelay;

  /// Smoothing factor for bearing (0-1, higher = more responsive)
  final double bearingSmoothingFactor;

  /// Smoothing factor for position (0-1, higher = more responsive)
  final double positionSmoothingFactor;

  /// Maximum bearing jump allowed (larger jumps are filtered as GPS errors)
  final double maxBearingJump;

  const NavigationCameraConfig({
    this.navigationZoom = 18.0,
    this.navigationTilt = 60.0,
    this.idleZoom = 15.0,
    this.idleTilt = 0.0,
    this.forwardOffsetMeters = 20.0,
    this.minDistanceThreshold = 3.0,
    this.minBearingThreshold = 3.0,
    this.throttleInterval = const Duration(milliseconds: 500),
    this.animationDuration = const Duration(milliseconds: 350),
    this.autoRecenterDelay = const Duration(seconds: 5),
    this.bearingSmoothingFactor = 0.7,
    this.positionSmoothingFactor = 0.8,
    this.maxBearingJump = 45.0,
  });

  /// Production configuration optimized for smooth navigation
  static const NavigationCameraConfig production = NavigationCameraConfig(
    navigationZoom: 18.0,
    navigationTilt: 60.0,
    forwardOffsetMeters: 20.0,
    minDistanceThreshold: 3.0,
    minBearingThreshold: 3.0,
    throttleInterval: Duration(milliseconds: 500),
    bearingSmoothingFactor: 0.7,
    positionSmoothingFactor: 0.8,
    maxBearingJump: 45.0,
  );

  /// High-frequency configuration for smoother updates (uses more battery)
  static const NavigationCameraConfig highFrequency = NavigationCameraConfig(
    navigationZoom: 18.0,
    navigationTilt: 60.0,
    forwardOffsetMeters: 20.0,
    minDistanceThreshold: 2.0,
    minBearingThreshold: 2.0,
    throttleInterval: Duration(milliseconds: 300),
    bearingSmoothingFactor: 0.8,
    positionSmoothingFactor: 0.85,
    maxBearingJump: 60.0,
  );
}

/// Callback for camera mode changes
typedef CameraModeCallback = void Function(NavigationCameraMode mode);

/// Professional navigation camera controller with smooth following
///
/// Features:
/// - Smooth camera following with bearing-based rotation
/// - Forward offset (camera positioned behind delivery showing road ahead)
/// - Gesture detection (auto-disables following when user interacts)
/// - Throttled updates to prevent jitter
/// - Bearing smoothing to prevent erratic rotation
/// - Position interpolation for smooth movement
/// - Animation overlap prevention
/// - Auto-recenter after user interaction timeout
///
/// Usage:
/// ```dart
/// final controller = NavigationCameraController();
/// controller.setMapController(googleMapController);
/// controller.onLocationUpdate(location, bearing);
/// ```
class NavigationCameraController {
  NavigationCameraController({
    NavigationCameraConfig? config,
  }) : _config = config ?? NavigationCameraConfig.production;

  final NavigationCameraConfig _config;

  // ─── Map Controller ───────────────────────────────────────────────────────
  GoogleMapController? _mapController;
  bool _isMapControllerValid = true;

  // ─── Camera State ─────────────────────────────────────────────────────────
  NavigationCameraMode _mode = NavigationCameraMode.idle;
  LatLng? _lastCameraTarget;
  double _lastCameraBearing = 0.0;
  double _lastCameraZoom = 15.0;

  // ─── Smoothing State ──────────────────────────────────────────────────────
  LatLng? _smoothedPosition;
  double? _smoothedBearing;
  final List<double> _bearingHistory = [];
  static const int _maxBearingHistorySize = 5;

  // ─── Throttling State ─────────────────────────────────────────────────────
  DateTime? _lastUpdateTime;
  Timer? _throttleTimer;
  LatLng? _pendingLocation;
  double? _pendingBearing;
  bool _hasPendingUpdate = false;

  // ─── Animation State ──────────────────────────────────────────────────────
  bool _isAnimating = false;
  Completer<void>? _animationCompleter;

  // ─── User Interaction State ───────────────────────────────────────────────
  DateTime? _lastUserInteractionTime;
  Timer? _autoRecenterTimer;

  // ─── Callbacks ────────────────────────────────────────────────────────────
  final List<CameraModeCallback> _modeChangeListeners = [];

  // ─── Public Getters ───────────────────────────────────────────────────────

  /// Current camera mode
  NavigationCameraMode get mode => _mode;

  /// Whether camera is currently following the delivery
  bool get isFollowing => _mode == NavigationCameraMode.following;

  /// Whether camera is idle (user has panned)
  bool get isIdle => _mode == NavigationCameraMode.idle;

  /// Whether map controller is set and valid
  bool get hasMapController => _mapController != null && _isMapControllerValid;

  /// Last known camera position
  LatLng? get lastCameraTarget => _lastCameraTarget;

  /// Last known camera bearing
  double get lastCameraBearing => _lastCameraBearing;

  // ─── Configuration ────────────────────────────────────────────────────────

  /// Set the Google Map controller
  ///
  /// IMPORTANT: Call this only once when GoogleMap.onMapCreated fires.
  /// Never recreate the controller during the widget lifecycle.
  void setMapController(GoogleMapController? controller) {
    if (controller == null) {
      DebugHelper.logWarning('NavigationCameraController: Received null controller');
      _mapController = null;
      _isMapControllerValid = false;
      return;
    }

    if (_mapController == controller) {
      DebugHelper.logInfo('NavigationCameraController: Same controller, skipping');
      return;
    }

    // Cancel any ongoing animations before switching controller
    _cancelCurrentAnimation();
    
    _mapController = controller;
    _isMapControllerValid = true;

    DebugHelper.logInfo('NavigationCameraController: Map controller set successfully');
  }

  /// Invalidate the current map controller
  /// Call this before disposing the GoogleMap widget
  void invalidateMapController() {
    _cancelCurrentAnimation();
    _isMapControllerValid = false;
    DebugHelper.logInfo('NavigationCameraController: Map controller invalidated');
  }

  /// Add listener for camera mode changes
  void addModeChangeListener(CameraModeCallback callback) {
    _modeChangeListeners.add(callback);
  }

  /// Remove mode change listener
  void removeModeChangeListener(CameraModeCallback callback) {
    _modeChangeListeners.remove(callback);
  }

  // ─── Mode Control ─────────────────────────────────────────────────────────

  /// Enable following mode
  /// Camera will track delivery location with navigation settings
  void enableFollowing({bool immediate = false}) {
    if (_mode == NavigationCameraMode.following) return;

    _cancelAutoRecenterTimer();
    _setMode(NavigationCameraMode.following);

    DebugHelper.logInfo('NavigationCameraController: Following mode enabled');

    // If we have a pending location, update immediately
    if (immediate && _pendingLocation != null) {
      _performCameraUpdate(
        _pendingLocation!,
        _pendingBearing ?? _lastCameraBearing,
        immediate: true,
      );
    }
  }

  /// Disable following mode (user interaction detected)
  void disableFollowing() {
    if (_mode != NavigationCameraMode.following) return;

    _setMode(NavigationCameraMode.idle);
    _lastUserInteractionTime = DateTime.now();
    _startAutoRecenterTimer();

    DebugHelper.logInfo('NavigationCameraController: Following disabled (user interaction)');
  }

  /// Called when user manually interacts with the map (pan, pinch, rotate)
  /// This is the PRIMARY method to detect user gestures
  void onUserInteraction() {
    if (_mode == NavigationCameraMode.following) {
      disableFollowing();
    } else {
      // Reset auto-recenter timer on continued interaction
      _lastUserInteractionTime = DateTime.now();
      _startAutoRecenterTimer();
    }
  }

  /// Set camera to overview mode (show full route)
  void setOverviewMode() {
    _cancelAutoRecenterTimer();
    _setMode(NavigationCameraMode.overview);
    DebugHelper.logInfo('NavigationCameraController: Overview mode set');
  }

  void _setMode(NavigationCameraMode newMode) {
    if (_mode == newMode) return;
    _mode = newMode;

    // Notify listeners
    for (final listener in _modeChangeListeners) {
      listener(newMode);
    }
  }

  // ─── Location Updates ─────────────────────────────────────────────────────

  /// Handle location update from GPS
  ///
  /// This is the main entry point for location updates.
  /// Call this from your LocationService listener.
  ///
  /// [currentLocation] - Current GPS position
  /// [bearing] - Movement direction in degrees (0-360, 0=North), optional
  /// [forceUpdate] - Force camera update regardless of thresholds
  Future<void> onLocationUpdate({
    required LatLng currentLocation,
    double? bearing,
    bool forceUpdate = false,
  }) async {
    // Validate map controller
    if (!hasMapController) {
      DebugHelper.logWarning('NavigationCameraController: No valid map controller');
      return;
    }
    
    // Store pending location for later use (recenter, etc.)
    _pendingLocation = currentLocation;
    _pendingBearing = bearing;

    // Skip camera updates if not following
    if (_mode != NavigationCameraMode.following) {
      return;
    }

    // Calculate smoothed bearing
    final smoothedBearing = _calculateSmoothedBearing(bearing);

    // Check thresholds (skip insignificant updates unless forced)
    if (!forceUpdate && !_shouldUpdateCamera(currentLocation, smoothedBearing)) {
      _hasPendingUpdate = true;
      return;
    }

    // Apply throttling
    final now = DateTime.now();
    if (!forceUpdate && _lastUpdateTime != null) {
      final timeSinceLastUpdate = now.difference(_lastUpdateTime!);
      if (timeSinceLastUpdate < _config.throttleInterval) {
        // Store pending update and schedule for later
        _hasPendingUpdate = true;
        _schedulePendingUpdate(currentLocation, smoothedBearing);
        return;
      }
    }

    // Perform camera update
    await _performCameraUpdate(currentLocation, smoothedBearing);
    _lastUpdateTime = now;
    _hasPendingUpdate = false;
  }

  /// Check if camera should be updated based on thresholds
  bool _shouldUpdateCamera(LatLng newLocation, double newBearing) {
    if (_lastCameraTarget == null) return true;

    // Check distance threshold
    final distance = _calculateDistance(_lastCameraTarget!, newLocation);
    if (distance >= _config.minDistanceThreshold) return true;

    // Check bearing threshold
    final bearingDiff = _angleDifference(_lastCameraBearing, newBearing).abs();
    if (bearingDiff >= _config.minBearingThreshold) return true;

    return false;
  }

  /// Schedule pending update after throttle interval
  void _schedulePendingUpdate(LatLng location, double bearing) {
    _throttleTimer?.cancel();
    _throttleTimer = Timer(_config.throttleInterval, () {
      if (_hasPendingUpdate && _mode == NavigationCameraMode.following) {
        _performCameraUpdate(location, bearing);
        _hasPendingUpdate = false;
      }
    });
  }

  // ─── Camera Update ────────────────────────────────────────────────────────

  /// Perform the actual camera animation
  Future<void> _performCameraUpdate(
    LatLng location,
    double bearing, {
    bool immediate = false,
  }) async {
    if (!hasMapController) return;

    // Cancel any ongoing animation to prevent overlap/jitter
    _cancelCurrentAnimation();

    try {
      // Calculate smoothed position for smooth movement
      final smoothedLocation = _calculateSmoothedPosition(location);

      // Calculate forward offset (camera behind delivery)
      final offsetLocation = _calculateForwardOffset(smoothedLocation, bearing);

      // Create camera position with navigation settings
      final cameraPosition = CameraPosition(
        target: offsetLocation,
        zoom: _config.navigationZoom,
        tilt: _config.navigationTilt,
        bearing: bearing,
      );

      // Track animation state
      _isAnimating = true;
      _animationCompleter = Completer<void>();

      if (immediate) {
        // Instant update for recenter
        await _mapController!.moveCamera(
          CameraUpdate.newCameraPosition(cameraPosition),
        );
      } else {
        // Smooth animation for regular updates
        await _mapController!.animateCamera(
          CameraUpdate.newCameraPosition(cameraPosition),
        );
      }

      // Update tracking state after successful update
      _lastCameraTarget = location;
      _lastCameraBearing = bearing;
      _lastCameraZoom = _config.navigationZoom;

      _isAnimating = false;
      _animationCompleter?.complete();
      _animationCompleter = null;

    } catch (e) {
      _isAnimating = false;
      _animationCompleter?.completeError(e);
      _animationCompleter = null;

      // Check if error is due to disposed controller
      if (e.toString().contains('disposed') || e.toString().contains('null')) {
        _isMapControllerValid = false;
        DebugHelper.logWarning('NavigationCameraController: Map controller was disposed');
      } else {
        DebugHelper.logError('NavigationCameraController: Camera update failed', error: e);
      }
    }
  }

  /// Cancel current camera animation
  void _cancelCurrentAnimation() {
    if (_isAnimating) {
      _isAnimating = false;
      _animationCompleter?.completeError('Cancelled');
      _animationCompleter = null;
    }
  }

  // ─── Recenter ─────────────────────────────────────────────────────────────

  /// Recenter camera on delivery location
  ///
  /// Call this when user presses the "Follow" or "Recenter" button.
  /// This immediately re-enables following mode and updates camera.
  Future<void> recenter({
    required LatLng currentLocation,
    double? bearing,
  }) async {
    DebugHelper.logInfo('NavigationCameraController: Recentering');

    // Re-enable following mode
    _cancelAutoRecenterTimer();
    _setMode(NavigationCameraMode.following);
    _lastUserInteractionTime = null;

    // Use provided bearing or last known bearing
    final finalBearing = bearing ?? _smoothedBearing ?? _lastCameraBearing;

    // Clear smoothing state for fresh start
    _smoothedPosition = null;

    // Immediate camera update for instant feedback
    // NOTE: This is a programmatic move - the UI should ignore onCameraMoveStarted
    await _performCameraUpdate(currentLocation, finalBearing, immediate: true);

    DebugHelper.logInfo(
      'NavigationCameraController: Recentered - '
      'zoom=${_config.navigationZoom}, tilt=${_config.navigationTilt}, '
      'bearing=${finalBearing.toStringAsFixed(1)}°'
    );
  }

  /// Move camera to show a specific location (without entering follow mode)
  Future<void> moveTo({
    required LatLng location,
    double? zoom,
    double? bearing,
    double? tilt,
  }) async {
    if (!hasMapController) return;

    _cancelCurrentAnimation();

    try {
      final cameraPosition = CameraPosition(
        target: location,
        zoom: zoom ?? _config.idleZoom,
        tilt: tilt ?? _config.idleTilt,
        bearing: bearing ?? 0.0,
      );

      await _mapController!.animateCamera(
        CameraUpdate.newCameraPosition(cameraPosition),
      );

      _lastCameraTarget = location;
      _lastCameraZoom = zoom ?? _config.idleZoom;
      _lastCameraBearing = bearing ?? 0.0;
    } catch (e) {
      DebugHelper.logError('NavigationCameraController: moveTo failed', error: e);
    }
  }

  /// Show route overview (fit all route points on screen)
  Future<void> showRouteOverview({
    required List<LatLng> routePoints,
    double padding = 100.0,
  }) async {
    if (!hasMapController || routePoints.isEmpty) return;

    _cancelCurrentAnimation();
    _setMode(NavigationCameraMode.overview);

    try {
      // Calculate bounds
      double minLat = routePoints.first.latitude;
      double maxLat = routePoints.first.latitude;
      double minLng = routePoints.first.longitude;
      double maxLng = routePoints.first.longitude;

      for (final point in routePoints) {
        minLat = math.min(minLat, point.latitude);
        maxLat = math.max(maxLat, point.latitude);
        minLng = math.min(minLng, point.longitude);
        maxLng = math.max(maxLng, point.longitude);
      }

      final bounds = LatLngBounds(
        southwest: LatLng(minLat, minLng),
        northeast: LatLng(maxLat, maxLng),
      );

      await _mapController!.animateCamera(
        CameraUpdate.newLatLngBounds(bounds, padding),
      );
    } catch (e) {
      DebugHelper.logError('NavigationCameraController: showRouteOverview failed', error: e);
    }
  }

  // ─── Smoothing Calculations ───────────────────────────────────────────────

  /// Calculate smoothed bearing using circular mean
  double _calculateSmoothedBearing(double? newBearing) {
    if (newBearing == null) {
      return _smoothedBearing ?? _lastCameraBearing;
    }

    // Add to history
    _bearingHistory.add(newBearing);
    if (_bearingHistory.length > _maxBearingHistorySize) {
      _bearingHistory.removeAt(0);
    }

    // Check for GPS error (sudden large jump)
    if (_smoothedBearing != null) {
      final jump = _angleDifference(_smoothedBearing!, newBearing).abs();
      if (jump > _config.maxBearingJump) {
        // Likely GPS error - ignore this update
        return _smoothedBearing!;
      }
    }

    // Calculate circular mean (handles 0°/360° wrap-around)
    double sinSum = 0.0;
    double cosSum = 0.0;

    for (final bearing in _bearingHistory) {
      final rad = bearing * math.pi / 180;
      sinSum += math.sin(rad);
      cosSum += math.cos(rad);
    }

    final avgRad = math.atan2(sinSum / _bearingHistory.length, cosSum / _bearingHistory.length);
    var avgDeg = avgRad * 180 / math.pi;
    if (avgDeg < 0) avgDeg += 360;

    // Apply smoothing with previous value
    if (_smoothedBearing != null) {
      final diff = _angleDifference(_smoothedBearing!, avgDeg);
      avgDeg = _smoothedBearing! + (diff * _config.bearingSmoothingFactor);
      avgDeg = (avgDeg + 360) % 360;
    }

    _smoothedBearing = avgDeg;
    return avgDeg;
  }

  /// Calculate smoothed position using EMA (Exponential Moving Average)
  LatLng _calculateSmoothedPosition(LatLng newPosition) {
    if (_smoothedPosition == null) {
      _smoothedPosition = newPosition;
      return newPosition;
    }

    final alpha = _config.positionSmoothingFactor;
    final smoothedLat = alpha * newPosition.latitude +
        (1 - alpha) * _smoothedPosition!.latitude;
    final smoothedLng = alpha * newPosition.longitude +
        (1 - alpha) * _smoothedPosition!.longitude;

    _smoothedPosition = LatLng(smoothedLat, smoothedLng);
    return _smoothedPosition!;
  }

  /// Calculate forward offset position
  ///
  /// IMPORTANT: To show the road AHEAD of the delivery (like Uber):
  /// - We need to move the camera target FORWARD (in front of the delivery)
  /// - This makes the delivery appear at the BOTTOM of the screen
  /// - The road ahead is visible in the upper part of the screen
  ///
  /// The offset is calculated by moving the target point FORWARD
  /// along the bearing direction by the specified distance.
  LatLng _calculateForwardOffset(LatLng location, double bearing) {
    if (_config.forwardOffsetMeters <= 0) return location;

    // Convert bearing to radians
    final bearingRad = bearing * math.pi / 180;

    // Earth radius in meters
    const double earthRadius = 6371000.0;

    // Convert offset distance to angular distance (radians)
    final angularDistance = _config.forwardOffsetMeters / earthRadius;

    // Current position in radians
    final lat1Rad = location.latitude * math.pi / 180;
    final lng1Rad = location.longitude * math.pi / 180;

    // Calculate new position FORWARD along bearing direction
    // Using spherical geometry (Haversine-based forward projection)
    final lat2Rad = math.asin(
      math.sin(lat1Rad) * math.cos(angularDistance) +
      math.cos(lat1Rad) * math.sin(angularDistance) * math.cos(bearingRad)
    );

    final lng2Rad = lng1Rad + math.atan2(
      math.sin(bearingRad) * math.sin(angularDistance) * math.cos(lat1Rad),
      math.cos(angularDistance) - math.sin(lat1Rad) * math.sin(lat2Rad)
    );

    // Convert back to degrees
    final lat2Deg = lat2Rad * 180 / math.pi;
    final lng2Deg = lng2Rad * 180 / math.pi;

    return LatLng(lat2Deg, lng2Deg);
  }

  // ─── Auto-Recenter Timer ──────────────────────────────────────────────────

  void _startAutoRecenterTimer() {
    _cancelAutoRecenterTimer();

    _autoRecenterTimer = Timer(_config.autoRecenterDelay, () {
      // Only auto-recenter if still idle and we have location
      if (_mode == NavigationCameraMode.idle && _pendingLocation != null) {
        DebugHelper.logInfo('NavigationCameraController: Auto-recentering after timeout');
        recenter(
          currentLocation: _pendingLocation!,
          bearing: _pendingBearing,
        );
      }
    });
  }

  void _cancelAutoRecenterTimer() {
    _autoRecenterTimer?.cancel();
    _autoRecenterTimer = null;
  }

  // ─── Utility Methods ──────────────────────────────────────────────────────

  /// Calculate distance between two points in meters (Haversine formula)
  double _calculateDistance(LatLng from, LatLng to) {
    const double earthRadius = 6371000; // meters

    final lat1Rad = from.latitude * math.pi / 180;
    final lat2Rad = to.latitude * math.pi / 180;
    final deltaLatRad = (to.latitude - from.latitude) * math.pi / 180;
    final deltaLngRad = (to.longitude - from.longitude) * math.pi / 180;

    final a = math.sin(deltaLatRad / 2) * math.sin(deltaLatRad / 2) +
        math.cos(lat1Rad) * math.cos(lat2Rad) *
        math.sin(deltaLngRad / 2) * math.sin(deltaLngRad / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));

    return earthRadius * c;
  }

  /// Calculate bearing between two points (0-360, 0=North)
  static double calculateBearing(LatLng from, LatLng to) {
    final lat1Rad = from.latitude * math.pi / 180;
    final lat2Rad = to.latitude * math.pi / 180;
    final deltaLngRad = (to.longitude - from.longitude) * math.pi / 180;

    final y = math.sin(deltaLngRad) * math.cos(lat2Rad);
    final x = math.cos(lat1Rad) * math.sin(lat2Rad) -
        math.sin(lat1Rad) * math.cos(lat2Rad) * math.cos(deltaLngRad);

    final bearingRad = math.atan2(y, x);
    var bearingDeg = bearingRad * 180 / math.pi;

    // Normalize to 0-360
    return (bearingDeg + 360) % 360;
  }

  /// Calculate angle difference handling 360° wrap-around
  double _angleDifference(double from, double to) {
    var diff = to - from;
    if (diff > 180) diff -= 360;
    if (diff < -180) diff += 360;
    return diff;
  }

  // ─── Lifecycle ────────────────────────────────────────────────────────────

  /// Reset controller state (keep map controller reference)
  void reset() {
    _cancelCurrentAnimation();
    _cancelAutoRecenterTimer();
    _throttleTimer?.cancel();

    _mode = NavigationCameraMode.idle;
    _lastCameraTarget = null;
    _lastCameraBearing = 0.0;
    _smoothedPosition = null;
    _smoothedBearing = null;
    _bearingHistory.clear();
    _hasPendingUpdate = false;
    _pendingLocation = null;
    _pendingBearing = null;
    _lastUpdateTime = null;
    _lastUserInteractionTime = null;

    DebugHelper.logInfo('NavigationCameraController: Reset');
  }

  /// Dispose all resources
  /// Call this when the widget is disposed
  void dispose() {
    _cancelCurrentAnimation();
    _cancelAutoRecenterTimer();
    _throttleTimer?.cancel();
    _modeChangeListeners.clear();
    _mapController = null;
    _isMapControllerValid = false;

    DebugHelper.logInfo('NavigationCameraController: Disposed');
  }

  /// Called when app resumes from background
  /// Re-syncs camera with current location if following was enabled
  Future<void> onAppResumed() async {
    if (_mode == NavigationCameraMode.following && _pendingLocation != null) {
      DebugHelper.logInfo('NavigationCameraController: App resumed, syncing camera');

      // Clear smoothing for fresh start
      _smoothedPosition = null;
      _bearingHistory.clear();

      await _performCameraUpdate(
        _pendingLocation!,
        _pendingBearing ?? _lastCameraBearing,
        immediate: true,
      );
    }
  }
}
