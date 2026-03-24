/// Socket.IO Configuration
///
/// Centralized configuration for Socket.IO connections
/// Specifically configured for Seda Taxi ride-sharing application
class SocketConfig {
  // Server Configuration
  static const String serverUrl = 'https://doghri.sedataxi.com';

  // Connection Settings
  static const int connectionTimeout = 20000; // 20 seconds
  static const int reconnectionAttempts = 10;
  static const int reconnectionDelay = 1000; // 1 second
  static const int reconnectionDelayMax = 5000; // 5 seconds

  // Transport Settings
  static const List<String> transports = ['websocket', 'polling'];

  // ========== EMIT EVENTS (Client → Server) ==========

  // Driver Location & Trip Events
  static const String emitDriverUpdateLocation = 'driverUpdateLocation';
  static const String emitAcceptTrip = 'acceptTrip';
  static const String emitRejectTrip = 'rejectTrip';
  static const String emitCancelTrip = 'cancelTrip';
  static const String emitToggleDriverAvailability = 'toggleDriverAvailability';
  static const String emitArrivalUpdateLocation = 'arrivalUpdateLocation';
  static const String emitPickupLocationReached = 'pickupLocationReached';
  static const String emitJoinRoom = 'joinRoom';
  static const String emitStartTrip = 'startTrip';
  static const String emitTripUpdateLocation = 'tripUpdateLocation';
  static const String emitTripStopReached = 'tripStopReached';
  static const String emitContinueTrip = 'continueTrip';
  static const String emitTripDestinationReached = 'tripDestinationReached';
  static const String emitEndTrip = 'endTrip';
  static const String emitDriverProgress = 'driverProgress';

  // Messaging Events
  static const String emitSendMessage = 'sendMessage';

  // ========== LISTEN EVENTS (Server → Client) ==========

  // Trip Status Events
  static const String onTripRequest = 'tripRequest';
  static const String onTripAlreadyAssigned = 'tripAlreadyAssigned';
  static const String onTripAssigned = 'tripAssigned';
  static const String onTripAccepted = 'tripAccepted';
  static const String onTripRejected = 'tripRejected';
  static const String onTripStarted = 'tripStarted';
  static const String onTripEnded = 'tripEnded';
  static const String onTripCancelled = 'tripCanceled';
  static const String onTripContinued = 'tripContinued';
  static const String onDriverAvailabilityUpdated = 'driverAvailabilityUpdated';

  // Location Events
  static const String onDriverLocationUpdate = 'driverLocationUpdate';
  static const String onDriverLocationUpdated = 'driverLocationUpdated';
  static const String onPassengerLocationUpdate = 'passengerLocationUpdate';
  static const String onLocationUpdate = 'locationUpdate';
  static const String onArrivalUpdate = 'arrivalUpdate';
  static const String onAlmostReachedPickupLocation = 'almostReachedPickupLocation';
  static const String onReachedPickupLocation = 'reachedPickupLocation';
  static const String onAlmostReachedStopLocation = 'almostReachedStopLocation';
  static const String onStopReached = 'stopReached';
  static const String onReachedDestination = 'reachedDestination';
  static const String onDestinationReached = 'destinationReached';
  static const String onTripRouteUpdated = 'tripRouteUpdated';

  // Driver Events
  static const String onDriverArrived = 'driverArrived';
  static const String onDriverProgressUpdate = 'driverProgressUpdate';
  static const String onDriverProgressData = 'driverProgressData';

  // Messaging Events
  static const String onNewMessage = 'newMessage';

  // Connection Events
  static const String onConnected = 'connected';
  static const String onDisconnected = 'disconnected';
  static const String onError = 'error';
  static const String onForceDisconnect = 'forceDisconnect';
  static const String onAuthenticated = 'authenticated';
  static const String onFail = 'fail';
  static const String onRoomJoined = 'roomJoined';

  // Generic Events
  static const String eventMessage = 'message';
  static const String eventResponse = 'response';

  // Message Types
  static const String messageTypeText = 'text';
  static const String messageTypeLocation = 'location';
}
