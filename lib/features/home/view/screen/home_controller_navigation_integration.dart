import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../../core/helpers/debugging_helper.dart';
import '../../logic/cubit/navigation_cubit.dart';
import '../../cubit/map_cubit.dart';
import '../../data/models/trip_assigned_model.dart';

/// Extension to add navigation integration to HomeController
extension NavigationIntegration on Object {
  /// Start navigation after trip is assigned (Phase 1: to pickup)
  Future<void> startNavigationToPickup({
    required NavigationCubit navigationCubit,
    required MapCubit mapCubit,
    required TripAssignedModel tripAssigned,
  }) async {
    DebugHelper.logInfo('Starting navigation to pickup location');
    final pickupLocation = LatLng(
      tripAssigned.pickupLocation.lat,
      tripAssigned.pickupLocation.lng,
    );

    final driverLocation = mapCubit.state.driverLocation;
    if (driverLocation == null) {
      DebugHelper.logWarning('Cannot start navigation: Driver location is null');
      return;
    }

    // Get route points from MapCubit state (already fetched)
    final routePoints = mapCubit.state.routePoints;
    if (routePoints.isEmpty) {
      DebugHelper.logWarning('Cannot start navigation: Route points are empty');
      return;
    }

    // Start navigation
    await navigationCubit.startNavigation(
      routePoints: routePoints,
      destination: pickupLocation,
      currentLocation: driverLocation,
    );
  }

  /// Start navigation after stop is reached (Phase 2: to next stop or destination)
  Future<void> startNavigationToNextDestination({
    required NavigationCubit navigationCubit,
    required MapCubit mapCubit,
    required LatLng destination,
  }) async {
    DebugHelper.logInfo('Starting navigation to next destination');

    final driverLocation = mapCubit.state.driverLocation;
    if (driverLocation == null) {
      DebugHelper.logWarning('Cannot start navigation: Driver location is null');
      return;
    }

    // Get route points from MapCubit state (already fetched)
    final routePoints = mapCubit.state.routePoints;
    if (routePoints.isEmpty) {
      DebugHelper.logWarning('Cannot start navigation: Route points are empty');
      return;
    }

    // Start navigation
    await navigationCubit.startNavigation(
      routePoints: routePoints,
      destination: destination,
      currentLocation: driverLocation,
    );
  }
}

