import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:delivery/core/services/navigation_camera_controller.dart';
import 'package:delivery/core/services/navigation_route_service.dart';
import 'package:delivery/core/services/location_service.dart';
import 'package:delivery/core/helpers/debugging_helper.dart';
import 'package:delivery/features/home/data/repositories/directions_repo.dart';
import 'package:geolocator/geolocator.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'navigation_state.dart';

/// Cubit for managing in-app navigation with professional camera following
///
/// Features:
/// - Auto re-routing when delivery goes off-route
/// - Driven distance calculation from GPS points
/// - Off-route detection with configurable threshold
/// - Professional camera following via NavigationCameraController
/// - Smooth bearing-based camera rotation
///
/// Camera Management:
/// - Camera updates are delegated to NavigationCameraController
/// - Following mode automatically enabled when navigation starts
/// - User can pause/resume following by interacting with map
class NavigationCubit extends Cubit<NavigationState> {
  NavigationCubit({
    required this.locationService,
    required this.cameraController,
    required this.directionsRepository,
  }) : super(NavigationState.initial()) {
    // Listen to location updates from consolidated LocationService
    _locationListener = locationService.addListener(_handleLocationUpdate);

    // Listen to camera mode changes
    cameraController.addModeChangeListener(_onCameraModeChanged);
  }

  final LocationService locationService;
  final NavigationCameraController cameraController;
  final DirectionsRepository directionsRepository;
  final Connectivity _connectivity = Connectivity();
  
  StreamSubscription<Position>? _positionSubscription;
  LatLng? _previousLocation;
  
  // Track furthest point reached to prevent backtracking
  int _furthestRoutePointIndex = 0;
  
  // Location listener handle
  Function()? _locationListener;
  
  // Re-routing state
  bool _isRerouting = false;
  Timer? _rerouteCheckTimer;
  static const Duration _rerouteCheckInterval = Duration(seconds: 5);
  static const double _offRouteThresholdMeters = 30.0;

  // Driven distance tracking
  final List<LatLng> _gpsHistory = [];
  static const int _maxGpsHistorySize = 1000;
  double _totalDrivenDistance = 0.0;

  /// Called when camera mode changes (from NavigationCameraController)
  void _onCameraModeChanged(NavigationCameraMode mode) {
    final isFollowing = mode == NavigationCameraMode.following;

    if (state.isFollowingCamera != isFollowing) {
      emit(state.copyWith(isFollowingCamera: isFollowing));

      if (!isFollowing && state.isActive) {
        DebugHelper.logInfo('NavigationCubit: Camera following paused by user');
      }
    }
  }

  /// Start navigation to a destination
  Future<void> startNavigation({
    required List<LatLng> routePoints,
    required LatLng destination,
    LatLng? currentLocation,
  }) async {
    if (routePoints.isEmpty) {
      DebugHelper.logError('Cannot start navigation: Route points are empty');
      return;
    }

    final startLocation = currentLocation ?? routePoints.first;
    _previousLocation = startLocation;
    _furthestRoutePointIndex = 0;

    // Reset driven distance tracking
    _totalDrivenDistance = 0.0;
    _gpsHistory.clear();
    _gpsHistory.add(startLocation);

    emit(state.copyWith(
      status: NavigationStatus.running,
      destination: destination,
      fullRoutePoints: routePoints,
      remainingRoutePoints: routePoints,
      drivenRoutePoints: [],
      currentLocation: startLocation,
      isFollowingCamera: true,
      drivenDistance: 0.0,
      isOffRoute: false,
    ));

    // Split route initially
    _updateRouteSplit(startLocation);
    
    // Start off-route detection timer
    _startRerouteCheckTimer();

    // ─── CAMERA: Enable following mode ─────────────────────────────────
    // Calculate initial bearing from first two route points
    double initialBearing = 0.0;
    if (routePoints.length >= 2) {
      initialBearing = NavigationCameraController.calculateBearing(
        routePoints[0],
        routePoints[1],
      );
    }

    // Enable following and recenter camera
    cameraController.enableFollowing(immediate: true);
    await cameraController.recenter(
      currentLocation: startLocation,
      bearing: initialBearing,
    );

    DebugHelper.logInfo('Navigation started to destination: $destination');
  }

  /// Stop navigation
  void stopNavigation() {
    _cancelRerouteCheckTimer();

    // ─── CAMERA: Reset to idle mode ────────────────────────────────────
    cameraController.reset();

    emit(NavigationState.initial());
    _previousLocation = null;
    _furthestRoutePointIndex = 0;
    _totalDrivenDistance = 0.0;
    _gpsHistory.clear();
    _isRerouting = false;
    DebugHelper.logInfo('Navigation stopped');
  }
  
  /// Clear error message
  void clearError() {
    if (state.errorMessage != null) {
      emit(state.copyWith(
        errorMessage: null,
        clearError: true,
      ));
    }
  }

  /// Pause navigation (when user manually pans map)
  void pauseNavigation() {
    if (state.status == NavigationStatus.running) {
      emit(state.copyWith(
        status: NavigationStatus.paused,
        isFollowingCamera: false,
      ));

      // ─── CAMERA: Disable following ───────────────────────────────────
      cameraController.disableFollowing();

      DebugHelper.logInfo('Navigation paused');
    }
  }

  /// Resume navigation (recenter button pressed)
  Future<void> resumeNavigation() async {
    if (state.status == NavigationStatus.paused && state.currentLocation != null) {
      emit(state.copyWith(
        status: NavigationStatus.running,
        isFollowingCamera: true,
      ));

      // ─── CAMERA: Re-enable following and recenter ────────────────────
      await cameraController.recenter(
        currentLocation: state.currentLocation!,
        bearing: state.bearing,
      );

      DebugHelper.logInfo('Navigation resumed');
    }
  }

  /// Handle location update during navigation
  /// Updates: Driven distance, bearing, route split, off-route detection, CAMERA
  void _handleLocationUpdate(EnhancedLocation location) {
    // Don't update if navigation is idle or rerouting
    if (state.isIdle || _isRerouting) return;

    final currentLocation = location.smoothedPosition ?? location.position;
    final previousLocation = _previousLocation ?? currentLocation;

    // Calculate bearing from previous to current location
    final bearing = NavigationRouteService.calculateBearing(
      previousLocation,
      currentLocation,
    );

    // Calculate speed if available
    final speed = location.speed;

    // Update driven distance from GPS points
    _updateDrivenDistance(currentLocation);

    // ─── CAMERA: Update camera position ────────────────────────────────
    // This is called OUTSIDE of build() - handled by NavigationCameraController
    if (state.isActive && state.isFollowingCamera) {
      cameraController.onLocationUpdate(
        currentLocation: currentLocation,
        bearing: bearing,
      );
    }

    // Only update route split and emit state when navigation is ACTIVE
    if (state.isActive) {
      // Update route split (driven vs remaining)
      _updateRouteSplit(currentLocation);

      // Calculate remaining distance
      final remainingDistance = NavigationRouteService.calculateRouteDistance(
        state.remainingRoutePoints,
      );

      // Check if reached destination (within 50 meters)
      if (state.destination != null && remainingDistance < 50.0) {
        _handleDestinationReached();
        return;
      }

      // Only emit state if location or bearing changed significantly
      final shouldEmit = _shouldEmitStateUpdate(currentLocation, bearing);

      if (shouldEmit) {
        emit(state.copyWith(
          currentLocation: currentLocation,
          bearing: bearing,
          speed: speed,
          distanceRemaining: remainingDistance,
          drivenDistance: _totalDrivenDistance,
        ));
      }
    }

    // Update previous location AFTER processing
    _previousLocation = currentLocation;
  }
  
  /// Update driven distance from GPS points
  void _updateDrivenDistance(LatLng currentLocation) {
    if (_previousLocation == null) {
      _gpsHistory.add(currentLocation);
      return;
    }

    // Calculate distance from previous to current location
    final distance = NavigationRouteService.calculateRouteDistance([
      _previousLocation!,
      currentLocation,
    ]);

    // Only add distance if it's significant (> 3 meters to filter GPS noise)
    if (distance > 3.0) {
      _totalDrivenDistance += distance;
      _gpsHistory.add(currentLocation);

      // Limit history size to prevent memory issues
      if (_gpsHistory.length > _maxGpsHistorySize) {
        _gpsHistory.removeAt(0);
      }
    }
  }
  
  /// Handle destination reached
  void _handleDestinationReached() {
    DebugHelper.logInfo('Destination reached! Total distance: ${_totalDrivenDistance.toStringAsFixed(1)}m');
    emit(state.copyWith(
      status: NavigationStatus.finished,
      drivenDistance: _totalDrivenDistance,
    ));
    _cancelRerouteCheckTimer();
  }

  /// Check if state should be emitted (prevents unnecessary rebuilds)
  bool _shouldEmitStateUpdate(LatLng newLocation, double newBearing) {
    // Always emit if this is first location
    if (state.currentLocation == null) return true;

    // Check if location changed significantly (threshold: 3 meters)
    final locationDistance = NavigationRouteService.calculateRouteDistance([
      state.currentLocation!,
      newLocation,
    ]);
    if (locationDistance >= 3.0) return true;

    // Check if bearing changed significantly (threshold: 3 degrees)
    if (state.bearing != null) {
      final bearingDiff = _angleDifference(state.bearing!, newBearing);
      if (bearingDiff.abs() >= 3.0) return true;
    }

    // No significant change, don't emit
    return false;
  }

  /// Calculate angle difference handling 360° wrap
  double _angleDifference(double angle1, double angle2) {
    var diff = angle2 - angle1;
    if (diff > 180) diff -= 360;
    if (diff < -180) diff += 360;
    return diff;
  }

  /// Update route split based on current location
  /// FIX: Uses furthest point tracking to prevent backtracking
  void _updateRouteSplit(LatLng currentLocation) {
    if (state.fullRoutePoints.isEmpty) return;

    final split = NavigationRouteService.splitRoute(
      fullRoute: state.fullRoutePoints,
      currentLocation: currentLocation,
      previousFurthestIndex: _furthestRoutePointIndex,
      thresholdMeters: 20.0, // Reduced from 50m for urban navigation
    );

    // Update furthest point index
    _furthestRoutePointIndex = split.furthestPointIndex;

    // OPTIMIZATION: Only emit if route split actually changed
    // Prevents unnecessary polyline rebuilds
    if (split.drivenPath.length != state.drivenRoutePoints.length ||
        split.remainingPath.length != state.remainingRoutePoints.length) {
      emit(state.copyWith(
        drivenRoutePoints: split.drivenPath,
        remainingRoutePoints: split.remainingPath,
      ));
    }
  }

  /// Get polylines for rendering (driven path + remaining path)
  /// Colors: Dark blue for remaining route, grey for driven route (like Google Maps)
  Set<Polyline> getNavigationPolylines({
    Color remainingColor = const Color(0xFF1A73E8), // Google Maps blue
    Color drivenColor = const Color(0xFF9E9E9E), // Grey for driven path
    double remainingWidth = 6.0,
    double drivenWidth = 5.0,
  }) {
    final polylines = <Polyline>{};

    // Driven path (grey - already traveled)
    if (state.drivenRoutePoints.length > 1) {
      polylines.add(
        Polyline(
          polylineId: const PolylineId('navigation_driven'),
          points: state.drivenRoutePoints,
          color: drivenColor,
          width: drivenWidth.toInt(),
          geodesic: true,
        ),
      );
    }

    // Remaining path (dark blue - upcoming route)
    if (state.remainingRoutePoints.length > 1) {
      polylines.add(
        Polyline(
          polylineId: const PolylineId('navigation_remaining'),
          points: state.remainingRoutePoints,
          color: remainingColor,
          width: remainingWidth.toInt(),
          geodesic: true,
        ),
      );
    }

    return polylines;
  }

  /// Start timer to check for off-route condition
  void _startRerouteCheckTimer() {
    _cancelRerouteCheckTimer();
    _rerouteCheckTimer = Timer.periodic(_rerouteCheckInterval, (_) {
      if (state.isActive && state.currentLocation != null && !_isRerouting) {
        _checkOffRoute();
      }
    });
  }

  /// Cancel reroute check timer
  void _cancelRerouteCheckTimer() {
    _rerouteCheckTimer?.cancel();
    _rerouteCheckTimer = null;
  }

  /// Check if delivery is off-route and trigger re-routing if needed
  void _checkOffRoute() {
    if (state.remainingRoutePoints.isEmpty || state.currentLocation == null) {
      return;
    }

    // Find nearest point on route
    double minDistance = double.infinity;
    for (final point in state.remainingRoutePoints) {
      final distance = NavigationRouteService.calculateRouteDistance([
        state.currentLocation!,
        point,
      ]);
      if (distance < minDistance) {
        minDistance = distance;
      }
    }

    // If distance > threshold, delivery is off-route
    final isOffRoute = minDistance > _offRouteThresholdMeters;

    if (isOffRoute && !state.isOffRoute) {
      DebugHelper.logWarning(
        'Driver is off-route: ${minDistance.toStringAsFixed(1)}m from route (threshold: ${_offRouteThresholdMeters}m)',
      );
      
      // Emit off-route state
      emit(state.copyWith(isOffRoute: true));
      
      // Trigger re-routing
      _triggerRerouting();
    } else if (!isOffRoute && state.isOffRoute) {
      // Back on route
      emit(state.copyWith(isOffRoute: false));
    }
  }

  /// Check network connectivity before re-routing
  Future<bool> _checkConnectivity() async {
    try {
      final result = await _connectivity.checkConnectivity();
      return result != ConnectivityResult.none;
    } catch (e) {
      DebugHelper.logError('Connectivity check failed', error: e);
      return false;
    }
  }

  /// Trigger re-routing from current location to destination
  /// ENHANCED: Network check, retry mechanism with exponential backoff
  Future<void> _triggerRerouting() async {
    if (_isRerouting || state.destination == null || state.currentLocation == null) {
      return;
    }

    // Check network connectivity BEFORE attempting re-routing
    final hasConnectivity = await _checkConnectivity();
    if (!hasConnectivity) {
      DebugHelper.logWarning('Re-routing aborted: No internet connection');
      emit(state.copyWith(
        status: NavigationStatus.running,
        isOffRoute: false,
        errorMessage: 'No internet connection. Using current route.',
        clearError: false,
      ));
      return;
    }

    _isRerouting = true;
    emit(state.copyWith(
      status: NavigationStatus.rerouting,
      errorMessage: null,
      clearError: true,
    ));

    DebugHelper.logInfo('Re-routing from current location to destination...');

    // Retry mechanism with exponential backoff (max 3 attempts)
    const maxRetries = 3;
    const baseDelay = Duration(seconds: 1);
    
    for (int attempt = 0; attempt < maxRetries; attempt++) {
      try {
        // Exponential backoff: 1s, 2s, 4s
        if (attempt > 0) {
          final delay = Duration(milliseconds: baseDelay.inMilliseconds * (1 << (attempt - 1)));
          DebugHelper.logInfo('Re-routing retry attempt ${attempt + 1}/$maxRetries after ${delay.inMilliseconds}ms');
          await Future.delayed(delay);
          
          // Check connectivity again before retry
          final stillConnected = await _checkConnectivity();
          if (!stillConnected) {
            DebugHelper.logWarning('Re-routing aborted: Lost internet connection during retry');
            emit(state.copyWith(
              status: NavigationStatus.running,
              isOffRoute: false,
              errorMessage: 'Internet connection lost. Using current route.',
              clearError: false,
            ));
            _isRerouting = false;
            return;
          }
        }

        // Fetch new route from current location to destination
        final result = await directionsRepository.getDirections(
          origin: state.currentLocation!,
          destination: state.destination!,
          mode: 'driving',
          useCache: false, // Don't use cache for re-routing
        ).timeout(
          const Duration(seconds: 10),
          onTimeout: () {
            return DirectionsResult.failure('Request timeout');
          },
        );

        if (result.isSuccess && result.data != null) {
          final newRoute = result.data!.polylinePoints;
          
          if (newRoute.isNotEmpty) {
            // Reset route tracking
            _furthestRoutePointIndex = 0;
            
            // Update state with new route
            emit(state.copyWith(
              status: NavigationStatus.running,
              fullRoutePoints: newRoute,
              remainingRoutePoints: newRoute,
              drivenRoutePoints: [],
              isOffRoute: false,
              errorMessage: null,
              clearError: true,
            ));

            // Update route split
            _updateRouteSplit(state.currentLocation!);

            DebugHelper.logInfo('Re-routing successful: ${newRoute.length} points');
            _isRerouting = false;
            return; // Success - exit retry loop
          } else {
            DebugHelper.logError('Re-routing failed: Empty route returned');
            // Continue to retry
          }
        } else {
          DebugHelper.logError('Re-routing failed (attempt ${attempt + 1}/$maxRetries): ${result.error}');
          // Continue to retry unless last attempt
          if (attempt == maxRetries - 1) {
            // Last attempt failed
            emit(state.copyWith(
              status: NavigationStatus.running,
              isOffRoute: false,
              errorMessage: 'Failed to get new route. Using current route.',
              clearError: false,
            ));
          }
        }
      } catch (e) {
        DebugHelper.logError('Re-routing error (attempt ${attempt + 1}/$maxRetries)', error: e);
        if (attempt == maxRetries - 1) {
          // Last attempt failed
          emit(state.copyWith(
            status: NavigationStatus.running,
            isOffRoute: false,
            errorMessage: 'Re-routing failed. Using current route.',
            clearError: false,
          ));
        }
      }
    }

    _isRerouting = false;
  }

  /// Manually trigger re-routing (can be called from UI)
  Future<void> reroute() async {
    await _triggerRerouting();
  }

  @override
  Future<void> close() {
    _cancelRerouteCheckTimer();
    _locationListener?.call();
    _positionSubscription?.cancel();
    return super.close();
  }
}
