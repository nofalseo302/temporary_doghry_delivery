import 'package:equatable/equatable.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// Navigation state enum
enum NavigationStatus {
  /// Navigation is not active
  idle,
  
  /// Navigation is actively running (camera following, route updating)
  running,
  
  /// Navigation is paused (user manually panned map)
  paused,
  
  /// Navigation is re-routing (fetching new route after off-route detection)
  rerouting,
  
  /// Navigation finished (reached destination)
  finished,
}

/// Navigation state
class NavigationState extends Equatable {
  final NavigationStatus status;
  final LatLng? currentLocation;
  final LatLng? destination;
  final List<LatLng> fullRoutePoints;
  final List<LatLng> remainingRoutePoints;
  final List<LatLng> drivenRoutePoints;
  final double? bearing; // Current bearing in degrees (0-360)
  final double? speed; // Speed in m/s (optional, for debug)
  final bool isFollowingCamera; // Camera follow state
  final double? distanceRemaining; // Distance to destination in meters
  final int? timeRemaining; // Estimated time remaining in seconds
  final double drivenDistance; // Total distance driven in meters (calculated from GPS points)
  final bool isOffRoute; // Whether delivery is currently off-route
  final String? errorMessage; // Error message if navigation fails (non-blocking)

  const NavigationState({
    this.status = NavigationStatus.idle,
    this.currentLocation,
    this.destination,
    this.fullRoutePoints = const [],
    this.remainingRoutePoints = const [],
    this.drivenRoutePoints = const [],
    this.bearing,
    this.speed,
    this.isFollowingCamera = true,
    this.distanceRemaining,
    this.timeRemaining,
    this.drivenDistance = 0.0,
    this.isOffRoute = false,
    this.errorMessage,
  });

  /// Initial state
  factory NavigationState.initial() => const NavigationState();

  /// Copy with modifications
  NavigationState copyWith({
    NavigationStatus? status,
    LatLng? currentLocation,
    LatLng? destination,
    List<LatLng>? fullRoutePoints,
    List<LatLng>? remainingRoutePoints,
    List<LatLng>? drivenRoutePoints,
    double? bearing,
    double? speed,
    bool? isFollowingCamera,
    double? distanceRemaining,
    int? timeRemaining,
    double? drivenDistance,
    bool? isOffRoute,
    String? errorMessage,
    bool clearRoute = false,
    bool clearError = false,
  }) {
    return NavigationState(
      status: status ?? this.status,
      currentLocation: currentLocation ?? this.currentLocation,
      destination: destination ?? this.destination,
      fullRoutePoints: clearRoute ? [] : (fullRoutePoints ?? this.fullRoutePoints),
      remainingRoutePoints: clearRoute ? [] : (remainingRoutePoints ?? this.remainingRoutePoints),
      drivenRoutePoints: clearRoute ? [] : (drivenRoutePoints ?? this.drivenRoutePoints),
      bearing: bearing ?? this.bearing,
      speed: speed ?? this.speed,
      isFollowingCamera: isFollowingCamera ?? this.isFollowingCamera,
      distanceRemaining: distanceRemaining ?? this.distanceRemaining,
      timeRemaining: timeRemaining ?? this.timeRemaining,
      drivenDistance: drivenDistance ?? this.drivenDistance,
      isOffRoute: isOffRoute ?? this.isOffRoute,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  /// Check if navigation is active
  bool get isActive => status == NavigationStatus.running;

  /// Check if navigation is idle
  bool get isIdle => status == NavigationStatus.idle;

  /// Check if navigation is paused
  bool get isPaused => status == NavigationStatus.paused;
  
  /// Check if navigation is re-routing
  bool get isRerouting => status == NavigationStatus.rerouting;
  
  /// Check if navigation is finished
  bool get isFinished => status == NavigationStatus.finished;

  @override
  List<Object?> get props => [
        status,
        currentLocation,
        destination,
        fullRoutePoints,
        remainingRoutePoints,
        drivenRoutePoints,
        bearing,
        speed,
        isFollowingCamera,
        distanceRemaining,
        timeRemaining,
        drivenDistance,
        isOffRoute,
        errorMessage,
      ];
}

