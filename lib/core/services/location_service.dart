import 'dart:async';
import 'dart:math' as math;
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../helpers/debugging_helper.dart';

/// Configuration for location tracking
class LocationConfig {
  final LocationAccuracy accuracy;
  final int distanceFilterMeters;
  final double maxAccuracyMeters; // Maximum acceptable GPS accuracy
  final Duration rateLimit; // Minimum time between emissions

  const LocationConfig({
    this.accuracy = LocationAccuracy.high,
    this.distanceFilterMeters = 10,
    this.maxAccuracyMeters = 50.0, // Reject GPS updates > 50m accuracy
    this.rateLimit = const Duration(milliseconds: 500), // Max 2 updates/second
  });

  static const LocationConfig production = LocationConfig(
    accuracy: LocationAccuracy.high,
    distanceFilterMeters: 10,
    maxAccuracyMeters: 50.0,
    rateLimit: Duration(milliseconds: 500),
  );

  static const LocationConfig highFrequency = LocationConfig(
    accuracy: LocationAccuracy.best,
    distanceFilterMeters: 5,
    maxAccuracyMeters: 30.0,
    rateLimit: Duration(milliseconds: 250),
  );
}

/// Enhanced location data with position, accuracy, and smoothed values
class EnhancedLocation {
  final LatLng position;
  final double accuracy; // meters
  final DateTime timestamp;
  final LatLng? smoothedPosition; // Low-pass filtered position
  final double? bearing; // Movement bearing in degrees (0-360)
  final double? speed; // Speed in m/s

  const EnhancedLocation({
    required this.position,
    required this.accuracy,
    required this.timestamp,
    this.smoothedPosition,
    this.bearing,
    this.speed,
  });

  @override
  String toString() {
    return 'EnhancedLocation(pos: ${position.latitude.toStringAsFixed(6)}, '
        '${position.longitude.toStringAsFixed(6)}, accuracy: ${accuracy.toStringAsFixed(1)}m)';
  }
}

/// Consolidated location service with filtering, smoothing, and validation
/// Fixes: Duplicate streams, no filtering, no smoothing, no accuracy check
class LocationService {
  LocationService({
    LocationConfig? config,
  }) : _config = config ?? LocationConfig.production;

  final LocationConfig _config;
  final List<Function(EnhancedLocation)> _listeners = [];
  
  StreamSubscription<Position>? _positionSubscription;
  LatLng? _lastPosition;
  LatLng? _lastEmittedPosition;
  DateTime? _lastEmissionTime;
  bool _isTracking = false;
  
  // Rate limiting
  Timer? _rateLimitTimer;
  Position? _pendingPosition;
  
  // Low-pass filter for smoothing (Exponential Moving Average)
  LatLng? _smoothedPosition;
  static const double _smoothingAlpha = 0.7; // 70% new, 30% old
  
  // Bearing calculation
  final List<LatLng> _recentPositions = [];
  static const int _bearingHistorySize = 3;
  
  // Track last known values for dead-reckoning (future enhancement)
  double? _lastKnownBearing;
  double? _lastKnownSpeed;

  /// Add listener for location updates
  /// Returns a function to remove the listener
  Function() addListener(Function(EnhancedLocation) listener) {
    _listeners.add(listener);
    return () => _listeners.remove(listener);
  }

  /// Remove all listeners
  void clearListeners() {
    _listeners.clear();
  }

  /// Check and request location permissions
  Future<bool> checkAndRequestPermissions() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          DebugHelper.logWarning('Location permission denied');
          return false;
        }
      }
      
      if (permission == LocationPermission.deniedForever) {
        DebugHelper.logWarning('Location permission denied forever');
        return false;
      }
      
      return true;
    } catch (e) {
      DebugHelper.logError('Error checking permissions', error: e);
      return false;
    }
  }

  /// Check if location services are enabled
  Future<bool> isLocationServiceEnabled() async {
    try {
      return await Geolocator.isLocationServiceEnabled();
    } catch (e) {
      return false;
    }
  }

  /// Get current location (one-time)
  Future<EnhancedLocation?> getCurrentLocation() async {
    try {
      final hasPermission = await checkAndRequestPermissions();
      if (!hasPermission) return null;

      final serviceEnabled = await isLocationServiceEnabled();
      if (!serviceEnabled) {
        DebugHelper.logWarning('Location services disabled');
        return null;
      }

      Position position;
      try {
        position = await Geolocator.getCurrentPosition(
          desiredAccuracy: _config.accuracy,
          timeLimit: const Duration(seconds: 15),
        );
      } catch (e) {
        final lastPosition = await Geolocator.getLastKnownPosition();
        if (lastPosition != null) {
          position = lastPosition;
        } else {
          DebugHelper.logWarning('Failed to get current location');
          return null;
        }
      }

      // Validate accuracy
      if (position.accuracy > _config.maxAccuracyMeters) {
        DebugHelper.logWarning(
          'GPS accuracy ${position.accuracy.toStringAsFixed(1)}m exceeds max ${_config.maxAccuracyMeters}m',
        );
        return null;
      }

      return _createEnhancedLocation(position);
    } catch (e) {
      DebugHelper.logError('Error getting current location', error: e);
      return null;
    }
  }

  /// Start tracking location with filtering, smoothing, and validation
  Future<bool> startTracking() async {
    if (_isTracking) {
      DebugHelper.logInfo('LocationService: Already tracking');
      return true;
    }

    // Check permissions BEFORE starting stream
    final hasPermission = await checkAndRequestPermissions();
    if (!hasPermission) {
      DebugHelper.logError('LocationService: Permission denied, cannot start tracking');
      return false;
    }

    final serviceEnabled = await isLocationServiceEnabled();
    if (!serviceEnabled) {
      DebugHelper.logError('LocationService: Location services disabled');
      return false;
    }

    _isTracking = true;
    _lastPosition = null;
    _lastEmittedPosition = null;
    _lastEmissionTime = null;
    _smoothedPosition = null;
    _recentPositions.clear();

    DebugHelper.logInfo('LocationService: Starting location tracking');

    // Start GPS position stream with distance filter
    final locationSettings = LocationSettings(
      accuracy: _config.accuracy,
      distanceFilter: _config.distanceFilterMeters,
    );

    _positionSubscription = Geolocator.getPositionStream(
      locationSettings: locationSettings,
    ).listen(
      _handlePositionUpdate,
      onError: (error) {
        DebugHelper.logError('Location stream error', error: error);
        // Continue tracking on error (GPS temporarily lost)
        _startDeadReckoning();
      },
      cancelOnError: false,
    );

    return true;
  }

  /// Stop location tracking
  void stopTracking() {
    if (!_isTracking) return;

    DebugHelper.logInfo('LocationService: Stopping location tracking');

    _positionSubscription?.cancel();
    _positionSubscription = null;
    _rateLimitTimer?.cancel();
    _rateLimitTimer = null;
    _pendingPosition = null;

    _isTracking = false;
    _lastPosition = null;
    _lastEmittedPosition = null;
    _lastEmissionTime = null;
    _smoothedPosition = null;
    _recentPositions.clear();
  }

  /// Handle position update from GPS stream
  /// Implements: Accuracy validation, distance filtering, rate limiting, smoothing
  void _handlePositionUpdate(Position position) {
    // Validate GPS accuracy BEFORE processing
    if (position.accuracy > _config.maxAccuracyMeters) {
      DebugHelper.logWarning(
        'Rejecting GPS update: accuracy ${position.accuracy.toStringAsFixed(1)}m > max ${_config.maxAccuracyMeters}m',
      );
      return;
    }

    final currentPosition = LatLng(position.latitude, position.longitude);

    // Distance filtering: Skip if movement too small
    if (_lastEmittedPosition != null) {
      final distance = _calculateDistance(_lastEmittedPosition!, currentPosition);
      if (distance < _config.distanceFilterMeters) {
        // Update internal state but don't emit
        _updateInternalState(currentPosition, position);
        return;
      }
    }

    // Rate limiting: Throttle emissions
    final now = DateTime.now();
    if (_lastEmissionTime != null) {
      final timeSinceLastEmission = now.difference(_lastEmissionTime!);
      if (timeSinceLastEmission < _config.rateLimit) {
        // Store as pending and emit after rate limit
        _pendingPosition = position;
        if (_rateLimitTimer == null || !_rateLimitTimer!.isActive) {
          _rateLimitTimer = Timer(
            _config.rateLimit - timeSinceLastEmission,
            _emitPendingPosition,
          );
        }
        return;
      }
    }

    // Process and emit immediately
    _processAndEmit(position, currentPosition);
  }

  /// Process position and emit to listeners
  void _processAndEmit(Position position, LatLng currentPosition) {
    // Update internal state (for smoothing, bearing calculation)
    _updateInternalState(currentPosition, position);

    // Calculate smoothed position using low-pass filter (Exponential Moving Average)
    final smoothed = _calculateSmoothedPosition(currentPosition);

    // Calculate bearing from recent positions
    final bearing = _calculateBearing();

    // Calculate speed if we have previous position
    double? speed;
    if (_lastPosition != null && _lastEmissionTime != null) {
      final timeDiff = DateTime.now().difference(_lastEmissionTime!).inSeconds;
      if (timeDiff > 0) {
        final distance = _calculateDistance(_lastPosition!, currentPosition);
        speed = distance / timeDiff; // m/s
      }
    }

    // Create enhanced location
    final enhancedLocation = EnhancedLocation(
      position: currentPosition,
      accuracy: position.accuracy,
      timestamp: DateTime.now(),
      smoothedPosition: smoothed,
      bearing: bearing,
      speed: speed,
    );

    // Emit to all listeners
    _emitToListeners(enhancedLocation);

    // Update tracking variables
    _lastEmittedPosition = currentPosition;
    _lastEmissionTime = DateTime.now();
    _lastKnownBearing = bearing;
    _lastKnownSpeed = speed;
  }

  /// Update internal state for smoothing and bearing calculation
  void _updateInternalState(LatLng currentPosition, Position position) {
    _lastPosition = currentPosition;

    // Add to recent positions for bearing calculation
    _recentPositions.add(currentPosition);
    if (_recentPositions.length > _bearingHistorySize) {
      _recentPositions.removeAt(0);
    }

    // Update smoothed position (for first position, use it directly)
    if (_smoothedPosition == null) {
      _smoothedPosition = currentPosition;
    }
  }

  /// Calculate smoothed position using Exponential Moving Average (EMA)
  /// Low-pass filter reduces GPS jitter
  LatLng _calculateSmoothedPosition(LatLng currentPosition) {
    if (_smoothedPosition == null) {
      _smoothedPosition = currentPosition;
      return currentPosition;
    }

    // EMA: new = alpha * current + (1 - alpha) * old
    final smoothedLat = _smoothingAlpha * currentPosition.latitude +
        (1 - _smoothingAlpha) * _smoothedPosition!.latitude;
    final smoothedLng = _smoothingAlpha * currentPosition.longitude +
        (1 - _smoothingAlpha) * _smoothedPosition!.longitude;

    _smoothedPosition = LatLng(smoothedLat, smoothedLng);
    return _smoothedPosition!;
  }

  /// Calculate bearing from recent position history
  /// Uses last 2-3 points for more stable bearing
  double? _calculateBearing() {
    if (_recentPositions.length < 2) {
      return _lastKnownBearing;
    }

    // Use last 2 positions for bearing
    final from = _recentPositions[_recentPositions.length - 2];
    final to = _recentPositions.last;

    final bearing = _calculateBearingBetweenPoints(from, to);

    // Smooth bearing changes (avoid sudden jumps)
    if (_lastKnownBearing != null) {
      final bearingDiff = _angleDifference(_lastKnownBearing!, bearing);
      
      // If change is too large (>45°), likely GPS error - use previous bearing
      if (bearingDiff.abs() > 45.0) {
        return _lastKnownBearing;
      }
      
      // Smooth: 80% new, 20% old
      final smoothedBearing = _lastKnownBearing! + (bearingDiff * 0.8);
      return (smoothedBearing + 360) % 360;
    }

    return bearing;
  }

  /// Calculate bearing between two points (0-360 degrees, 0 = North)
  double _calculateBearingBetweenPoints(LatLng from, LatLng to) {
    final lat1Rad = from.latitude * (math.pi / 180);
    final lat2Rad = to.latitude * (math.pi / 180);
    final deltaLngRad = (to.longitude - from.longitude) * (math.pi / 180);

    final y = math.sin(deltaLngRad) * math.cos(lat2Rad);
    final x = math.cos(lat1Rad) * math.sin(lat2Rad) -
        math.sin(lat1Rad) * math.cos(lat2Rad) * math.cos(deltaLngRad);

    final bearingRad = math.atan2(y, x);
    final bearingDeg = bearingRad * (180 / math.pi);

    // Normalize to 0-360
    return (bearingDeg + 360) % 360;
  }

  /// Calculate angle difference handling 360° wrap
  double _angleDifference(double angle1, double angle2) {
    var diff = angle2 - angle1;
    if (diff > 180) diff -= 360;
    if (diff < -180) diff += 360;
    return diff;
  }

  /// Calculate distance between two points using Haversine formula
  double _calculateDistance(LatLng point1, LatLng point2) {
    const double earthRadius = 6371000; // meters
    final lat1Rad = point1.latitude * (math.pi / 180);
    final lat2Rad = point2.latitude * (math.pi / 180);
    final deltaLatRad = (point2.latitude - point1.latitude) * (math.pi / 180);
    final deltaLngRad = (point2.longitude - point1.longitude) * (math.pi / 180);

    final a = math.sin(deltaLatRad / 2) * math.sin(deltaLatRad / 2) +
        math.cos(lat1Rad) *
            math.cos(lat2Rad) *
            math.sin(deltaLngRad / 2) *
            math.sin(deltaLngRad / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));

    return earthRadius * c;
  }

  /// Emit pending position after rate limit
  void _emitPendingPosition() {
    if (_pendingPosition != null) {
      final position = _pendingPosition!;
      _pendingPosition = null;
      final currentPosition = LatLng(position.latitude, position.longitude);
      _processAndEmit(position, currentPosition);
    }
    _rateLimitTimer = null;
  }

  /// Emit to all listeners
  void _emitToListeners(EnhancedLocation location) {
    for (final listener in _listeners) {
      try {
        listener(location);
      } catch (e) {
        DebugHelper.logError('Error in location listener', error: e);
      }
    }
  }

  /// Start dead-reckoning when GPS is lost
  void _startDeadReckoning() {
    if (_lastEmittedPosition == null || _lastKnownBearing == null || _lastKnownSpeed == null) {
      return; // Can't do dead-reckoning without previous data
    }

    DebugHelper.logWarning('LocationService: GPS lost (dead-reckoning not yet implemented)');
  }

  /// Create EnhancedLocation from Position
  EnhancedLocation _createEnhancedLocation(Position position) {
    return EnhancedLocation(
      position: LatLng(position.latitude, position.longitude),
      accuracy: position.accuracy,
      timestamp: DateTime.now(),
    );
  }

  /// Check if currently tracking
  bool get isTracking => _isTracking;

  /// Get last known position
  LatLng? get lastPosition => _lastEmittedPosition;

  /// Get last known bearing
  double? get lastBearing => _lastKnownBearing;

  /// Dispose resources
  void dispose() {
    stopTracking();
    clearListeners();
  }
}
