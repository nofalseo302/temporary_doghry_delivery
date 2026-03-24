import 'package:socket_io_client/socket_io_client.dart' as io;
import 'models/socket_models.dart';
import 'socket_config.dart';
import 'package:delivery/core/helpers/debugging_helper.dart';

/// Socket connection status enum
enum SocketStatus {
  connecting,
  connected,
  disconnected,
  error,
  reconnecting,
}

/// Socket Service - Handles all Socket.IO operations for Seda Taxi
///
/// This service manages the WebSocket connection lifecycle and provides
/// type-safe methods for all ride-sharing events
class SocketService {
  final String serverUrl;
  final String? token;
  final Function(SocketStatus) onStatusChanged;
  final Function(String) onMessageReceived;
  final Function(int) onReconnectAttempt;

  io.Socket? _socket;
  bool _isDisposed = false;
  int _reconnectAttemptCount = 0;

  SocketService({
    required this.serverUrl,
    this.token,
    required this.onStatusChanged,
    required this.onMessageReceived,
    required this.onReconnectAttempt,
  });

  /// Check if socket is currently connected
  bool get isConnected => _socket?.connected ?? false;

  /// Get the socket instance (for advanced usage)
  io.Socket? get socket => _socket;

  /// Connect to the socket server
  void connect() {
    if (_isDisposed) {
      return;
    }

    if (_socket != null && _socket!.connected) {
      return;
    }

    // Clean up any existing socket before creating new one (fixes duplicate logs)
    if (_socket != null) {
      _socket!.clearListeners();
      _socket!.disconnect();
      _socket!.dispose();
      _socket = null;
    }

    onStatusChanged(SocketStatus.connecting);

    try {
      if (token == null || token!.isEmpty) {
        DebugHelper.logError('Cannot connect: Token is null or empty');
        onStatusChanged(SocketStatus.error);
        return;
      }

      // Build socket options
      final optionBuilder = io.OptionBuilder()
          .setTransports(['websocket', 'polling'])
          .enableAutoConnect()
          .enableReconnection()
          .setReconnectionAttempts(SocketConfig.reconnectionAttempts)
          .setReconnectionDelay(SocketConfig.reconnectionDelay)
          .setReconnectionDelayMax(SocketConfig.reconnectionDelayMax)
          .setTimeout(SocketConfig.connectionTimeout)
          .enableForceNew();

      final socketUrl = '$serverUrl?token=$token';
      
      DebugHelper.logSocketConnection(
        'Connecting',
        details: 'URL: $socketUrl, Token in query parameter',
      );

      // Connect with token in query parameter (as server expects)
      _socket = io.io(socketUrl, optionBuilder.build());
      _setupSocketListeners();

    } catch (e) {
      onStatusChanged(SocketStatus.error);
    }
  }

  /// Setup all socket event listeners
  void _setupSocketListeners() {
    if (_socket == null) return;

    // ========== Connection Events ==========

    _socket!.onConnect((_) {
      _reconnectAttemptCount = 0;
      DebugHelper.logSocketConnection('Connected');
      onStatusChanged(SocketStatus.connected);
      onMessageReceived('Connected to server');
    });

    _socket!.onConnectError((error) {
      DebugHelper.logSocketConnection('Connect Error', details: error.toString());
      onStatusChanged(SocketStatus.error);
      onMessageReceived('Connection error: ${error.toString()}');
    });

    _socket!.onError((error) {
      DebugHelper.logError('Socket Error', error: error);
      onStatusChanged(SocketStatus.error);
      onMessageReceived('Error: ${error.toString()}');
    });

    _socket!.onDisconnect((reason) {
      DebugHelper.logSocketConnection('Disconnected', details: reason);
      onStatusChanged(SocketStatus.disconnected);
      onMessageReceived('Disconnected: $reason');
    });

    // ========== Reconnection Events ==========

    _socket!.onReconnect((attempt) {
      DebugHelper.logSocketConnection('Reconnected', details: 'Attempt: $attempt');
      onStatusChanged(SocketStatus.connected);
      onMessageReceived('Reconnected successfully');
    });

    _socket!.onReconnectAttempt((attempt) {
      _reconnectAttemptCount = attempt as int;
      DebugHelper.logSocketConnection('Reconnecting', details: 'Attempt: $attempt');
      onStatusChanged(SocketStatus.reconnecting);
      onReconnectAttempt(_reconnectAttemptCount);
    });

    _socket!.onReconnectError((error) {
      DebugHelper.logError('Reconnection Error', error: error);
      onStatusChanged(SocketStatus.error);
    });

    _socket!.onReconnectFailed((_) {
      DebugHelper.logError('Reconnection Failed');
      onStatusChanged(SocketStatus.error);
      onMessageReceived('Reconnection failed');
    });

    // ========== Generic Events ==========

    _socket!.on(SocketConfig.eventMessage, (data) {
      onMessageReceived('Message: ${data.toString()}');
    });

    _socket!.on(SocketConfig.eventResponse, (data) {
      onMessageReceived('Response: ${data.toString()}');
    });
    
    _socket!.on(SocketConfig.onDriverLocationUpdate, (_) {
      DebugHelper.log('====== ===== ===== Server requested delivery location update');
      disconnect();
    });
  }
  // ========================================================================
  // EMIT METHODS - Send events to server
  // ========================================================================

  /// Update delivery's current location
  void emitDriverUpdateLocation(LocationData location) {
    DebugHelper.logSocketEmit(
      SocketConfig.emitDriverUpdateLocation,
      payload: 'lat: ${location.lat}, lng: ${location.lng}',
    );
    final payload = DriverLocationUpdate(location: location);
    emit(SocketConfig.emitDriverUpdateLocation, payload.toJson());
  }

  /// Accept a trip
  void emitAcceptTrip(String tripId, {Function(dynamic)? onAck}) {
    DebugHelper.logSocketEmit(SocketConfig.emitAcceptTrip, payload: 'tripId: $tripId');
    final payload = AcceptTripPayload(tripId: tripId);
    if (onAck != null) {
      emitWithAck(SocketConfig.emitAcceptTrip, payload.toJson(), onAck);
    } else {
      emit(SocketConfig.emitAcceptTrip, payload.toJson());
    }
  }

  /// Update delivery's arrival location
  void emitArrivalUpdateLocation(String tripId, LocationData location) {
    DebugHelper.logSocketEmit(
      SocketConfig.emitArrivalUpdateLocation,
      payload: 'tripId: $tripId, lat: ${location.lat}, lng: ${location.lng}',
    );
    final payload = ArrivalUpdatePayload(tripId: tripId, location: location);
    emit(SocketConfig.emitArrivalUpdateLocation, payload.toJson());
  }

  /// Emit pickup location reached
  /// Payload: {"tripId": "..."}
  void emitPickupLocationReached(String tripId, {Function(dynamic)? onAck}) {
    DebugHelper.logSocketEmit(SocketConfig.emitPickupLocationReached, payload: 'tripId: $tripId');
    final payload = {'tripId': tripId};
    if (onAck != null) {
      emitWithAck(SocketConfig.emitPickupLocationReached, payload, onAck);
    } else {
      emit(SocketConfig.emitPickupLocationReached, payload);
    }
  }

  /// Join a trip room
  void emitJoinRoom(String tripId, {Function(dynamic)? onAck}) {
    DebugHelper.logSocketEmit(SocketConfig.emitJoinRoom, payload: 'tripId: $tripId');
    final payload = JoinRoomPayload(tripId: tripId);
    if (onAck != null) {
      emitWithAck(SocketConfig.emitJoinRoom, payload.toJson(), onAck);
    } else {
      emit(SocketConfig.emitJoinRoom, payload.toJson());
    }
  }

  /// Start a trip
  void emitStartTrip(String tripId, {Function(dynamic)? onAck}) {
    DebugHelper.logSocketEmit(SocketConfig.emitStartTrip, payload: 'tripId: $tripId');
    final payload = StartTripPayload(tripId: tripId);
    if (onAck != null) {
      emitWithAck(SocketConfig.emitStartTrip, payload.toJson(), onAck);
    } else {
      emit(SocketConfig.emitStartTrip, payload.toJson());
    }
  }

  /// Update location during trip
  void emitTripUpdateLocation(String tripId, LocationData location) {
    DebugHelper.logSocketEmit(
      SocketConfig.emitTripUpdateLocation,
      payload: 'tripId: $tripId, lat: ${location.lat}, lng: ${location.lng}',
    );
    final payload = TripLocationUpdate(tripId: tripId, location: location);
    emit(SocketConfig.emitTripUpdateLocation, payload.toJson());
  }

  /// Emit trip stop reached
  /// Payload: {"tripId": "..."}
  void emitTripStopReached(String tripId, {Function(dynamic)? onAck}) {
    DebugHelper.logSocketEmit(SocketConfig.emitTripStopReached, payload: 'tripId: $tripId');
    final payload = {'tripId': tripId};
    if (onAck != null) {
      emitWithAck(SocketConfig.emitTripStopReached, payload, onAck);
    } else {
      emit(SocketConfig.emitTripStopReached, payload);
    }
  }

  /// Emit continue trip
  /// Payload: {"tripId": "..."}
  void emitContinueTrip(String tripId, {Function(dynamic)? onAck}) {
    DebugHelper.logSocketEmit(SocketConfig.emitContinueTrip, payload: 'tripId: $tripId');
    final payload = {'tripId': tripId};
    if (onAck != null) {
      emitWithAck(SocketConfig.emitContinueTrip, payload, onAck);
    } else {
      emit(SocketConfig.emitContinueTrip, payload);
    }
  }

  /// Emit trip destination reached
  /// Payload: {"tripId": "..."}
  void emitTripDestinationReached(String tripId, {Function(dynamic)? onAck}) {
    DebugHelper.logSocketEmit(SocketConfig.emitTripDestinationReached, payload: 'tripId: $tripId');
    final payload = {'tripId': tripId};
    if (onAck != null) {
      emitWithAck(SocketConfig.emitTripDestinationReached, payload, onAck);
    } else {
      emit(SocketConfig.emitTripDestinationReached, payload);
    }
  }

  /// End a trip
  /// Payload: {"tripId": "..."}
  void emitEndTrip(String tripId, {num? distanceInKm, Function(dynamic)? onAck}) {
    final payload = <String, dynamic>{'tripId': tripId};
    if (distanceInKm != null) {
      payload['distance'] = distanceInKm;
    }
    DebugHelper.logSocketEmit(
      SocketConfig.emitEndTrip,
      payload: distanceInKm != null
          ? 'tripId: $tripId, distance: $distanceInKm km'
          : 'tripId: $tripId',
    );
    if (onAck != null) {
      emitWithAck(SocketConfig.emitEndTrip, payload, onAck);
    } else {
      emit(SocketConfig.emitEndTrip, payload);
    }
  }

  /// Send delivery progress update
  /// Payload: {} (empty object)
  void emitDriverProgress({Function(dynamic)? onAck}) {
    DebugHelper.logSocketEmit(SocketConfig.emitDriverProgress);
    if (onAck != null) {
      emitWithAck(SocketConfig.emitDriverProgress, {}, onAck);
    } else {
      emit(SocketConfig.emitDriverProgress, {});
    }
  }

  /// Send a text message
  void emitSendTextMessage(String tripId, String message, {Function(dynamic)? onAck}) {
    final payload = SendMessagePayload(
      message: message,
      messageType: MessageType.text,
      tripId: tripId,
    );
    if (onAck != null) {
      emitWithAck(SocketConfig.emitSendMessage, payload.toJson(), onAck);
    } else {
      emit(SocketConfig.emitSendMessage, payload.toJson());
    }
  }

  /// Send a location message
  void emitSendLocationMessage(
      String tripId,
      LocationData location,
      String message, {
        Function(dynamic)? onAck,
      }) {
    final payload = SendMessagePayload(
      message: message,
      messageType: MessageType.location,
      tripId: tripId,
      location: location,
    );
    if (onAck != null) {
      emitWithAck(SocketConfig.emitSendMessage, payload.toJson(), onAck);
    } else {
      emit(SocketConfig.emitSendMessage, payload.toJson());
    }
  }

  // ========================================================================
  // LISTEN METHODS - Register callbacks for server events
  // ========================================================================

  /// Listen for trip assignments
  void onTripAssigned(Function(TripData) callback) {
    on(SocketConfig.onTripAssigned, (data) {
      DebugHelper.logSocketReceive(SocketConfig.onTripAssigned, data: data);
      final trip = TripData.fromJson(data as Map<String, dynamic>);
      callback(trip);
    });
  }

  /// Listen for trip accepted events
  void onTripAccepted(Function(TripData) callback) {
    on(SocketConfig.onTripAccepted, (data) {
      DebugHelper.logSocketReceive(SocketConfig.onTripAccepted, data: data);
      final trip = TripData.fromJson(data as Map<String, dynamic>);
      callback(trip);
    });
  }
 /// listen for delivery update location request from server
  void onDriverUpdateLocationRequest(Function() callback) {
    on(SocketConfig.onDriverLocationUpdate, (data) {
      DebugHelper.logSocketReceive(SocketConfig.onDriverLocationUpdate, data: data);
      callback();
    });
  }
  /// Listen for trip started events
  void onTripStarted(Function(TripData) callback) {
    on(SocketConfig.onTripStarted, (data) {
      DebugHelper.logSocketReceive(SocketConfig.onTripStarted, data: data);
      final trip = TripData.fromJson(data as Map<String, dynamic>);
      callback(trip);
    });
  }

  /// Listen for trip ended events
  void onTripEnded(Function(Map<String, dynamic>) callback) {
    on(SocketConfig.onTripEnded, (data) {
      DebugHelper.logSocketReceive(SocketConfig.onTripEnded, data: data);
      if (data != null && data is Map<String, dynamic>) {
        callback(data);
      }
    });
  }

  /// Listen for trip cancelled events
  void onTripCancelled(Function(TripData) callback) {
    on(SocketConfig.onTripCancelled, (data) {
      DebugHelper.logSocketReceive(SocketConfig.onTripCancelled, data: data);
      final trip = TripData.fromJson(data as Map<String, dynamic>);
      callback(trip);
    });
  }

  /// Listen for delivery location updates
  void onDriverLocationUpdate(Function(LocationData) callback) {
    on(SocketConfig.onDriverLocationUpdate, (data) {
      DebugHelper.logSocketReceive(SocketConfig.onDriverLocationUpdate, data: data);
      final location = LocationData.fromJson(data as Map<String, dynamic>);
      callback(location);
    });
  }

  /// Listen for passenger location updates
  void onPassengerLocationUpdate(Function(LocationData) callback) {
    on(SocketConfig.onPassengerLocationUpdate, (data) {
      DebugHelper.logSocketReceive(SocketConfig.onPassengerLocationUpdate, data: data);
      final location = LocationData.fromJson(data as Map<String, dynamic>);
      callback(location);
    });
  }

  /// Listen for delivery arrived events
  void onDriverArrived(Function(Map<String, dynamic>) callback) {
    on(SocketConfig.onDriverArrived, (data) {
      DebugHelper.logSocketReceive(SocketConfig.onDriverArrived, data: data);
      callback(data as Map<String, dynamic>);
    });
  }

  /// Listen for new messages
  void onNewMessage(Function(ReceivedMessage) callback) {
    on(SocketConfig.onNewMessage, (data) {
      DebugHelper.logSocketReceive(SocketConfig.onNewMessage, data: data);
      final message = ReceivedMessage.fromJson(data as Map<String, dynamic>);
      callback(message);
    });
  }

  // ========================================================================
  // GENERIC SOCKET METHODS
  // ========================================================================

  /// Emit a generic event to the server
  void emit(String event, dynamic data) {
    if (_socket != null && _socket!.connected) {
      DebugHelper.logSocketEmit(event, payload: data);
      _socket!.emit(event, data);
    } else {
      DebugHelper.logWarning('Cannot emit $event: Socket not connected');
    }
  }

  /// Emit an event with acknowledgment callback
  void emitWithAck(String event, dynamic data, Function(dynamic) callback) {
    if (_socket != null && _socket!.connected) {
      _socket!.emitWithAck(event, data, ack: callback);
    } else {
      callback({'error': 'Not connected'});
    }
  }

  /// Listen to a specific event
  void on(String event, Function(dynamic) callback) {
    if (_socket != null) {
      _socket!.on(event, callback);
    }
  }

  /// Stop listening to a specific event
  void off(String event) {
    if (_socket != null) {
      _socket!.off(event);
    }
  }

  /// Disconnect from the server
  void disconnect() {
    if (_socket != null) {
      _socket!.disconnect();
      onStatusChanged(SocketStatus.disconnected);
    }
  }

  /// Dispose the service and clean up resources
  void dispose() {
    _isDisposed = true;
    if (_socket != null) {
      _socket!.clearListeners();
      _socket!.disconnect();
      _socket!.dispose();
      _socket = null;
    }
  }
}