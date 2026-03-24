import 'dart:async';
import 'package:delivery/core/socket/socket_manager.dart';
import 'package:delivery/core/helpers/debugging_helper.dart';
import '../../data/models/trip_assigned_model.dart';

class SocketListenerService {
  final SocketManager socketManager;
  StreamSubscription? _connectionSub;
  StreamSubscription? _tripAssignedSub;
  StreamSubscription? _tripCancelledSub;
  StreamSubscription? _tripRejectedSub;
  StreamSubscription? _tripRequestSub;
  StreamSubscription? _tripAlreadyAssignedSub;
  StreamSubscription? _tripContinuedSub;
  StreamSubscription? _driverAvailabilitySub;
  StreamSubscription? _authenticatedSub;
  StreamSubscription? _newMessageSub;
  StreamSubscription? _driverArrivedSub;
  StreamSubscription? _tripStartedSub;
  StreamSubscription? _tripEndedSub;
  StreamSubscription? _destinationReachedSub;
  StreamSubscription? _reachedDestinationSub;
  StreamSubscription? _failEventSub;
  StreamSubscription? _locationUpdateSub;
  StreamSubscription? _almostReachedPickupLocationSub;
  StreamSubscription? _reachedPickupLocationSub;
  StreamSubscription? _almostReachedStopLocationSub;
  StreamSubscription? _stopReachedSub;
  StreamSubscription? _roomJoinedSub;
  StreamSubscription? _driverProgressDataSub;
  StreamSubscription? _tripRouteUpdatedSub;
  SocketListenerService({required this.socketManager}) {
    DebugHelper.logSocket('SocketListenerService created');
  }

  void setupListeners({
    required void Function(String status) onStatusChanged,
    required void Function(String status) onForceDisconnected,
    required void Function(TripAssignedModel tripAssigned) onTripAssigned,
    required void Function(dynamic data) onTripCancel,
    required void Function(dynamic data) onTripRejected,
    required void Function(dynamic data) onTripRequest,
    required void Function(bool available) onDriverAvailabilityUpdated,
    required void Function(dynamic data) onAuthenticated,
    required void Function(Map<String, dynamic> data) onNewMessage,
    required void Function(dynamic data) onTripStarted,
    required void Function(dynamic data) onTripEnded,
    required void Function(dynamic data) onDriverArrived,
    required void Function(dynamic data) onDestinationReached,
    required void Function(Map<String, dynamic> data) onFailEvent,
    // Optional new event handlers
    void Function(dynamic data)? onTripAlreadyAssigned,
    void Function(dynamic data)? onTripContinued,
    void Function(dynamic data)? onReachedDestination,
    void Function(Map<String, dynamic> data)? onLocationUpdate,
    void Function(Map<String, dynamic> data)? onAlmostReachedPickupLocation,
    void Function(Map<String, dynamic> data)? onReachedPickupLocation,
    void Function(Map<String, dynamic> data)? onAlmostReachedStopLocation,
    void Function(Map<String, dynamic> data)? onStopReached,
    void Function(Map<String, dynamic> data)? onRoomJoined,
    void Function(Map<String, dynamic> data)? onDriverProgressData,
    void Function(Map<String, dynamic> data)? onTripRouteUpdated,
  }) {
    DebugHelper.logSocket('Setting up socket listeners');

    _connectionSub = socketManager.connectionStatus.listen((status) {
      DebugHelper.logSocketConnection(status.toString());
      onStatusChanged(status.toString());
    }, onError: (e) {
      DebugHelper.logError('Socket connection error', error: e);
      // forward as status string with error
      onStatusChanged('error: $e');
    });

    _tripAssignedSub = socketManager.onTripAssigned.listen((data) {
      DebugHelper.logSocketReceive('tripAssigned', data: data);
      try {
        final trip = TripAssignedModel.fromJson(data);
        onTripAssigned(trip);
      } catch (e) {
        DebugHelper.logError('Error parsing tripAssigned', error: e);
      }
    });

    _tripCancelledSub = socketManager.onTripCancelled.listen((data) {
      DebugHelper.logSocketReceive('tripCancelled', data: data);
      onTripCancel(data);
    });

    _tripRequestSub = socketManager.onTripRequest.listen((data) {
      DebugHelper.logSocketReceive('tripRequest', data: data);
      onTripRequest(data);
    });

    if (onTripAlreadyAssigned != null) {
      _tripAlreadyAssignedSub =
          socketManager.onTripAlreadyAssigned.listen((data) {
        DebugHelper.logSocketReceive('tripAlreadyAssigned', data: data);
        onTripAlreadyAssigned(data);
      });
    }

    if (onTripContinued != null) {
      _tripContinuedSub = socketManager.onTripContinued.listen((data) {
        DebugHelper.logSocketReceive('tripContinued', data: data);
        onTripContinued(data);
      });
    }

    _driverAvailabilitySub =
        socketManager.onDriverAvailabilityUpdated.listen((available) {
      DebugHelper.logSocketReceive('driverAvailabilityUpdated',
          data: 'available: $available');
      onDriverAvailabilityUpdated(available);
    });

    _authenticatedSub = socketManager.onAuthenticated.listen((data) {
      DebugHelper.logSocketReceive('authenticated', data: data);
      onAuthenticated(data);
    });

    _newMessageSub = socketManager.onNewMessage.listen((d) {
      DebugHelper.logSocketReceive('newMessage', data: d);
      try {
        final map = Map<String, dynamic>.from(d);
        onNewMessage(map);
      } catch (e) {
        DebugHelper.logError('Error parsing newMessage', error: e);
      }
    });

    _driverArrivedSub = socketManager.onDriverArrived.listen((data) {
      DebugHelper.logSocketReceive('driverArrived', data: data);
      onDriverArrived(data);
    });
    _tripRejectedSub = socketManager.onTripRejected.listen((data) {
      DebugHelper.logSocketReceive('trip rejected', data: data);
      onTripRejected(data);
    });
    _tripStartedSub = socketManager.onTripStarted.listen((data) {
      DebugHelper.logSocketReceive('tripStarted', data: data);
      onTripStarted(data);
    });

    _tripEndedSub = socketManager.onTripEnded.listen((data) {
      DebugHelper.logSocketReceive('tripEnded', data: data);
      onTripEnded(data);
    });

    _destinationReachedSub = socketManager.onDestinationReached.listen((data) {
      DebugHelper.logSocketReceive('destinationReached', data: data);
      onDestinationReached(data);
    });

    if (onReachedDestination != null) {
      _reachedDestinationSub =
          socketManager.onReachedDestination.listen((data) {
        DebugHelper.logSocketReceive('reachedDestination', data: data);
        onReachedDestination(data);
      });
    }

    _failEventSub = socketManager.onFailEvent.listen((data) {
      DebugHelper.logSocketReceive('fail', data: data);
      onFailEvent(data);
    });

    if (onLocationUpdate != null) {
      _locationUpdateSub = socketManager.onLocationUpdate.listen((data) {
        DebugHelper.logSocketReceive('locationUpdate', data: data);
        onLocationUpdate(data);
      });
    }

    if (onAlmostReachedPickupLocation != null) {
      _almostReachedPickupLocationSub =
          socketManager.onAlmostReachedPickupLocation.listen((data) {
        DebugHelper.logSocketReceive('almostReachedPickupLocation', data: data);
        onAlmostReachedPickupLocation(data);
      });
    }

    if (onReachedPickupLocation != null) {
      _reachedPickupLocationSub =
          socketManager.onReachedPickupLocation.listen((data) {
        DebugHelper.logSocketReceive('reachedPickupLocation', data: data);
        onReachedPickupLocation(data);
      });
    }

    if (onAlmostReachedStopLocation != null) {
      _almostReachedStopLocationSub =
          socketManager.onAlmostReachedStopLocation.listen((data) {
        DebugHelper.logSocketReceive('almostReachedStopLocation', data: data);
        onAlmostReachedStopLocation(data);
      });
    }

    if (onStopReached != null) {
      _stopReachedSub = socketManager.onStopReached.listen((data) {
        DebugHelper.logSocketReceive('stopReached', data: data);
        onStopReached(data);
      });
    }

    if (onRoomJoined != null) {
      _roomJoinedSub = socketManager.onRoomJoined.listen((data) {
        DebugHelper.logSocketReceive('roomJoined', data: data);
        onRoomJoined(data);
      });
    }

    if (onDriverProgressData != null) {
      _driverProgressDataSub =
          socketManager.onDriverProgressData.listen((data) {
        DebugHelper.logSocketReceive('driverProgressData', data: data);
        onDriverProgressData(data);
      });
    }

    if (onTripRouteUpdated != null) {
      _tripRouteUpdatedSub = socketManager.onTripRouteUpdated.listen((data) {
        DebugHelper.logSocketReceive('tripRouteUpdated', data: data);
        onTripRouteUpdated(data);
      });
    }

    DebugHelper.logSuccess('All socket listeners setup completed');
  }

  Future<void> dispose() async {
    DebugHelper.logSocket('Disposing SocketListenerService');
    await _connectionSub?.cancel();
    await _tripAssignedSub?.cancel();
    await _tripCancelledSub?.cancel();
    await _tripRejectedSub?.cancel(); // Fixed: Added missing cancellation
    await _tripRequestSub?.cancel();
    await _tripAlreadyAssignedSub?.cancel();
    await _tripContinuedSub?.cancel();
    await _driverAvailabilitySub?.cancel();
    await _authenticatedSub?.cancel();
    await _newMessageSub?.cancel();
    await _driverArrivedSub?.cancel();
    await _tripStartedSub?.cancel();
    await _tripEndedSub?.cancel();
    await _destinationReachedSub?.cancel();
    await _reachedDestinationSub?.cancel();
    await _failEventSub?.cancel();
    await _locationUpdateSub?.cancel();
    await _almostReachedPickupLocationSub?.cancel();
    await _reachedPickupLocationSub?.cancel();
    await _almostReachedStopLocationSub?.cancel();
    await _stopReachedSub?.cancel();
    await _roomJoinedSub?.cancel();
    await _driverProgressDataSub?.cancel();
    await _tripRouteUpdatedSub?.cancel();
    DebugHelper.logInfo('All socket subscriptions cancelled');
  }
}
