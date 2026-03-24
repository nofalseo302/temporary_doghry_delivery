import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:equatable/equatable.dart';

/// Camera follow mode
enum CameraMode {
  /// Camera doesn't follow delivery, user can pan freely
  idle,
  
  /// Camera follows delivery with smooth animations and look-ahead
  follow,
}

/// Map state representing current map UI state
class MapState extends Equatable {
  final LatLng? driverLocation;
  final LatLng? pickupLocation;
  final LatLng? destinationLocation;
  final List<LatLng> routePoints;
  final Set<Marker> markers;
  final Set<Polyline> polylines;
  
  // Trip state
  final bool hasTripActive;
  final bool hasArrivedAtPickup;
  
  // Camera state
  final CameraMode cameraMode;
  final CameraPosition? cameraPosition; // Add camera position
  final bool isMapReady;
  
  // Driver bearing (direction of movement) in degrees (0-360)
  final double? driverBearing;
  
  // UI state
  final bool isLoading;
  final String? errorMessage;

  const MapState({
    this.driverLocation,
    this.pickupLocation,
    this.destinationLocation,
    this.routePoints = const [],
    this.markers = const {},
    this.polylines = const {},
    this.hasTripActive = false,
    this.hasArrivedAtPickup = false,
    this.cameraMode = CameraMode.idle,
    this.cameraPosition,
    this.isMapReady = false,
    this.isLoading = false,
    this.errorMessage,
    this.driverBearing,
  });

  /// Initial state
  factory MapState.initial() => const MapState();

  /// Copy with modifications
  MapState copyWith({
    LatLng? driverLocation,
    LatLng? pickupLocation,
    LatLng? destinationLocation,
    List<LatLng>? routePoints,
    Set<Marker>? markers,
    Set<Polyline>? polylines,
    bool? hasTripActive,
    bool? hasArrivedAtPickup,
    CameraMode? cameraMode,
    CameraPosition? cameraPosition,
    bool? isMapReady,
    bool? isLoading,
    String? errorMessage,
    double? driverBearing,
    bool clearError = false,
  }) {
    return MapState(
      driverLocation: driverLocation ?? this.driverLocation,
      pickupLocation: pickupLocation ?? this.pickupLocation,
      destinationLocation: destinationLocation ?? this.destinationLocation,
      routePoints: routePoints ?? this.routePoints,
      markers: markers ?? this.markers,
      polylines: polylines ?? this.polylines,
      hasTripActive: hasTripActive ?? this.hasTripActive,
      hasArrivedAtPickup: hasArrivedAtPickup ?? this.hasArrivedAtPickup,
      cameraMode: cameraMode ?? this.cameraMode,
      cameraPosition: cameraPosition ?? this.cameraPosition,
      isMapReady: isMapReady ?? this.isMapReady,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      driverBearing: driverBearing ?? this.driverBearing,
    );
  }

  /// Clear trip data
  MapState clearTrip() {
    return copyWith(
      pickupLocation: null,
      destinationLocation: null,
      routePoints: const [],
      polylines: const {},
      hasTripActive: false,
      hasArrivedAtPickup: false,
      cameraMode: CameraMode.idle,
    );
  }

  @override
  List<Object?> get props => [
        driverLocation,
        pickupLocation,
        destinationLocation,
        routePoints,
        markers,
        polylines,
        hasTripActive,
        hasArrivedAtPickup,
        cameraMode,
        cameraPosition,
        isMapReady,
        isLoading,
        errorMessage,
        driverBearing,
      ];

  @override
  String toString() {
    return 'MapState(delivery: $driverLocation, trip: $hasTripActive, cameraMode: $cameraMode)';
  }
}


