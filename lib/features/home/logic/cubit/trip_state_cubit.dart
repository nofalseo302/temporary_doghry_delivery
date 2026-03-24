import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/trip_assigned_model.dart';
import '../../data/models/trip_route_updated_model.dart';
import '../../data/models/trip_model.dart';
import '../../../../core/helpers/hive_helper.dart';

/// Enum for trip sheet states
enum TripSheetState {
  none,
  pendingRequest, // New: when there's a pending trip request
  arrivedAtPickup,
  readyToStart,
  tripInProgress,
  atDestination,
}

/// State class for current trip
class CurrentTripState {
  final TripAssignedModel? currentTrip;
  final TripSheetState tripSheetState;
  final bool hasArrivedAtPickup;
  final int
      currentStopIndex; // -1 means going to destination, >= 0 means going to stop at that index
  final bool isWaitingAtStop; // true when waiting at a stop
  final StopReachedModel? stopReachedData; // Data received when stop is reached
  final TripRequest? pendingTripRequest; // New: pending trip request

  const CurrentTripState({
    this.currentTrip,
    this.tripSheetState = TripSheetState.none,
    this.hasArrivedAtPickup = false,
    this.currentStopIndex = -1,
    this.isWaitingAtStop = false,
    this.stopReachedData,
    this.pendingTripRequest,
  });

  CurrentTripState copyWith({
    TripAssignedModel? currentTrip,
    TripSheetState? tripSheetState,
    bool? hasArrivedAtPickup,
    int? currentStopIndex,
    bool? isWaitingAtStop,
    StopReachedModel? stopReachedData,
    TripRequest? pendingTripRequest,
    bool clearTrip = false,
    bool clearPendingRequest = false,
  }) {
    return CurrentTripState(
      currentTrip: clearTrip ? null : currentTrip ?? this.currentTrip,
      tripSheetState: tripSheetState ?? this.tripSheetState,
      hasArrivedAtPickup: hasArrivedAtPickup ?? this.hasArrivedAtPickup,
      currentStopIndex: currentStopIndex ?? this.currentStopIndex,
      isWaitingAtStop: isWaitingAtStop ?? this.isWaitingAtStop,
      stopReachedData: stopReachedData ?? this.stopReachedData,
      pendingTripRequest: clearPendingRequest ? null : pendingTripRequest ?? this.pendingTripRequest,
    );
  }

  bool get hasActiveTrip => currentTrip != null;

  bool get hasPendingRequest => pendingTripRequest != null;

  /// Get current destination (stop or final destination)
  LocationModel? get currentDestination {
    if (currentTrip == null) return null;
    if (currentStopIndex >= 0 && currentStopIndex < currentTrip!.stops.length) {
      return currentTrip!.stops[currentStopIndex];
    }
    return currentTrip!.destination;
  }

  /// Check if currently going to a stop
  bool get isGoingToStop => currentStopIndex >= 0;

  /// Check if currently going to final destination
  bool get isGoingToFinalDestination => currentStopIndex < 0;
}

class TripStateCubit extends Cubit<CurrentTripState> {
  TripStateCubit() : super(const CurrentTripState()) {
    _loadSavedTrip();
  }

  /// Load saved trip from cache on initialization
  Future<void> _loadSavedTrip() async {
    final tripData = HiveHelper.getCurrentTrip();
    final tripStateString = HiveHelper.getTripState();
    final hasArrived = HiveHelper.getHasArrivedAtPickup();

    if (tripData != null && tripStateString != null) {
      final trip = TripAssignedModel.fromJson(tripData);
      final tripState = _stringToTripState(tripStateString);

      emit(CurrentTripState(
        currentTrip: trip,
        tripSheetState: tripState,
        hasArrivedAtPickup: hasArrived,
        currentStopIndex: -1,
        isWaitingAtStop: false,
        stopReachedData: null,
      ));
    }
  }

  /// Convert string to TripSheetState enum
  TripSheetState _stringToTripState(String stateString) {
    switch (stateString) {
      case 'arrivedAtPickup':
        return TripSheetState.arrivedAtPickup;
      case 'readyToStart':
        return TripSheetState.readyToStart;
      case 'tripInProgress':
        return TripSheetState.tripInProgress;
      case 'atDestination':
        return TripSheetState.atDestination;
      default:
        return TripSheetState.none;
    }
  }

  /// Convert TripSheetState enum to string
  String _tripStateToString(TripSheetState state) {
    return state.name;
  }

  /// Save current state to cache
  Future<void> _saveToCache() async {
    if (state.currentTrip != null) {
      await HiveHelper.saveCurrentTrip(state.currentTrip!.toJson());
      await HiveHelper.saveTripState(_tripStateToString(state.tripSheetState));
      await HiveHelper.saveHasArrivedAtPickup(state.hasArrivedAtPickup);
    }
  }

  /// Set a new trip when assigned
  void setTrip(TripAssignedModel trip) async {
    emit(state.copyWith(
      currentTrip: trip,
      tripSheetState: TripSheetState.arrivedAtPickup,
      hasArrivedAtPickup: false,
      currentStopIndex: -1,
      isWaitingAtStop: false,
      stopReachedData: null,
    ));
    await _saveToCache();
  }

  /// Mark that delivery has arrived at pickup
  void markArrivedAtPickup() async {
    emit(state.copyWith(
      tripSheetState: TripSheetState.readyToStart,
      hasArrivedAtPickup: true,
    ));
    await _saveToCache();
  }

  /// Start the trip - move to first stop if exists, otherwise to destination
  void startTrip() async {
    final trip = state.currentTrip;
    if (trip == null) return;

    // If trip has stops, start going to first stop (index 0)
    // Otherwise, go directly to destination (index -1)
    final stopIndex = trip.hasStops ? 0 : -1;

    emit(state.copyWith(
      tripSheetState: TripSheetState.tripInProgress,
      currentStopIndex: stopIndex,
      isWaitingAtStop: false,
    ));
    await _saveToCache();
  }

  /// Mark that we've reached a stop and are now waiting
  void markStopReached({StopReachedModel? stopReachedData}) async {
    emit(state.copyWith(
      isWaitingAtStop: true,
      stopReachedData: stopReachedData,
    ));
    await _saveToCache();
  }

  /// Continue trip after waiting at stop - move to next stop or destination
  void continueFromStop() async {
    final trip = state.currentTrip;
    if (trip == null) return;

    final currentIndex = state.currentStopIndex;

    // If we were at a stop, move to next stop or destination
    if (currentIndex >= 0) {
      final nextIndex = currentIndex + 1;
      // If there's a next stop, go to it, otherwise go to destination
      final newStopIndex = nextIndex < trip.stops.length ? nextIndex : -1;

      emit(state.copyWith(
        currentStopIndex: newStopIndex,
        isWaitingAtStop: false,
      ));
    }
    await _saveToCache();
  }

  /// Mark destination reached
  void reachDestination() async {
    emit(state.copyWith(
      tripSheetState: TripSheetState.atDestination,
    ));
    await _saveToCache();
  }

  /// End/Complete the trip
  void endTrip() async {
    emit(const CurrentTripState(
      currentTrip: null,
      tripSheetState: TripSheetState.none,
      hasArrivedAtPickup: false,
      currentStopIndex: -1,
      isWaitingAtStop: false,
      stopReachedData: null,
    ));
    await HiveHelper.clearCurrentTrip();
  }

  /// Cancel the trip
  void cancelTrip() async {
    emit(const CurrentTripState(
      currentTrip: null,
      tripSheetState: TripSheetState.none,
      hasArrivedAtPickup: false,
      currentStopIndex: -1,
      isWaitingAtStop: false,
      stopReachedData: null,
    ));
    await HiveHelper.clearCurrentTrip();
  }

  /// Clear trip state
  void clearTrip() async {
    emit(const CurrentTripState());
    await HiveHelper.clearCurrentTrip();
  }

  /// Set pending trip request
  void setPendingTripRequest(TripRequest request) {
    emit(state.copyWith(
      pendingTripRequest: request,
      tripSheetState: TripSheetState.pendingRequest,
    ));
  }

  /// Clear pending trip request (accepted or rejected)
  void clearPendingTripRequest() {
    emit(state.copyWith(
      clearPendingRequest: true,
      tripSheetState: TripSheetState.none,
    ));
  }

  /// Handle trip route update (destination change or stop added)
  /// Returns the new navigation target location and whether we should navigate to it immediately
  ({LocationModel? newTarget, bool shouldNavigate}) updateTripRoute(
      TripRouteUpdatedModel routeUpdate) {
    final trip = state.currentTrip;
    if (trip == null) return (newTarget: null, shouldNavigate: false);

    // Verify tripId matches
    if (routeUpdate.tripId != trip.tripId) {
      return (newTarget: null, shouldNavigate: false);
    }

    if (routeUpdate.isAddStop) {
      // Add stop: Add the new stop to the stops list
      final newStops = [...trip.stops, routeUpdate.location];
      final updatedTrip = TripAssignedModel(
        tripId: trip.tripId,
        passengerId: trip.passengerId,
        pickupLocation: trip.pickupLocation,
        stops: newStops,
        destination: trip.destination,
        avatar: trip.avatar,
        name: trip.name,
        phone: trip.phone,
        averageRating: trip.averageRating,
        estimatedArrivalTime: trip.estimatedArrivalTime,
      );

      // If currently going to destination, redirect to the new stop
      if (state.isGoingToFinalDestination) {
        // Set current stop index to the newly added stop (last in list)
        emit(state.copyWith(
          currentTrip: updatedTrip,
          currentStopIndex: newStops.length - 1,
        ));
        _saveToCache();
        return (newTarget: routeUpdate.location, shouldNavigate: true);
      } else {
        // Currently going to a stop, just update the trip data
        emit(state.copyWith(currentTrip: updatedTrip));
        _saveToCache();
        return (newTarget: null, shouldNavigate: false);
      }
    } else {
      // Change destination: Update the destination
      final updatedTrip = TripAssignedModel(
        tripId: trip.tripId,
        passengerId: trip.passengerId,
        pickupLocation: trip.pickupLocation,
        stops: trip.stops,
        destination: routeUpdate.location,
        avatar: trip.avatar,
        name: trip.name,
        phone: trip.phone,
        averageRating: trip.averageRating,
        estimatedArrivalTime: trip.estimatedArrivalTime,
      );

      emit(state.copyWith(currentTrip: updatedTrip));
      _saveToCache();

      // If currently going to destination (not stop), navigate to new destination
      if (state.isGoingToFinalDestination) {
        return (newTarget: routeUpdate.location, shouldNavigate: true);
      } else {
        // Currently going to a stop, destination will be used after all stops
        return (newTarget: null, shouldNavigate: false);
      }
    }
  }
}
