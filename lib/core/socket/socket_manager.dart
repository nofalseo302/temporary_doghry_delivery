import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;
import 'socket_config.dart';
import 'package:delivery/core/helpers/hive_helper.dart';
import 'package:delivery/core/helpers/debugging_helper.dart';

/// Global Socket Manager - Singleton
///
/// Manages socket connection for the entire app lifecycle
/// Ensures socket stays connected throughout navigation
class SocketManager {
  static final SocketManager _instance = SocketManager._internal();
  factory SocketManager() => _instance;
  SocketManager._internal();

  io.Socket? _socket;
  String? _token;
  bool _isInitialized = false;
  final Set<String> _joinedRooms = <String>{};

  // Stream controllers for events
  final _connectionStatusController =
      StreamController<SocketStatus>.broadcast();
  final _tripAssignedController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _tripRejectedController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _tripCancelledController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _tripRequestController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _tripAlreadyAssignedController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _tripStartedController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _tripEndedController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _tripContinuedController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _driverArrivedController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _destinationReachedController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _reachedDestinationController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _newMessageController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _authenticatedController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _messageController = StreamController<String>.broadcast();
  final _driverProgressDataController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _driverAvailabilityController = StreamController<bool>.broadcast();
  final _failEventController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _locationUpdateController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _almostReachedPickupLocationController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _reachedPickupLocationController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _almostReachedStopLocationController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _stopReachedController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _roomJoinedController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _tripRouteUpdatedController =
      StreamController<Map<String, dynamic>>.broadcast();

  // Getters for streams
  Stream<SocketStatus> get connectionStatus =>
      _connectionStatusController.stream;
  Stream<Map<String, dynamic>> get onTripAssigned =>
      _tripAssignedController.stream;
  Stream<Map<String, dynamic>> get onTripRejected =>
      _tripRejectedController.stream;
  Stream<Map<String, dynamic>> get onTripCancelled =>
      _tripCancelledController.stream;
  Stream<Map<String, dynamic>> get onTripRequest =>
      _tripRequestController.stream;
  Stream<Map<String, dynamic>> get onTripAlreadyAssigned =>
      _tripAlreadyAssignedController.stream;
  Stream<Map<String, dynamic>> get onTripStarted =>
      _tripStartedController.stream;
  Stream<Map<String, dynamic>> get onTripEnded => _tripEndedController.stream;
  Stream<Map<String, dynamic>> get onTripContinued =>
      _tripContinuedController.stream;
  Stream<Map<String, dynamic>> get onDriverArrived =>
      _driverArrivedController.stream;
  Stream<Map<String, dynamic>> get onDestinationReached =>
      _destinationReachedController.stream;
  Stream<Map<String, dynamic>> get onReachedDestination =>
      _reachedDestinationController.stream;
  Stream<Map<String, dynamic>> get onNewMessage => _newMessageController.stream;
  Stream<Map<String, dynamic>> get onAuthenticated =>
      _authenticatedController.stream;
  Stream<String> get onMessage => _messageController.stream;
  Stream<Map<String, dynamic>> get onDriverProgressData =>
      _driverProgressDataController.stream;
  Stream<bool> get onDriverAvailabilityUpdated =>
      _driverAvailabilityController.stream;
  Stream<Map<String, dynamic>> get onFailEvent => _failEventController.stream;
  Stream<Map<String, dynamic>> get onLocationUpdate =>
      _locationUpdateController.stream;
  Stream<Map<String, dynamic>> get onAlmostReachedPickupLocation =>
      _almostReachedPickupLocationController.stream;
  Stream<Map<String, dynamic>> get onReachedPickupLocation =>
      _reachedPickupLocationController.stream;
  Stream<Map<String, dynamic>> get onAlmostReachedStopLocation =>
      _almostReachedStopLocationController.stream;
  Stream<Map<String, dynamic>> get onStopReached =>
      _stopReachedController.stream;
  Stream<Map<String, dynamic>> get onRoomJoined => _roomJoinedController.stream;
  Stream<Map<String, dynamic>> get onTripRouteUpdated =>
      _tripRouteUpdatedController.stream;

  // Connection status
  bool get isConnected => _socket?.connected ?? false;
  io.Socket? get socket => _socket;

  /// Initialize socket with token
  void initialize(String token) {
    if (_isInitialized && _token == token && _socket != null) {
      return;
    }

    _token = token;
    _isInitialized = true;
    _connect();
  }

  /// Connect to socket server
  void _connect() {
    if (_token == null || _token!.isEmpty) {
      _connectionStatusController.add(SocketStatus.error);
      return;
    }

    // Clean up existing socket
    if (_socket != null) {
      _socket!.clearListeners();
      _socket!.disconnect();
      _socket!.dispose();
      _socket = null;
    }

    _connectionStatusController.add(SocketStatus.connecting);

    try {
      // Create socket with options (same as SocketService)
      final optionBuilder = io.OptionBuilder()
          .setTransports(['websocket', 'polling'])
          .enableAutoConnect()
          .enableReconnection()
          .setReconnectionAttempts(SocketConfig.reconnectionAttempts)
          .setReconnectionDelay(SocketConfig.reconnectionDelay)
          .setReconnectionDelayMax(SocketConfig.reconnectionDelayMax)
          .setTimeout(SocketConfig.connectionTimeout)
          .enableForceNew();

      final socketUrl = '${SocketConfig.serverUrl}?token=$_token';

      DebugHelper.logSocketConnection(
        'Connecting',
        details: 'URL: $socketUrl, Token in query parameter',
      );

      // Connect with token in query parameter (as server expects)
      _socket = io.io(socketUrl, optionBuilder.build());
      _setupListeners();

      DebugHelper.logInfo('Socket instance created, waiting for connection...');
    } catch (e, stackTrace) {
      DebugHelper.logError('Socket connection failed',
          error: e, stackTrace: stackTrace);
      _connectionStatusController.add(SocketStatus.error);
      _messageController.add('Connection error: $e');
    }
  }

  /// Setup all socket event listeners
  void _setupListeners() {
    if (_socket == null) return;

    // ========== Connection Events ==========
    _socket!.onConnect((_) {
      DebugHelper.logSocketConnection('Connected');
      DebugHelper.logSuccess(
          'Socket connected successfully to ${SocketConfig.serverUrl}');
      _connectionStatusController.add(SocketStatus.connected);
      _messageController.add('Connected to server');
    });

    _socket!.onConnectError((error) {
      DebugHelper.logSocketConnection('Connect Error',
          details: error.toString());
      DebugHelper.logError('Socket connection error', error: error);
      _connectionStatusController.add(SocketStatus.error);
      _messageController.add('Connection error: $error');
    });

    _socket!.onError((error) {
      DebugHelper.logError('Socket Error', error: error);
      _connectionStatusController.add(SocketStatus.error);
      _messageController.add('Error: $error');
    });

    _socket!.onDisconnect((reason) {
      DebugHelper.logSocketConnection('Disconnected', details: reason);
      _connectionStatusController.add(SocketStatus.disconnected);
      _messageController.add('Disconnected: $reason');

      // Auto-reconnect if disconnected by server
      if (reason == 'io server disconnect' || reason == 'transport close') {
        Future.delayed(const Duration(seconds: 2), () {
          if (_token != null && _token!.isNotEmpty) {
            _connect();
          }
        });
      }
    });

    _socket!.onReconnect((attempt) {
      DebugHelper.logSocketConnection('Reconnected',
          details: 'Attempt: $attempt');
      _connectionStatusController.add(SocketStatus.connected);
      _messageController.add('Reconnected successfully');
    });

    _socket!.onReconnectAttempt((attempt) {
      DebugHelper.logSocketConnection('Reconnecting',
          details: 'Attempt: $attempt');
      _connectionStatusController.add(SocketStatus.reconnecting);
    });

    // ========== Authentication Events ==========
    _socket!.on(SocketConfig.onAuthenticated, (data) {
      DebugHelper.logSocketReceive(SocketConfig.onAuthenticated, data: data);
      if (data != null && data is Map<String, dynamic>) {
        _authenticatedController.add(data);
      }
    });

    // ========== Trip Events ==========
    _socket!.on(SocketConfig.onTripRequest, (data) {
      DebugHelper.logSocketReceive(SocketConfig.onTripRequest, data: data);
      if (data != null && data is Map<String, dynamic>) {
        _tripRequestController.add(data);
      }
    });

    _socket!.on(SocketConfig.onTripAlreadyAssigned, (data) {
      DebugHelper.logSocketReceive(SocketConfig.onTripAlreadyAssigned,
          data: data);
      if (data != null && data is Map<String, dynamic>) {
        _tripAlreadyAssignedController.add(data);
      }
    });

    _socket!.on(SocketConfig.onTripAssigned, (data) {
      DebugHelper.logSocketReceive(SocketConfig.onTripAssigned, data: data);
      if (data != null && data is Map<String, dynamic>) {
        _tripAssignedController.add(data);
      }
    });
    _socket!.on(SocketConfig.onTripRejected, (data) {
      DebugHelper.logSocketReceive(SocketConfig.onTripRejected, data: data);
      if (data != null && data is Map<String, dynamic>) {
        _tripRejectedController.add(data);
      }
    });

    _socket!.on(SocketConfig.onTripCancelled, (data) {
      DebugHelper.logSocketReceive(SocketConfig.onTripCancelled, data: data);
      if (data != null && data is Map<String, dynamic>) {
        _tripCancelledController.add(data);
      }
    });

    _socket!.on(SocketConfig.onTripContinued, (data) {
      DebugHelper.logSocketReceive(SocketConfig.onTripContinued, data: data);
      if (data != null && data is Map<String, dynamic>) {
        _tripContinuedController.add(data);
      }
    });

    _socket!.on(SocketConfig.onDriverArrived, (data) {
      DebugHelper.logSocketReceive(SocketConfig.onDriverArrived, data: data);
      if (data != null && data is Map<String, dynamic>) {
        _driverArrivedController.add(data);
      }
    });

    _socket!.on(SocketConfig.onTripStarted, (data) {
      DebugHelper.logSocketReceive(SocketConfig.onTripStarted, data: data);
      if (data != null && data is Map<String, dynamic>) {
        _tripStartedController.add(data);
      }
    });

    _socket!.on(SocketConfig.onDestinationReached, (data) {
      DebugHelper.logSocketReceive(SocketConfig.onDestinationReached,
          data: data);
      if (data != null && data is Map<String, dynamic>) {
        _destinationReachedController.add(data);
      }
    });

    _socket!.on(SocketConfig.onReachedDestination, (data) {
      DebugHelper.logSocketReceive(SocketConfig.onReachedDestination,
          data: data);
      if (data != null && data is Map<String, dynamic>) {
        _reachedDestinationController.add(data);
      }
    });

    _socket!.on(SocketConfig.onTripEnded, (data) {
      DebugHelper.logSocketReceive(SocketConfig.onTripEnded, data: data);
      if (data != null && data is Map<String, dynamic>) {
        _tripEndedController.add(data);
      }
    });

    // ========== Messaging Events ==========
    _socket!.on(SocketConfig.onNewMessage, (data) {
      DebugHelper.logSocketReceive(SocketConfig.onNewMessage, data: data);
      if (data != null && data is Map<String, dynamic>) {
        _newMessageController.add(data);
      }
    });

    // ========== Location Events ==========
    _socket!.on(SocketConfig.onLocationUpdate, (data) {
      DebugHelper.logSocketReceive(SocketConfig.onLocationUpdate, data: data);
      if (data != null && data is Map<String, dynamic>) {
        _locationUpdateController.add(data);
      }
    });

    _socket!.on(SocketConfig.onAlmostReachedPickupLocation, (data) {
      DebugHelper.logSocketReceive(SocketConfig.onAlmostReachedPickupLocation,
          data: data);
      if (data != null && data is Map<String, dynamic>) {
        _almostReachedPickupLocationController.add(data);
      }
    });

    _socket!.on(SocketConfig.onReachedPickupLocation, (data) {
      DebugHelper.logSocketReceive(SocketConfig.onReachedPickupLocation,
          data: data);
      if (data != null && data is Map<String, dynamic>) {
        _reachedPickupLocationController.add(data);
      }
    });

    _socket!.on(SocketConfig.onAlmostReachedStopLocation, (data) {
      DebugHelper.logSocketReceive(SocketConfig.onAlmostReachedStopLocation,
          data: data);
      if (data != null && data is Map<String, dynamic>) {
        _almostReachedStopLocationController.add(data);
      }
    });

    _socket!.on(SocketConfig.onStopReached, (data) {
      DebugHelper.logSocketReceive(SocketConfig.onStopReached, data: data);
      if (data != null && data is Map<String, dynamic>) {
        _stopReachedController.add(data);
      }
    });

    _socket!.on(SocketConfig.onTripRouteUpdated, (data) {
      DebugHelper.logSocketReceive(SocketConfig.onTripRouteUpdated, data: data);
      if (data != null && data is Map<String, dynamic>) {
        _tripRouteUpdatedController.add(data);
      }
    });

    // ========== Other Events ==========
    _socket!.on(SocketConfig.onForceDisconnect, (data) {
      DebugHelper.logSocketReceive(SocketConfig.onForceDisconnect, data: data);
      _messageController.add('Force disconnected by server');
      if (data != null && data is Map<String, dynamic>) {
        _connectionStatusController.add(SocketStatus.disconnected);
      }
    });

    _socket!.on(SocketConfig.onFail, (data) {
      DebugHelper.logSocketReceive(SocketConfig.onFail, data: data);
      _messageController.add('Server error occurred');
      if (data != null && data is Map<String, dynamic>) {
        _failEventController.add(data);
      }
    });

    // Availability updated event
    _socket!.on(SocketConfig.onDriverAvailabilityUpdated, (data) async {
      if (data is Map<String, dynamic>) {
        final isAvailable = data['isAvailable'] == true;

        // Save to Hive first
        await HiveHelper.setDriverAvailability(isAvailable);

        // Add to stream for UI updates
        _driverAvailabilityController.add(isAvailable);
      } else if (data is bool) {
        // Handle case where server sends boolean directly
        await HiveHelper.setDriverAvailability(data);
        _driverAvailabilityController.add(data);
      }
    });

    _socket!.on(SocketConfig.onRoomJoined, (data) {
      DebugHelper.logSocketReceive(SocketConfig.onRoomJoined, data: data);
      if (data != null && data is Map<String, dynamic>) {
        _roomJoinedController.add(data);
      }
    });

    _socket!.on(SocketConfig.onDriverLocationUpdated, (data) {
      if (data != null && data is Map<String, dynamic>) {
        final lat = data['lat'];
        final lng = data['lng'];
        DebugHelper.logSocketReceive(
          SocketConfig.onDriverLocationUpdated,
          data: 'lat: $lat, lng: $lng',
        );
        // This event is already handled, but we log it for debugging
      } else {
        DebugHelper.logSocketReceive(
          SocketConfig.onDriverLocationUpdated,
          data: data,
        );
      }
    });

    _socket!.on(SocketConfig.onDriverProgressData, (data) {
      DebugHelper.logSocketReceive(SocketConfig.onDriverProgressData,
          data: data);
      if (data != null && data is Map<String, dynamic>) {
        _driverProgressDataController.add(data);
      }
    });
  }

  /// Emit events to server
  void emit(String event, dynamic data) {
    if (_socket != null && _socket!.connected) {
      DebugHelper.logSocketEmit(event, payload: data);
      _socket!.emit(event, data);
    } else {
      DebugHelper.logWarning('Cannot emit $event: Socket not connected');
    }
  }

  /// Emit delivery location update
  /// Payload: {"location": {"lat": ..., "lng": ...}}
  void emitDriverLocation({
    required double latitude,
    required double longitude,
    required double bearing,
  }) {
    final payload = {
      'location': {
        'lat': latitude,
        'lng': longitude,
      },
    };

    DebugHelper.logSocketEmit(
      SocketConfig.emitDriverUpdateLocation,
      payload: 'lat: $latitude, lng: $longitude',
    );
    emit(SocketConfig.emitDriverUpdateLocation, payload);
  }

  /// Emit toggle delivery availability
  /// Payload: {} (empty object)
  void emitToggleDriverAvailability() {
    DebugHelper.logSocketEmit(SocketConfig.emitToggleDriverAvailability);
    emit(SocketConfig.emitToggleDriverAvailability, {});
  }

  /// Emit accept trip
  /// Payload: {"tripId": "..."}
  void emitAcceptTrip(String tripId) {
    DebugHelper.logSocketEmit(SocketConfig.emitAcceptTrip,
        payload: 'tripId: $tripId');
    emit(SocketConfig.emitAcceptTrip, {
      'tripId': tripId,
    });
  }

  /// Emit cancel trip
  /// Payload: {"tripId": "...", "reasonId": "..."}
  void emitCancelTrip(String tripId, String reasonId) {
    DebugHelper.logSocketEmit(
      SocketConfig.emitCancelTrip,
      payload: 'tripId: $tripId, reasonId: $reasonId',
    );
    emit(SocketConfig.emitCancelTrip, {
      'tripId': tripId,
      'reasonId': reasonId,
    });
  }

  /// emit reject trip
  void emitRejectTrip(String tripId) {
    DebugHelper.logSocketEmit(
      SocketConfig.emitRejectTrip,
      payload: 'tripId: $tripId',
    );
    emit(SocketConfig.emitRejectTrip, {
      'tripId': tripId,
    });
  }

  /// Emit arrival update location
  /// Payload: {"tripId": "...", "location": {"lat": ..., "lng": ...}}
  void emitArrivalUpdateLocation(
      String tripId, double latitude, double longitude, double bearing) {
    DebugHelper.logSocketEmit(
      SocketConfig.emitArrivalUpdateLocation,
      payload: 'tripId: $tripId, lat: $latitude, lng: $longitude',
    );
    emit(SocketConfig.emitArrivalUpdateLocation, {
      'tripId': tripId,
      'location': {
        'lat': latitude,
        'lng': longitude,
      },
    });
  }

  /// Emit pickup location reached
  /// Payload: {"tripId": "..."}
  void emitPickupLocationReached(String tripId) {
    DebugHelper.logSocketEmit(SocketConfig.emitPickupLocationReached,
        payload: 'tripId: $tripId');
    emit(SocketConfig.emitPickupLocationReached, {
      'tripId': tripId,
    });
  }

  /// Emit join room
  /// Payload: {"tripId": "..."}
  void emitJoinRoom(String tripId) {
    DebugHelper.logSocketEmit(SocketConfig.emitJoinRoom,
        payload: 'tripId: $tripId');
    emit(SocketConfig.emitJoinRoom, {
      'tripId': tripId,
    });
    _joinedRooms.add(tripId);
  }

  void ensureJoinedRoom(String tripId) {
    if (!_joinedRooms.contains(tripId)) {
      emitJoinRoom(tripId);
    }
  }

  /// Emit start trip
  /// Payload: {"tripId": "..."}
  void emitStartTrip(String tripId) {
    DebugHelper.logSocketEmit(SocketConfig.emitStartTrip,
        payload: 'tripId: $tripId');
    emit(SocketConfig.emitStartTrip, {
      'tripId': tripId,
    });
  }

  /// Emit trip location update (during trip)
  /// Payload: {"tripId": "...", "location": {"lat": ..., "lng": ...}}
  void emitTripUpdateLocation(
      String tripId, double latitude, double longitude, double bearing) {
    DebugHelper.logSocketEmit(
      SocketConfig.emitTripUpdateLocation,
      payload: 'tripId: $tripId, lat: $latitude, lng: $longitude',
    );
    emit(SocketConfig.emitTripUpdateLocation, {
      'tripId': tripId,
      'location': {
        'lat': latitude,
        'lng': longitude,
      },
    });
  }

  /// Emit trip stop reached
  /// Payload: {"tripId": "..."}
  void emitTripStopReached(String tripId) {
    DebugHelper.logSocketEmit(SocketConfig.emitTripStopReached,
        payload: 'tripId: $tripId');
    emit(SocketConfig.emitTripStopReached, {
      'tripId': tripId,
    });
  }

  /// Emit continue trip
  /// Payload: {"tripId": "..."}
  void emitContinueTrip(String tripId) {
    DebugHelper.logSocketEmit(SocketConfig.emitContinueTrip,
        payload: 'tripId: $tripId');
    emit(SocketConfig.emitContinueTrip, {
      'tripId': tripId,
    });
  }

  /// Emit trip destination reached
  /// Payload: {"tripId": "..."}
  void emitTripDestinationReached(String tripId) {
    DebugHelper.logSocketEmit(SocketConfig.emitTripDestinationReached,
        payload: 'tripId: $tripId');
    emit(SocketConfig.emitTripDestinationReached, {
      'tripId': tripId,
    });
  }

  /// Emit end trip
  /// Payload: {"tripId": "..."}
  void emitEndTrip(String tripId, {num? distanceInKm}) {
    final payload = <String, dynamic>{
      'tripId': tripId,
    };
    if (distanceInKm != null) {
      payload['distance'] = distanceInKm;
    }
    DebugHelper.logSocketEmit(
      SocketConfig.emitEndTrip,
      payload: distanceInKm != null
          ? 'tripId: $tripId, distance: $distanceInKm km'
          : 'tripId: $tripId',
    );
    emit(SocketConfig.emitEndTrip, payload);
  }

  /// Emit delivery progress
  /// Payload: {} (empty object)
  void emitDriverProgress() {
    DebugHelper.logSocketEmit(SocketConfig.emitDriverProgress);
    emit(SocketConfig.emitDriverProgress, {});
  }

  /// Reconnect socket (for manual retry)
  void reconnect() {
    if (_token != null && _token!.isNotEmpty) {
      _connect();
    }
  }

  /// Disconnect socket
  void disconnect() {
    if (_socket != null) {
      _socket!.disconnect();
    }
  }

  /// Dispose socket manager (call on app termination)
  void dispose() {
    _socket?.clearListeners();
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;

    _connectionStatusController.close();
    _tripAssignedController.close();
    _tripCancelledController.close();
    _tripRequestController.close();
    _tripAlreadyAssignedController.close();
    _tripStartedController.close();
    _tripEndedController.close();
    _tripContinuedController.close();
    _driverArrivedController.close();
    _destinationReachedController.close();
    _reachedDestinationController.close();
    _newMessageController.close();
    _authenticatedController.close();
    _messageController.close();
    _driverProgressDataController.close();
    _driverAvailabilityController.close();
    _failEventController.close();
    _locationUpdateController.close();
    _almostReachedPickupLocationController.close();
    _reachedPickupLocationController.close();
    _almostReachedStopLocationController.close();
    _stopReachedController.close();
    _roomJoinedController.close();
    _tripRouteUpdatedController.close();

    _isInitialized = false;
  }
}

/// Socket connection status
enum SocketStatus {
  connecting,
  connected,
  disconnected,
  error,
  reconnecting,
}
