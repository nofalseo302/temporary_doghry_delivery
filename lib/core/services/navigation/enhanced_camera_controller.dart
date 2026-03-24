import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:delivery/core/helpers/debugging_helper.dart';

/// ============================================================================
/// NAVIGATION CAMERA CONTROLLER (ENHANCED)
/// ============================================================================
/// Professional-grade camera controller for smooth navigation experience.
///
/// KEY PRINCIPLE: Driver is ALWAYS at center, MAP moves around them.
/// This creates the authentic navigation feel like Google Maps/Waze.
///
/// FEATURES:
/// - Driver fixed at screen center - map moves/rotates around them
/// - Smooth map movement with high-frequency updates
/// - Tilt and rotation based on movement direction
/// - Optional forward offset to show more road ahead
/// - Gesture detection with auto-recenter
/// - Bearing smoothing to prevent jitter
///
/// CAMERA MODES:
/// 1. NAVIGATION: Tilted (60°), rotated to bearing, zoomed in (18), delivery centered
/// 2. OVERVIEW: Flat (0°), north-up, zoomed out (14)
/// 3. FOLLOW: Rotated to bearing but flat, medium zoom (16)
///
/// PERFORMANCE BEST PRACTICES:
/// - Use moveCamera (not animateCamera) for continuous updates
/// - High update frequency (30-60fps) for smooth map movement
/// - Bearing smoothing prevents camera spinning
/// ============================================================================

/// Camera mode for different navigation states
enum CameraMode {
  /// Full navigation mode: tilted, rotated, zoomed in, delivery at center
  navigation,

  /// Overview mode: flat, north-up, zoomed out
  overview,

  /// Follow mode: rotated but flat
  follow,

  /// Free mode: user controlling camera
  free,
}

/// Camera configuration for each mode
class CameraModeConfig {
  final double zoom;
  final double tilt;
  final bool followBearing;
  final double forwardOffsetMeters;
  final bool useAnimation; // false = instant update (smoother for navigation)

  const CameraModeConfig({
    required this.zoom,
    required this.tilt,
    required this.followBearing,
    this.forwardOffsetMeters = 0,
    this.useAnimation = false,
  });

  /// Navigation mode: Driver at center, map rotates around them
  /// Set forwardOffsetMeters to 0 for true center, or small value to show more road
  static const navigation = CameraModeConfig(
    zoom: 18.0,
    tilt: 60.0,
    followBearing: true,
    forwardOffsetMeters: 0, // Driver exactly at center
    useAnimation: false, // Instant updates for smooth map movement
  );

  /// Navigation with forward view (delivery slightly below center)
  static const navigationForward = CameraModeConfig(
    zoom: 18.0,
    tilt: 60.0,
    followBearing: true,
    forwardOffsetMeters: 25.0, // Show more road ahead
    useAnimation: false,
  );

  static const overview = CameraModeConfig(
    zoom: 14.0,
    tilt: 0.0,
    followBearing: false,
    forwardOffsetMeters: 0,
    useAnimation: true, // Animate mode transitions
  );

  static const follow = CameraModeConfig(
    zoom: 16.0,
    tilt: 30.0,
    followBearing: true,
    forwardOffsetMeters: 0,
    useAnimation: false,
  );
}

/// Enhanced navigation camera controller
///
/// CORE CONCEPT: Driver marker stays at screen center, map moves underneath.
///
/// USAGE:
/// ```dart
/// final cameraController = EnhancedNavigationCameraController();
///
/// // Set map controller when map is created
/// void onMapCreated(GoogleMapController controller) {
///   cameraController.attach(controller);
/// }
///
/// // Update camera as delivery moves - map will move, delivery stays centered
/// locationManager.addListener((location) {
///   cameraController.updatePosition(
///     position: location.position,
///     bearing: location.bearing,
///   );
/// });
///
/// // Handle user gestures
/// GoogleMap(
///   onCameraMoveStarted: () => cameraController.onUserGesture(),
///   onCameraIdle: () => cameraController.onCameraIdle(),
/// )
/// ```
class EnhancedNavigationCameraController {
  GoogleMapController? _mapController;

  // Current state
  CameraMode _mode = CameraMode.navigation;
  bool _isAutoFollowEnabled = true;
  bool _isUserInteracting = false;
  bool _isAnimating = false;

  // Forward offset toggle (true = show more road ahead, false = exact center)
  bool _useForwardOffset = false;

  // Position tracking
  LatLng? _currentPosition;
  LatLng? _lastCameraTarget;
  double _smoothedBearing = 0.0;
  double _lastAppliedBearing = 0.0;

  // Bearing smoothing
  final List<double> _bearingHistory = [];
  static const int _maxBearingHistory = 5;
  static const double _bearingSmoothingFactor = 0.3;

  // Throttling - Higher frequency for smoother map movement
  DateTime? _lastUpdateTime;
  Timer? _throttleTimer;
  // 30fps for smooth map movement (33ms between updates)
  static const Duration _minUpdateInterval = Duration(milliseconds: 33);
  bool _hasPendingUpdate = false;
  LatLng? _pendingPosition;
  double? _pendingBearing;

  // Auto-recenter
  Timer? _autoRecenterTimer;
  static const Duration _autoRecenterDelay = Duration(seconds: 5);

  // Animation
  Completer<void>? _animationCompleter;

  // Minimum movement threshold to trigger update (meters)
  // Lower value = more responsive, higher value = less CPU usage
  static const double _minMovementThreshold = 0.5; // Half meter

  // Minimum bearing change to trigger update (degrees)
  static const double _minBearingChange = 1.0;

  // Mode configs
  CameraModeConfig get _currentConfig {
    switch (_mode) {
      case CameraMode.navigation:
        return _useForwardOffset
            ? CameraModeConfig.navigationForward
            : CameraModeConfig.navigation;
      case CameraMode.overview:
        return CameraModeConfig.overview;
      case CameraMode.follow:
        return CameraModeConfig.follow;
      case CameraMode.free:
        return CameraModeConfig.overview;
    }
  }

  // ============================================================================
  // PUBLIC API
  // ============================================================================

  /// Current camera mode
  CameraMode get mode => _mode;

  /// Whether auto-follow is enabled
  bool get isAutoFollowEnabled => _isAutoFollowEnabled && !_isUserInteracting;

  /// Whether camera is currently animating
  bool get isAnimating => _isAnimating;

  /// Current bearing (smoothed)
  double get bearing => _smoothedBearing;

  /// Current delivery position
  LatLng? get currentPosition => _currentPosition;

  /// Toggle forward offset (show more road ahead vs exact center)
  void setForwardOffset(bool enabled) {
    _useForwardOffset = enabled;
    if (_currentPosition != null && _isAutoFollowEnabled) {
      _performCameraUpdate(immediate: true);
    }
  }

  /// Whether forward offset is enabled
  bool get useForwardOffset => _useForwardOffset;

  /// Attach to a GoogleMapController
  /// Call this in onMapCreated callback
  void attach(GoogleMapController controller) {
    if (_mapController == controller) return;

    _cancelAnimation();
    _mapController = controller;

    DebugHelper.logInfo('EnhancedNavigationCameraController: Attached to map');

    // If we have a pending position, update camera immediately
    if (_currentPosition != null) {
      _performCameraUpdate(immediate: true);
    }
  }

  /// Detach from map controller
  void detach() {
    _cancelAnimation();
    _throttleTimer?.cancel();
    _autoRecenterTimer?.cancel();
    _mapController = null;

    DebugHelper.logInfo('EnhancedNavigationCameraController: Detached from map');
  }

  /// Update camera position and bearing
  ///
  /// CORE METHOD: Call this on every location update.
  /// The map will move to keep delivery at center.
  ///
  /// [position] - Current delivery position (will be at screen center)
  /// [bearing] - Movement direction (0-360, 0 = North)
  /// [speed] - Speed in m/s (used for adaptive smoothing)
  /// [forceUpdate] - Bypass throttling and thresholds
  void updatePosition({
    required LatLng position,
    double? bearing,
    double? speed,
    bool forceUpdate = false,
  }) {
    _currentPosition = position;

    // Update smoothed bearing
    if (bearing != null) {
      _updateSmoothedBearing(bearing, speed);
    }

    // Skip if auto-follow disabled (user is panning)
    if (!_isAutoFollowEnabled) {
      _startAutoRecenterTimer();
      return;
    }

    // Skip if user is currently interacting
    if (_isUserInteracting) {
      return;
    }

    // Check if update is significant enough
    if (!forceUpdate && !_isSignificantChange(position, _smoothedBearing)) {
      return;
    }

    // Throttle updates for performance
    if (!forceUpdate && !_shouldUpdate()) {
      _hasPendingUpdate = true;
      _pendingPosition = position;
      _pendingBearing = bearing;
      _scheduleThrottledUpdate();
      return;
    }

    // Perform camera update - map moves, delivery stays centered
    _performCameraUpdate();
    _lastUpdateTime = DateTime.now();
  }

  /// Check if change is significant enough to update camera
  bool _isSignificantChange(LatLng newPosition, double newBearing) {
    // Always update if no previous position
    if (_lastCameraTarget == null) return true;

    // Check position change
    final distance = _calculateDistance(_lastCameraTarget!, newPosition);
    if (distance >= _minMovementThreshold) return true;

    // Check bearing change
    final bearingDiff = (_lastAppliedBearing - newBearing).abs();
    final normalizedDiff = bearingDiff > 180 ? 360 - bearingDiff : bearingDiff;
    if (normalizedDiff >= _minBearingChange) return true;

    return false;
  }

  /// Calculate distance between two points in meters
  double _calculateDistance(LatLng p1, LatLng p2) {
    const earthRadius = 6371000.0;
    final lat1 = p1.latitude * math.pi / 180;
    final lat2 = p2.latitude * math.pi / 180;
    final deltaLat = (p2.latitude - p1.latitude) * math.pi / 180;
    final deltaLng = (p2.longitude - p1.longitude) * math.pi / 180;

    final a = math.sin(deltaLat / 2) * math.sin(deltaLat / 2) +
        math.cos(lat1) * math.cos(lat2) *
        math.sin(deltaLng / 2) * math.sin(deltaLng / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));

    return earthRadius * c;
  }

  /// Set camera mode
  ///
  /// [mode] - New camera mode
  /// [animate] - Whether to animate the transition
  Future<void> setMode(CameraMode mode, {bool animate = true}) async {
    if (_mode == mode) return;

    _mode = mode;

    // Disable auto-follow in free mode
    if (mode == CameraMode.free) {
      _isAutoFollowEnabled = false;
    } else {
      _isAutoFollowEnabled = true;
    }

    // Update camera to new mode settings
    if (_currentPosition != null) {
      await _performCameraUpdate(immediate: !animate);
    }

    DebugHelper.logInfo('Camera mode changed to: $mode');
  }

  /// Called when user starts interacting with map (pan/pinch gesture)
  /// Temporarily disables auto-follow - delivery will move off center
  void onUserGesture() {
    _isUserInteracting = true;
    _isAutoFollowEnabled = false;
    _cancelAnimation();

    DebugHelper.logInfo('User gesture detected - auto-follow disabled');
  }

  /// Called when camera becomes idle after user gesture
  void onCameraIdle() {
    if (_isUserInteracting) {
      _isUserInteracting = false;
      _startAutoRecenterTimer();
    }
  }

  /// Manually recenter camera on delivery
  /// Snaps delivery back to screen center
  Future<void> recenter({bool animate = true}) async {
    DebugHelper.logInfo('Recentering camera - delivery back to center');

    _cancelAutoRecenterTimer();
    _isUserInteracting = false;
    _isAutoFollowEnabled = true;

    if (_currentPosition != null) {
      // Use animation for manual recenter (feels more natural)
      await _performCameraUpdate(immediate: !animate, forceAnimate: animate);
    }
  }

  /// Enable auto-follow mode
  void enableAutoFollow() {
    if (_isAutoFollowEnabled) return;

    _isAutoFollowEnabled = true;
    _isUserInteracting = false;
    _cancelAutoRecenterTimer();

    if (_currentPosition != null) {
      _performCameraUpdate(immediate: true);
    }

    DebugHelper.logInfo('Auto-follow enabled - delivery centered');
  }

  /// Disable auto-follow mode
  void disableAutoFollow() {
    if (!_isAutoFollowEnabled) return;

    _isAutoFollowEnabled = false;
    DebugHelper.logInfo('Auto-follow disabled');
  }

  /// Animate camera to show full route
  Future<void> showRoute(List<LatLng> routePoints, {
    EdgeInsets padding = const EdgeInsets.all(50),
  }) async {
    if (_mapController == null || routePoints.isEmpty) return;

    disableAutoFollow();

    final bounds = _calculateBounds(routePoints);

    try {
      _isAnimating = true;
      await _mapController!.animateCamera(
        CameraUpdate.newLatLngBounds(bounds, padding.left),
      );
    } finally {
      _isAnimating = false;
    }
  }

  /// Dispose resources
  void dispose() {
    _cancelAnimation();
    _throttleTimer?.cancel();
    _autoRecenterTimer?.cancel();
    _mapController = null;
    _bearingHistory.clear();
  }

  // ============================================================================
  // PRIVATE METHODS
  // ============================================================================

  /// Check if we should perform an update (throttling)
  bool _shouldUpdate() {
    if (_lastUpdateTime == null) return true;

    final elapsed = DateTime.now().difference(_lastUpdateTime!);
    return elapsed >= _minUpdateInterval;
  }

  /// Schedule a throttled update
  void _scheduleThrottledUpdate() {
    if (_throttleTimer?.isActive == true) return;

    _throttleTimer = Timer(_minUpdateInterval, () {
      if (_hasPendingUpdate && _pendingPosition != null) {
        _hasPendingUpdate = false;
        _performCameraUpdate();
        _pendingPosition = null;
        _pendingBearing = null;
      }
    });
  }

  /// Update smoothed bearing using exponential moving average
  void _updateSmoothedBearing(double newBearing, double? speed) {
    // Add to history
    _bearingHistory.add(newBearing);
    if (_bearingHistory.length > _maxBearingHistory) {
      _bearingHistory.removeAt(0);
    }

    // Calculate circular mean of bearing history
    final circularMean = _calculateCircularMean(_bearingHistory);

    // Calculate bearing difference (handling wraparound)
    double diff = circularMean - _smoothedBearing;
    if (diff > 180) diff -= 360;
    if (diff < -180) diff += 360;

    // Clamp sudden jumps (> 60° is likely GPS error)
    if (diff.abs() > 60) {
      return;
    }

    // Adaptive smoothing based on speed
    double smoothingFactor = _bearingSmoothingFactor;
    if (speed != null && speed > 10) {
      smoothingFactor = 0.5;
    }

    // Apply exponential moving average
    _smoothedBearing = _smoothedBearing + diff * smoothingFactor;

    // Normalize to 0-360
    if (_smoothedBearing < 0) _smoothedBearing += 360;
    if (_smoothedBearing >= 360) _smoothedBearing -= 360;
  }

  /// Calculate circular mean of angles
  double _calculateCircularMean(List<double> angles) {
    if (angles.isEmpty) return 0;
    if (angles.length == 1) return angles.first;

    double sinSum = 0;
    double cosSum = 0;

    for (final angle in angles) {
      final rad = angle * math.pi / 180;
      sinSum += math.sin(rad);
      cosSum += math.cos(rad);
    }

    final meanRad = math.atan2(sinSum / angles.length, cosSum / angles.length);
    var meanDeg = meanRad * 180 / math.pi;

    if (meanDeg < 0) meanDeg += 360;

    return meanDeg;
  }

  /// Perform the actual camera update
  ///
  /// KEY: Uses moveCamera (not animateCamera) for instant updates.
  /// This creates the effect of map moving while delivery stays centered.
  Future<void> _performCameraUpdate({
    bool immediate = false,
    bool forceAnimate = false,
  }) async {
    if (_mapController == null || _currentPosition == null) return;

    // Cancel any ongoing animation
    _cancelAnimation();

    final config = _currentConfig;

    // Calculate camera target
    // If forwardOffsetMeters > 0, delivery appears below center (shows more road)
    // If forwardOffsetMeters = 0, delivery is exactly at center
    final target = config.forwardOffsetMeters > 0
        ? _calculateForwardOffset(
            _currentPosition!,
            _smoothedBearing,
            config.forwardOffsetMeters,
          )
        : _currentPosition!;

    // Determine bearing (map rotation)
    final bearing = config.followBearing ? _smoothedBearing : 0.0;

    // Build camera position
    final cameraPosition = CameraPosition(
      target: target,
      zoom: config.zoom,
      tilt: config.tilt,
      bearing: bearing,
    );

    try {
      _isAnimating = true;
      _animationCompleter = Completer<void>();

      // IMPORTANT: Use moveCamera for continuous navigation updates
      // This creates instant map movement, keeping delivery at center
      // Only use animateCamera for mode transitions or manual recenter
      final shouldAnimate = forceAnimate || (config.useAnimation && !immediate);

      if (shouldAnimate) {
        await _mapController!.animateCamera(
          CameraUpdate.newCameraPosition(cameraPosition),
        );
      } else {
        // Instant update - map moves, delivery stays centered
        await _mapController!.moveCamera(
          CameraUpdate.newCameraPosition(cameraPosition),
        );
      }

      // Track last applied values
      _lastCameraTarget = target;
      _lastAppliedBearing = bearing;

      _animationCompleter?.complete();
    } catch (e) {
      _animationCompleter?.completeError(e);
      DebugHelper.logError('Camera update error', error: e);
    } finally {
      _isAnimating = false;
      _animationCompleter = null;
    }
  }

  /// Calculate forward offset position
  /// Moves camera target backward so delivery appears in lower portion of screen
  LatLng _calculateForwardOffset(LatLng position, double bearing, double offsetMeters) {
    final bearingRad = bearing * math.pi / 180;
    const earthRadius = 6371000.0;

    final latOffset = -offsetMeters * math.cos(bearingRad) / earthRadius * (180 / math.pi);
    final lngOffset = -offsetMeters * math.sin(bearingRad) /
        (earthRadius * math.cos(position.latitude * math.pi / 180)) * (180 / math.pi);

    return LatLng(
      position.latitude + latOffset,
      position.longitude + lngOffset,
    );
  }

  /// Cancel current animation
  void _cancelAnimation() {
    if (_isAnimating) {
      _isAnimating = false;
      _animationCompleter?.completeError('Cancelled');
      _animationCompleter = null;
    }
  }

  /// Start auto-recenter timer
  void _startAutoRecenterTimer() {
    _cancelAutoRecenterTimer();

    _autoRecenterTimer = Timer(_autoRecenterDelay, () {
      if (!_isUserInteracting && !_isAutoFollowEnabled) {
        DebugHelper.logInfo('Auto-recentering after user inactivity');
        recenter(animate: true);
      }
    });
  }

  /// Cancel auto-recenter timer
  void _cancelAutoRecenterTimer() {
    _autoRecenterTimer?.cancel();
    _autoRecenterTimer = null;
  }

  /// Calculate bounds for a list of points
  LatLngBounds _calculateBounds(List<LatLng> points) {
    double minLat = points.first.latitude;
    double maxLat = points.first.latitude;
    double minLng = points.first.longitude;
    double maxLng = points.first.longitude;

    for (final point in points) {
      minLat = math.min(minLat, point.latitude);
      maxLat = math.max(maxLat, point.latitude);
      minLng = math.min(minLng, point.longitude);
      maxLng = math.max(maxLng, point.longitude);
    }

    return LatLngBounds(
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );
  }
}
