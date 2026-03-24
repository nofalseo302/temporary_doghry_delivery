import 'dart:async';
import 'dart:math' as math;
import 'package:delivery/core/services/location_service.dart';
import 'package:delivery/core/socket/socket_manager.dart';
import 'package:delivery/core/helpers/debugging_helper.dart';
import 'package:delivery/features/home/logic/cubit/trip_state_cubit.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// Service responsible for tracking trip location and sending updates to server
/// FIX: Uses consolidated LocationService instead of creating duplicate GPS stream
/// FIX: Adds rate limiting for socket emissions
class TripLocationTrackingService {
  static final TripLocationTrackingService _instance = TripLocationTrackingService._internal();
  factory TripLocationTrackingService() => _instance;
  TripLocationTrackingService._internal();

  LocationService? _locationService;
  StreamSubscription<CurrentTripState>? _tripStateSubscription;
  Function()? _locationListener;
  SocketManager? _socketManager;
  TripStateCubit? _tripStateCubit;
  
  String? _currentTripId;
  bool _isTracking = false;
  bool _isInitialized = false;
  
  // Rate limiting for socket emissions (prevent spam)
  DateTime? _lastEmissionTime;
  static const Duration minEmissionInterval = Duration(seconds: 2); // Max 1 update every 2 seconds
  LatLng? _lastEmittedLocation;

  /// Initialize the service with required dependencies
  /// FIX: Requires LocationService instance (consolidated, not creates new stream)
  void initialize({
    required LocationService locationService,
    required SocketManager socketManager,
    required TripStateCubit tripStateCubit,
  }) {
    if (_isInitialized) {
      DebugHelper.logWarning('TripLocationTrackingService already initialized');
      return;
    }

    _locationService = locationService;
    _socketManager = socketManager;
    _tripStateCubit = tripStateCubit;
    _isInitialized = true;

    DebugHelper.logInfo('TripLocationTrackingService initialized');

    // Listen to trip state changes
    _listenToTripState();
  }

  /// Listen to trip state changes and start/stop tracking accordingly
  void _listenToTripState() {
    if (_tripStateCubit == null) return;

    _tripStateSubscription?.cancel();
    _tripStateSubscription = _tripStateCubit!.stream.listen((tripState) {
      final isTripInProgress = tripState.tripSheetState == TripSheetState.tripInProgress;
      final hasTrip = tripState.currentTrip != null;
      final tripId = tripState.currentTrip?.tripId;

      // If trip is in progress, start tracking
      if (isTripInProgress && hasTrip && tripId != null) {
        if (!_isTracking || _currentTripId != tripId) {
          _startTracking(tripId);
        }
      } else {
        // If trip is not in progress, stop tracking
        if (_isTracking) {
          _stopTracking();
        }
      }
    });
  }

  /// Start tracking location for a trip
  /// FIX: Uses LocationService listener instead of creating new GPS stream
  Future<void> _startTracking(String tripId) async {
    if (_isTracking && _currentTripId == tripId) {
      DebugHelper.logInfo('Already tracking trip: $tripId');
      return;
    }

    if (_locationService == null || _socketManager == null) {
      DebugHelper.logError('TripLocationTrackingService not initialized');
      return;
    }

    _currentTripId = tripId;
    _isTracking = true;
    _lastEmissionTime = null;
    _lastEmittedLocation = null;

    DebugHelper.logInfo('Starting trip location tracking for trip: $tripId');

    // FIX: Ensure LocationService is tracking (don't create new stream)
    if (!_locationService!.isTracking) {
      final success = await _locationService!.startTracking();
      if (!success) {
        DebugHelper.logError('Failed to start location tracking');
        _isTracking = false;
        return;
      }
    }

    // FIX: Add listener to consolidated LocationService instead of creating new stream
    _setupLocationListener();
  }

  /// Setup listener for location updates from consolidated LocationService
  void _setupLocationListener() {
    if (_locationService == null) return;

    // Remove existing listener if any
    _locationListener?.call();

    // Add listener to consolidated LocationService
    _locationListener = _locationService!.addListener(_handleLocationUpdate);

    DebugHelper.logInfo('Location listener setup complete (using consolidated LocationService)');
  }

  /// Handle location update and send to server
  /// FIX: Adds rate limiting to prevent socket spam
  void _handleLocationUpdate(EnhancedLocation location) {
    if (!_isTracking || _currentTripId == null || _socketManager == null) {
      return;
    }

    // Check if socket is connected before sending
    if (!_socketManager!.isConnected) {
      DebugHelper.logWarning('Socket not connected, cannot send trip location update');
      return;
    }

    // FIX: Rate limiting - don't emit too frequently
    final now = DateTime.now();
    if (_lastEmissionTime != null) {
      final timeSinceLastEmission = now.difference(_lastEmissionTime!);
      if (timeSinceLastEmission < minEmissionInterval) {
        // Skip this update - too soon
        return;
      }
    }

    // FIX: Distance filtering - don't emit if location hasn't changed much
    final currentPosition = location.smoothedPosition ?? location.position;
    if (_lastEmittedLocation != null) {
      final distance = _calculateDistance(_lastEmittedLocation!, currentPosition);
      if (distance < 10.0) {
        // Location hasn't changed significantly (< 10m), skip
        return;
      }
    }

    // Send location update to server
    try {
      _socketManager!.emitTripUpdateLocation(
        _currentTripId!,
        currentPosition.latitude,
        currentPosition.longitude,
        location.bearing ?? 0.0,
      );

      _lastEmissionTime = now;
      _lastEmittedLocation = currentPosition;

      DebugHelper.logInfo(
        'Trip location update sent: tripId=$_currentTripId, '
        'lat=${currentPosition.latitude.toStringAsFixed(6)}, '
        'lng=${currentPosition.longitude.toStringAsFixed(6)}',
      );
    } catch (e) {
      DebugHelper.logError('Error sending trip location update', error: e);
    }
  }

  /// Calculate distance between two points (Haversine)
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

  /// Stop tracking location
  void _stopTracking() {
    if (!_isTracking) return;

    DebugHelper.logInfo('Stopping trip location tracking for trip: $_currentTripId');

    _locationListener?.call();
    _locationListener = null;
    _currentTripId = null;
    _isTracking = false;
    _lastEmissionTime = null;
    _lastEmittedLocation = null;

    DebugHelper.logInfo('Trip location tracking stopped');
  }

  /// Manually start tracking (can be called when trip starts)
  Future<void> startTracking(String tripId) async {
    await _startTracking(tripId);
  }

  /// Manually stop tracking (can be called when trip ends)
  void stopTracking() {
    _stopTracking();
  }

  /// Check if currently tracking
  bool get isTracking => _isTracking;

  /// Get current trip ID being tracked
  String? get currentTripId => _currentTripId;

  /// Dispose the service and clean up resources
  void dispose() {
    DebugHelper.logInfo('Disposing TripLocationTrackingService');
    _stopTracking();
    _tripStateSubscription?.cancel();
    _tripStateSubscription = null;
    _locationService = null;
    _socketManager = null;
    _tripStateCubit = null;
    _isInitialized = false;
  }
}
