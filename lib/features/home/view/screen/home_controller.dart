import 'dart:async';
import 'package:delivery/features/home/view/screen/socket_listener.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:delivery/core/helpers/audio_helper.dart';
import 'package:delivery/core/helpers/hive_helper.dart';
import 'package:delivery/core/helpers/vibration_helper.dart';
import 'package:delivery/core/helpers/debugging_helper.dart';
import 'package:delivery/core/socket/socket_manager.dart';
import 'package:delivery/routes/app_pages.dart';
import 'package:delivery/features/home/data/models/trip_assigned_model.dart';
import 'package:delivery/features/home/data/models/trip_model.dart';
import 'package:delivery/features/home/data/models/trip_ended_model.dart';
import 'package:delivery/features/home/data/models/trip_route_updated_model.dart';
import 'package:delivery/routes/app_routes.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/services/location_service.dart';
import '../../../../core/services/trip_location_tracking_service.dart';
import '../../data/repositories/directions_repo.dart';
import '../../cubit/map_cubit.dart';
import '../../cubit/map_state.dart' as map_state;
import '../../logic/cubit/trip_state_cubit.dart';
import '../../logic/cubit/driver_progress_cubit.dart';
import '../../logic/cubit/navigation_cubit.dart';
import '../widget/journeyBottomSheets/trip_assigned_sheet.dart';
import '../widget/journeyBottomSheets/trip_request_bottom_sheet.dart';
import '../widget/journeyBottomSheets/cancel_order_bottom_sheet.dart';
import '../widget/journeyBottomSheets/cancel_trip_reason_bottom_sheet.dart';
import '../widget/new_message_banner_widget.dart';
import 'package:delivery/core/MainWidgets/dialogs/toast_dialogs.dart';
import 'package:delivery/l10n/app_localizations.dart';
import 'package:delivery/core/battery/cubit/battery_cubit.dart';
import 'package:delivery/core/widgets/low_battery_dialog.dart';

class HomeController {
  final BuildContext context;
  final SocketManager socketManager;
  final AudioHelper audioHelper;
  final VibrationHelper vibrationHelper;
  final MapCubit mapCubit;
  final TripStateCubit tripStateCubit;
  final DriverProgressCubit driverProgressCubit;
  final NavigationCubit navigationCubit;
  final LocationService locationService;
  final DirectionsRepository directionsRepository;

  // For internal event wiring
  late final SocketListenerService _socketListenerService;

  // UI-state-like flags (kept in controller)
  bool _isDriverAvailable;

  bool get isDriverAvailable => _isDriverAvailable;

  // Callbacks for UI updates when availability changes
  final List<void Function()> _availabilityChangedListeners = [];

  /// Add a listener for availability changes
  void addAvailabilityListener(void Function() listener) {
    _availabilityChangedListeners.add(listener);
  }

  /// Remove a listener for availability changes
  void removeAvailabilityListener(void Function() listener) {
    _availabilityChangedListeners.remove(listener);
  }

  /// Notify all listeners about availability change
  void _notifyAvailabilityChanged() {
    for (final listener in _availabilityChangedListeners) {
      listener();
    }
  }

  bool isShowingBottomSheet = false;
  bool isChatOpen = false;
  bool hasNewChat = false;

  bool _initialized = false;
  String _lastSocketStatus = 'disconnected';

  HomeController({
    required this.context,
    required this.socketManager,
    required this.audioHelper,
    required this.vibrationHelper,
    required this.mapCubit,
    required this.tripStateCubit,
    required this.driverProgressCubit,
    required this.navigationCubit,
    required this.locationService,
    required this.directionsRepository,
  }) : _isDriverAvailable =
            HiveHelper.getDriverAvailability(defaultValue: false) {
    _socketListenerService =
        SocketListenerService(socketManager: socketManager);
  }

  bool get isConnected => socketManager.isConnected && _isDriverAvailable;

  /// True when the socket is currently in a connection attempt state.
  /// We compute this from the last status string emitted by the socket connectionStatus stream.
  bool get isConnecting {
    final s = _lastSocketStatus.toLowerCase();
    return s.contains('connecting') || s.contains('reconnecting');
  }

  // Public getters for cubits (so widget can pass them to BlocProviders)
  MapCubit get mapCubitRef => mapCubit;

  TripStateCubit get tripStateCubitRef => tripStateCubit;

  DriverProgressCubit get driverProgressCubitRef => driverProgressCubit;

  NavigationCubit get navigationCubitRef => navigationCubit;

  void initialize() {
    if (_initialized) {
      DebugHelper.logInfo('HomeController already initialized');
      return;
    }
    _initialized = true;
    DebugHelper.logSocket('Initializing HomeController');

    // NOTE: Location listeners are set up in HomeScreen.initState()
    // This prevents duplicate listeners and ensures proper cleanup
    // V2 LocationService uses addListener() instead of onLocationUpdate callback

    // Initialize map first (this will get current location)
    mapCubit.initialize();
    DebugHelper.logInfo('MapCubit initialized');

    // Initialize delivery progress (periodic updates etc)
    driverProgressCubit.initialize();
    DebugHelper.logInfo('DriverProgressCubit initialized');

    // Initialize trip location tracking service
    TripLocationTrackingService().initialize(
      locationService: locationService,
      socketManager: socketManager,
      tripStateCubit: tripStateCubit,
    );
    DebugHelper.logInfo('TripLocationTrackingService initialized');

    // Setup socket listeners
    _socketListenerService.setupListeners(
      onStatusChanged: (status) {
        DebugHelper.logSocketConnection(status);
        _lastSocketStatus = status.toLowerCase();
        if (_lastSocketStatus == 'connected') {
          DebugHelper.logSuccess('Socket connected, sending initial location');
          Future.delayed(
              const Duration(seconds: 1), () => _sendCurrentLocationToServer());
        } else if (_lastSocketStatus == 'disconnected' && isDriverAvailable) {
          DebugHelper.logWarning(
              'Socket disconnected while delivery is available');
          audioHelper.playDriverOffline();
        }
      },
      onForceDisconnected: (data) async {
        DebugHelper.logSocketReceive('forceDisconnected', data: data);
        audioHelper.playDriverOffline();
        vibrationHelper.heavy();
        _isDriverAvailable = false;
        _notifyAvailabilityChanged();

        // Clear all data same as tokenExpired
        await _handleForceDisconnect();
      },
      onTripAssigned: (tripAssigned) {
        DebugHelper.logSocketReceive('tripAssigned',
            data: 'tripId: ${tripAssigned.tripId}');
        _handleTripAssigned(tripAssigned);
      },
      onTripRejected: (data) {
        DebugHelper.logSocketReceive('tripRejected', data: data);

        // Close bottom sheet if still showing
        if (isShowingBottomSheet && Navigator.of(context).mounted) {
          Navigator.of(context).maybePop();
          isShowingBottomSheet = false;
        }

        // Show success message
        Dialogs.showSuccessToast(
          message: 'Trip rejected successfully',
        );
      },
      onTripCancel: (data) {
        DebugHelper.logSocketReceive('tripCanceled', data: data);
        audioHelper.playRideCancel();
        vibrationHelper.heavy();
        if (isShowingBottomSheet) {
          Navigator.of(context).maybePop();
          isShowingBottomSheet = false;
        }
        tripStateCubit.cancelTrip();
        mapCubit.clearTrip(); // Clear routes from map when trip is canceled
        navigationCubit
            .stopNavigation(); // Stop navigation when trip is canceled
      },
      onTripRequest: (data) {
        DebugHelper.logSocketReceive('tripRequest', data: data);
        audioHelper.playTripRequest();
        vibrationHelper.tripEvent();
        if (!isShowingBottomSheet) {
          try {
            final tripRequest = TripRequest.fromJson(data);
            _showTripRequestSheet(tripRequest);
          } catch (e) {
            DebugHelper.logError('Error parsing tripRequest', error: e);
          }
        }
      },
      onDriverAvailabilityUpdated: (available) {
        DebugHelper.logSocketReceive(
          'driverAvailabilityUpdated',
          data: 'available: $available',
        );
        _isDriverAvailable = available;
        if (available) {
          DebugHelper.logSuccess('Driver availability: ONLINE');
          audioHelper.playDriverOnline();
          vibrationHelper.driverStatusChange();
          mapCubit.startLocationTracking();
          Future.delayed(
              const Duration(milliseconds: 500), _sendCurrentLocationToServer);
        } else {
          DebugHelper.logInfo('Driver availability: OFFLINE');
          audioHelper.playDriverOffline();
          vibrationHelper.driverStatusChange();
          mapCubit.stopLocationTracking();
        }
        // Notify UI about availability change
        _notifyAvailabilityChanged();
      },
      onAuthenticated: (data) {
        DebugHelper.logSocketReceive('authenticated', data: data);
        _sendCurrentLocationToServer();
      },
      onNewMessage: (map) {
        DebugHelper.logSocketReceive('newMessage', data: map);
        if (map['isMe'] == true) return;
        if (!isChatOpen) hasNewChat = true;
        audioHelper.playHorn();
        _showNewMessageNotification(map);
      },
      onTripStarted: (data) {
        DebugHelper.logSocketReceive('tripStarted', data: data);
        Dialogs.showSuccessToast(
            message: AppLocalizations.of(context).trip_Started);
        vibrationHelper.tripEvent();
      },
      onTripEnded: (data) {
        DebugHelper.logSocketReceive('tripEnded', data: data);
        Dialogs.showSuccessToast(
            message: AppLocalizations.of(context).tripEnded);
        vibrationHelper.notification();
        // navigate to success with data
        try {
          // Parse trip ended data to TripEndedModel
          final tripEndedModel = TripEndedModel.fromJson(data);
          context.push(Routes.successJourney, extra: tripEndedModel);
        } catch (e) {
          DebugHelper.logError('Error parsing or navigating to success journey',
              error: e);
        }
        tripStateCubit.endTrip();
        mapCubit.clearTrip(); // Clear routes from map when trip ends
        navigationCubit.stopNavigation(); // Stop navigation when trip ends
        isShowingBottomSheet = false;
      },
      onDriverArrived: (data) {
        DebugHelper.logSocketReceive('driverArrived', data: data);
        Dialogs.showSuccessToast(
            message: AppLocalizations.of(context).driverArrived);
        vibrationHelper.medium();
      },
      onDestinationReached: (data) {
        DebugHelper.logSocketReceive('destinationReached', data: data);
        Dialogs.showSuccessToast(
            message: AppLocalizations.of(context).destinationReached);
        vibrationHelper.medium();
        tripStateCubit.endTrip();
        socketManager.emitEndTrip(data['tripId'] as String);
      },
      onFailEvent: (data) {
        DebugHelper.logSocketReceive('fail', data: data);
        _handleFailEvent(data);
      },
      onStopReached: (data) {
        DebugHelper.logSocketReceive('stopReached', data: data);
        try {
          final stopReachedData = StopReachedModel.fromJson(data);
          _handleStopReached(stopReachedData);
        } catch (e) {
          DebugHelper.logError('Error parsing stopReached', error: e);
        }
      },
      onTripRouteUpdated: (data) {
        DebugHelper.logSocketReceive('tripRouteUpdated', data: data);
        try {
          final routeUpdate = TripRouteUpdatedModel.fromJson(data);
          _handleTripRouteUpdated(routeUpdate);
        } catch (e) {
          DebugHelper.logError('Error parsing tripRouteUpdated', error: e);
        }
      },
    );

    // Ensure socket connection
    _ensureSocketConnection();
  }

  void dispose() {
    DebugHelper.logSocket('Disposing HomeController');
    _socketListenerService.dispose();
    DebugHelper.logInfo('SocketListenerService disposed');
    mapCubit.close();
    tripStateCubit.close();
    driverProgressCubit.close();
    DebugHelper.logInfo('All cubits closed');
    // do not dispose global socketManager
  }

  Future<bool> toggleDriverAvailability() async {
    final currentState = _isDriverAvailable;
    DebugHelper.logSocket(
      'Toggling delivery availability',
      event: 'toggleDriverAvailability',
      data: 'Current state: $currentState',
    );

    // Check battery level before allowing delivery to go online
    if (!currentState) {
      // Driver is trying to go online, check battery level
      try {
        final batteryCubit = context.read<BatteryCubit>();
        final batteryState = batteryCubit.state;

        if (batteryState.isLow) {
          // Battery is low, show dialog and prevent going online
          DebugHelper.logWarning(
            'Cannot go online: Battery level too low (${batteryState.level}%)',
          );

          // Show low battery dialog
          if (context.mounted) {
            showDialog(
              context: context,
              barrierDismissible: true,
              builder: (ctx) => LowBatteryDialog(
                batteryLevel: batteryState.level,
              ),
            );
          }

          return _isDriverAvailable; // Return current state without changing
        }
      } catch (e) {
        DebugHelper.logError(
          'Error checking battery level',
          error: e,
        );
        // Continue with toggle if battery check fails
      }
    }

    if (!socketManager.isConnected) {
      DebugHelper.logWarning('Socket not connected, attempting reconnect');
      socketManager.reconnect();
      // Don't clear data - just reconnect. The token should remain intact.
      DebugHelper.logInfo('Reconnection initiated, token preserved');
      return _isDriverAvailable;
    }
    DebugHelper.logSocketEmit('toggleDriverAvailability');
    socketManager.emitToggleDriverAvailability();
    DebugHelper.logInfo(
        'Driver availability toggle emitted, waiting for server response');
    return _isDriverAvailable;
  }

  void _ensureSocketConnection() {
    final token = HiveHelper.getToken();
    DebugHelper.logSocket('Ensuring socket connection',
        event: 'ensureConnection');
    if (token != null && token.isNotEmpty) {
      if (!socketManager.isConnected) {
        DebugHelper.logSocketConnection('Initializing',
            details: 'Token available, length: ${token.length}');
        socketManager.initialize(token);
      } else {
        DebugHelper.logSocketConnection('Already connected');
      }
    } else {
      DebugHelper.logWarning('Cannot initialize socket: No token available');
    }
  }

  /// Handle trip assigned - set up route and start navigation to pickup
  void _handleTripAssigned(TripAssignedModel tripAssigned) {
    DebugHelper.logSocketReceive(
      'tripAssigned',
      data: 'tripId: ${tripAssigned.tripId}, passenger: ${tripAssigned.name}',
    );

    // Update trip state
    tripStateCubit.setTrip(tripAssigned);
    DebugHelper.logInfo('Trip state updated in TripStateCubit');

    // Set pickup and destination locations on map
    final pickupLocation = LatLng(
      tripAssigned.pickupLocation.lat,
      tripAssigned.pickupLocation.lng,
    );
    final destinationLocation = LatLng(
      tripAssigned.destination.lat,
      tripAssigned.destination.lng,
    );

    // Start location tracking and set trip locations
    mapCubit.startLocationTracking();
    mapCubit.setTripLocations(
      pickup: pickupLocation,
      destination: destinationLocation,
    );
    DebugHelper.logInfo('Trip locations set on map, location tracking started');

    // Start navigation to pickup location
    _startNavigationToPickup(tripAssigned);

    // Join room for this trip
    if (socketManager.isConnected) {
      DebugHelper.logSocketEmit('joinRoom',
          payload: 'tripId: ${tripAssigned.tripId}');
      socketManager.emitJoinRoom(tripAssigned.tripId);
    } else {
      DebugHelper.logWarning('Cannot join room: Socket not connected');
    }
  }

  /// Start navigation to pickup location (Phase 1)
  Future<void> _startNavigationToPickup(TripAssignedModel tripAssigned) async {
    final pickupLocation = LatLng(
      tripAssigned.pickupLocation.lat,
      tripAssigned.pickupLocation.lng,
    );

    // Wait for route to be fetched by MapCubit
    await Future.delayed(const Duration(milliseconds: 800));

    final routePoints = mapCubit.state.routePoints;
    final driverLocation = mapCubit.state.driverLocation;

    if (routePoints.isNotEmpty && driverLocation != null) {
      await navigationCubit.startNavigation(
        routePoints: routePoints,
        destination: pickupLocation,
        currentLocation: driverLocation,
      );
      DebugHelper.logInfo('Navigation started to pickup: ${routePoints.length} route points');
    } else {
      DebugHelper.logWarning('Cannot start navigation: routePoints=${routePoints.length}, driverLocation=$driverLocation');

      // Retry after a short delay
      await Future.delayed(const Duration(seconds: 2));
      final retryRoutePoints = mapCubit.state.routePoints;
      final retryDriverLocation = mapCubit.state.driverLocation;

      if (retryRoutePoints.isNotEmpty && retryDriverLocation != null) {
        await navigationCubit.startNavigation(
          routePoints: retryRoutePoints,
          destination: pickupLocation,
          currentLocation: retryDriverLocation,
        );
        DebugHelper.logInfo('Navigation started to pickup (retry): ${retryRoutePoints.length} route points');
      }
    }
  }

  /// Start navigation to destination or stop (Phase 2)
  Future<void> _startNavigationToDestination(LatLng destination) async {
    // Wait for route to be fetched by MapCubit
    await Future.delayed(const Duration(milliseconds: 800));

    final routePoints = mapCubit.state.routePoints;
    final driverLocation = mapCubit.state.driverLocation;

    if (routePoints.isNotEmpty && driverLocation != null) {
      await navigationCubit.startNavigation(
        routePoints: routePoints,
        destination: destination,
        currentLocation: driverLocation,
      );
      DebugHelper.logInfo('Navigation started to destination: ${routePoints.length} route points');
    } else {
      DebugHelper.logWarning('Cannot start navigation to destination: no route or location');
    }
  }

  Timer? _tripRequestTimer;

  void _showTripRequestSheet(TripRequest tripRequest) {
    if (tripStateCubit.state.hasActiveTrip || tripStateCubit.state.hasPendingRequest) return;

    // Set pending trip request in cubit (this will show the bottom sheet in _BottomArea)
    tripStateCubit.setPendingTripRequest(tripRequest);

    // Auto-reject after 20 seconds
    _tripRequestTimer?.cancel();
    _tripRequestTimer = Timer(const Duration(seconds: 20), () {
      if (tripStateCubit.state.hasPendingRequest) {
        handleRejectTripRequest();
        DebugHelper.logSocketEmit('rejectTrip (timeout)', payload: 'tripId: ${tripRequest.id}');
      }
    });
  }

  void handleAcceptTripRequest() {
    final tripRequest = tripStateCubit.state.pendingTripRequest;
    if (tripRequest == null) return;

    _tripRequestTimer?.cancel();
    _acceptTrip(tripRequest);
    tripStateCubit.clearPendingTripRequest();
  }

  void handleRejectTripRequest() {
    final tripRequest = tripStateCubit.state.pendingTripRequest;
    if (tripRequest == null) return;

    _tripRequestTimer?.cancel();
    DebugHelper.logSocketEmit('rejectTrip', payload: 'tripId: ${tripRequest.id}');
    socketManager.emitRejectTrip(tripRequest.id);
    tripStateCubit.clearPendingTripRequest();
  }

  void _acceptTrip(TripRequest tripRequest) {
    if (!socketManager.isConnected) {
      DebugHelper.logWarning('Cannot accept trip: Socket not connected');
      return;
    }
    DebugHelper.logSocketEmit('acceptTrip', payload: 'tripId: ${tripRequest.id}');
    audioHelper.playAcceptRide();
    vibrationHelper.tripEvent();
    socketManager.emitAcceptTrip(tripRequest.id);
  }

  void handleDriverArrived(BuildContext ctx) {
    final currentTrip = tripStateCubit.state.currentTrip;
    if (!socketManager.isConnected || currentTrip == null) {
      DebugHelper.logWarning('Cannot emit arrival: Socket not connected or no trip');
      return;
    }

    final currentLocation = mapCubit.state.driverLocation;
    if (currentLocation == null) {
      DebugHelper.logWarning('Cannot emit arrival: Location not available');
      return;
    }

    DebugHelper.logSocketEmit(
      'arrivalUpdateLocation',
      payload: 'tripId: ${currentTrip.tripId}, lat: ${currentLocation.latitude}, lng: ${currentLocation.longitude}',
    );

    // Emit pickup location reached
    socketManager.emitPickupLocationReached(currentTrip.tripId);

    // Emit arrival update location
    socketManager.emitArrivalUpdateLocation(
      currentTrip.tripId,
      currentLocation.latitude,
      currentLocation.longitude,
      0.0,
    );

    // Update state - this will trigger the bottom bar to show StartTripBottomSheet
    mapCubit.markArrivedAtPickup();
    tripStateCubit.markArrivedAtPickup();

    // Stop navigation to pickup - will start to destination when trip starts
    navigationCubit.stopNavigation();

    DebugHelper.logInfo('Driver arrived at pickup, state updated to readyToStart');
  }

  void handleStartTrip(BuildContext ctx) {
    final currentTrip = tripStateCubit.state.currentTrip;
    if (!socketManager.isConnected || currentTrip == null) {
      DebugHelper.logWarning('Cannot start trip: Socket not connected or no trip');
      return;
    }

    DebugHelper.logSocketEmit('startTrip', payload: 'tripId: ${currentTrip.tripId}');
    socketManager.emitStartTrip(currentTrip.tripId);
    tripStateCubit.startTrip();
    mapCubit.setCameraMode(map_state.CameraMode.follow);

    // Navigate to first stop or destination
    final tripState = tripStateCubit.state;
    if (tripState.isGoingToStop && tripState.currentDestination != null) {
      // Navigate to first stop
      final stopLocation = tripState.currentDestination!;
      final stopLatLng = LatLng(stopLocation.lat, stopLocation.lng);
      mapCubit.navigateToStop(stopLatLng);
      _startNavigationToDestination(stopLatLng);
      DebugHelper.logInfo('Started navigation to stop: ${stopLocation.address}');
    } else if (tripState.isGoingToFinalDestination) {
      // Navigate directly to destination
      final destination = currentTrip.destination;
      final destLatLng = LatLng(destination.lat, destination.lng);
      mapCubit.navigateToDestination(destLatLng);
      _startNavigationToDestination(destLatLng);
      DebugHelper.logInfo('Started navigation to destination: ${destination.address}');
    }
  }

  void handleStopLocationReached(BuildContext ctx) {
    final currentTrip = tripStateCubit.state.currentTrip;
    if (!socketManager.isConnected || currentTrip == null) {
      DebugHelper.logWarning('Cannot mark stop reached: Socket not connected or no trip');
      return;
    }

    DebugHelper.logSocketEmit('tripStopReached', payload: 'tripId: ${currentTrip.tripId}');
    socketManager.emitTripStopReached(currentTrip.tripId);
  }

  void _handleStopReached(StopReachedModel stopReachedData) {
    DebugHelper.logInfo(
      'Stop reached data received: nextStop=${stopReachedData.hasNextStop}, remainingDistance=${stopReachedData.remainingDistance}',
    );
    tripStateCubit.markStopReached(stopReachedData: stopReachedData);

    // Pause navigation while waiting at stop
    navigationCubit.pauseNavigation();
  }

  void _handleTripRouteUpdated(TripRouteUpdatedModel routeUpdate) {
    DebugHelper.logInfo(
      'Trip route updated: type=${routeUpdate.type}, location=${routeUpdate.location.address}',
    );

    // Play notification sound and vibrate
    audioHelper.playNotify();
    vibrationHelper.tripEvent();

    // Show toast notification
    final locale = AppLocalizations.of(context);
    final message = routeUpdate.isAddStop
        ? '${locale.newStopAdded}: ${routeUpdate.location.address}'
        : '${locale.destinationChanged}: ${routeUpdate.location.address}';
    Dialogs.showSuccessToast(message: message);

    // Update trip state and get navigation target
    final result = tripStateCubit.updateTripRoute(routeUpdate);

    // If we need to navigate to a new target
    if (result.shouldNavigate && result.newTarget != null) {
      final targetLatLng = LatLng(result.newTarget!.lat, result.newTarget!.lng);

      // Update map route
      if (routeUpdate.isAddStop) {
        // Navigate to the new stop
        mapCubit.navigateToStop(targetLatLng);
      } else {
        // Navigate to the new destination
        mapCubit.navigateToDestination(targetLatLng);
      }

      // Start navigation to new target
      _startNavigationToDestination(targetLatLng);
      DebugHelper.logInfo('Started navigation to updated route: ${routeUpdate.location.address}');
    }
  }

  void handleContinueTrip(BuildContext ctx) {
    final currentTrip = tripStateCubit.state.currentTrip;
    if (!socketManager.isConnected || currentTrip == null) {
      DebugHelper.logWarning('Cannot continue trip: Socket not connected or no trip');
      return;
    }

    DebugHelper.logSocketEmit('continueTrip', payload: 'tripId: ${currentTrip.tripId}');
    socketManager.emitContinueTrip(currentTrip.tripId);
    tripStateCubit.continueFromStop();

    // Navigate to next stop or destination
    final tripState = tripStateCubit.state;
    if (tripState.isGoingToStop && tripState.currentDestination != null) {
      final stopLocation = tripState.currentDestination!;
      final stopLatLng = LatLng(stopLocation.lat, stopLocation.lng);
      mapCubit.navigateToStop(stopLatLng);
      _startNavigationToDestination(stopLatLng);
      DebugHelper.logInfo('Continuing navigation to next stop: ${stopLocation.address}');
    } else if (tripState.isGoingToFinalDestination) {
      final destination = currentTrip.destination;
      final destLatLng = LatLng(destination.lat, destination.lng);
      mapCubit.navigateToDestination(destLatLng);
      _startNavigationToDestination(destLatLng);
      DebugHelper.logInfo('Continuing navigation to final destination: ${destination.address}');
    }
  }

  Future<void> handleEndTrip(BuildContext ctx) async {
    if (!socketManager.isConnected) {
      DebugHelper.logWarning('Cannot end trip: Socket not connected');
      _showSnackBar('Not connected to server');
      return;
    }

    final currentTrip = tripStateCubit.state.currentTrip;
    if (currentTrip == null) {
      DebugHelper.logWarning('Cannot end trip: No active trip');
      _showSnackBar('No active trip');
      return;
    }

    final currentLocation = mapCubit.state.driverLocation;
    if (currentLocation == null) {
      DebugHelper.logWarning('Cannot end trip: Location not available');
      _showSnackBar('Location not available');
      return;
    }

    DebugHelper.logSocketEmit('tripDestinationReached', payload: 'tripId: ${currentTrip.tripId}');
    socketManager.emitTripDestinationReached(currentTrip.tripId);
    socketManager.emitEndTrip(currentTrip.tripId);
    DebugHelper.logInfo('tripDestinationReached emitted, waiting for server response');
    navigationCubit.stopNavigation();
  }

  void _clearTripDataAfterPayment() {
    audioHelper.playNotify();
    vibrationHelper.notification();
    tripStateCubit.clearTrip();
    mapCubit.clearTrip();
    mapCubit.stopLocationTracking();
    mapCubit.setCameraMode(map_state.CameraMode.idle);
  }

  void handleCancelTrip(BuildContext ctx) {
    final currentTrip = tripStateCubit.state.currentTrip;
    if (currentTrip == null) {
      DebugHelper.logWarning('Cannot cancel trip: No active trip');
      return;
    }

    // Show cancel confirmation bottom sheet
    if (isShowingBottomSheet) return;

    isShowingBottomSheet = true;
    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      isDismissible: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => CancelOrderBottomSheet(
        onConfirmCancel: () => _showCancelReasonSheet(context, currentTrip.tripId),
        onAbortCancel: () {
          Navigator.of(context).pop();
          isShowingBottomSheet = false;
        },
      ),
    ).then((_) {
      if (isShowingBottomSheet) isShowingBottomSheet = false;
    });
  }

  void _showCancelReasonSheet(BuildContext context, String tripId) {
    Future.delayed(const Duration(milliseconds: 300), () {
      if (!Navigator.of(context).mounted) return;

      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        isDismissible: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (ctx) => BlocProvider.value(
          value: driverProgressCubit,
          child: CancelOrderReasonBottomSheet(
            onConfirmCancel: (reasonId) {
              Navigator.of(ctx).pop();
              Navigator.of(ctx).pop();
              isShowingBottomSheet = false;
              _performCancelTrip(tripId, reasonId);
            },
          ),
        ),
      ).then((_) {
        if (isShowingBottomSheet) isShowingBottomSheet = false;
      });
    });
  }

  void _performCancelTrip(String tripId, String reasonId) {
    DebugHelper.logSocketEmit('cancelTrip', payload: 'tripId: $tripId, reasonId: $reasonId');
    audioHelper.playRideCancel();
    vibrationHelper.heavy();
    socketManager.emitCancelTrip(tripId, reasonId);
    tripStateCubit.cancelTrip();
    navigationCubit.stopNavigation();
    _clearTripDataAfterPayment();
  }

  void emitLocationToSocket(LatLng position) {
    if (!socketManager.isConnected || !isDriverAvailable) return;

    // Skip default emulator location
    if (position.latitude == 37.4219983 && position.longitude == -122.084) return;

    final currentTrip = tripStateCubit.state.currentTrip;
    final hasArrivedAtPickup = tripStateCubit.state.hasArrivedAtPickup;

    if (currentTrip != null && hasArrivedAtPickup) {
      DebugHelper.logSocketEmit(
        'tripUpdateLocation',
        payload: 'tripId: ${currentTrip.tripId}, lat: ${position.latitude}, lng: ${position.longitude}',
      );
      socketManager.emitTripUpdateLocation(
        currentTrip.tripId,
        position.latitude,
        position.longitude,
        0.0,
      );
    } else {
      DebugHelper.logSocketEmit(
        'driverUpdateLocation',
        payload: 'lat: ${position.latitude}, lng: ${position.longitude}',
      );
      socketManager.emitDriverLocation(
        latitude: position.latitude,
        longitude: position.longitude,
        bearing: 0.0,
      );
    }
  }

  Future<void> _sendCurrentLocationToServer() async {
    final location = mapCubit.state.driverLocation;
    if (location == null || !socketManager.isConnected || !isDriverAvailable) {
      DebugHelper.logWarning(
        'Cannot send location: location=${location != null}, connected=${socketManager.isConnected}, available=$isDriverAvailable',
      );
      return;
    }

    if (location.latitude == 37.4219983 && location.longitude == -122.084) {
      DebugHelper.logWarning('Skipping default emulator location');
      return;
    }

    DebugHelper.logSocketEmit(
      'driverUpdateLocation',
      payload: 'lat: ${location.latitude}, lng: ${location.longitude}',
    );
    socketManager.emitDriverLocation(
      latitude: location.latitude,
      longitude: location.longitude,
      bearing: 0.0,
    );
  }

  void _showSnackBar(String message) {
    if (!Navigator.of(context).mounted) return;
    Dialogs.showSuccessToast(message: message);
  }

  void _handleFailEvent(Map<String, dynamic> data) {
    final message = data['message']?.toString() ?? '';
    DebugHelper.logError('Socket fail event received', error: message, stackTrace: null);

    final locale = AppLocalizations.of(context);
    if (message.contains(locale.cannotChangeAvailabilityWhileOnTrip)) {
      DebugHelper.logWarning('Cannot change availability while on trip');
      HiveHelper.setDriverAvailability(true);
      _isDriverAvailable = true;
      _notifyAvailabilityChanged();
      _showSnackBar(locale.youAreCurrentlyActive);
    } else {
      _showSnackBar(message);
    }
  }

  void _showNewMessageNotification(Map<String, dynamic> data) {
    if (!Navigator.of(context).mounted) return;
    if (data['isMe'] == true || isChatOpen) return;

    final currentTrip = tripStateCubit.state.currentTrip;
    if (currentTrip == null) return;

    final senderName = currentTrip.name;
    final messageText = data['message']?.toString() ?? AppLocalizations.of(context).newMessage;
    final tripId = data['tripId']?.toString() ?? currentTrip.tripId;
    final messageType = data['messageType']?.toString() ?? 'text';

    vibrationHelper.light();

    NewMessageBannerWidget(
      context: context,
      onChatOpenChanged: (isOpen) => isChatOpen = isOpen,
    ).showNewMessageNotification(
      senderName: senderName,
      messageText: messageText,
      messageType: messageType,
      tripId: tripId,
      chatRoomId: data['chatRoomId'] ?? '',
      customerAvatar: currentTrip.avatar,
      customerPhone: currentTrip.phone,
    );
  }

  TripSheetMode getTripSheetMode() {
    final tripSheetState = tripStateCubit.state.tripSheetState;
    switch (tripSheetState) {
      case TripSheetState.arrivedAtPickup:
        return TripSheetMode.arrivedAtPickup;
      case TripSheetState.readyToStart:
        return TripSheetMode.readyToStart;
      case TripSheetState.tripInProgress:
      case TripSheetState.atDestination:
        return TripSheetMode.inProgress;
      case TripSheetState.none:
      case TripSheetState.pendingRequest:
        return TripSheetMode.arrivedAtPickup;
    }
  }

  void setChatOpen(bool v) {
    isChatOpen = v;
    if (v) hasNewChat = false;
  }

  /// Open chat screen for current trip
  void handleOpenChat(BuildContext ctx) {
    final currentTrip = tripStateCubit.state.currentTrip;
    if (currentTrip == null) {
      DebugHelper.logWarning('Cannot open chat: No active trip');
      return;
    }

    DebugHelper.logInfo('Opening chat for trip: ${currentTrip.tripId}');
    setChatOpen(true);

    try {
      context.push(
        Routes.chat,
        extra: {
          'tripId': currentTrip.tripId,
          'chatRoomId': currentTrip.tripId,
          'customerName': currentTrip.name,
          'customerImage': currentTrip.avatar,
          'phone': currentTrip.phone,
        },
      ).then((_) => setChatOpen(false));
    } catch (e) {
      DebugHelper.logError('Error opening chat', error: e);
      setChatOpen(false);
    }
  }


  /// Handle force disconnect - same as token expired
  /// Clears all data and navigates to welcome screen
  Future<void> _handleForceDisconnect() async {
    try {


      SocketManager().disconnect();
      await HiveHelper.clearAllData();

      final locale = AppLocalizations.of(context);

      Future.delayed(const Duration(milliseconds: 100), () {
        Dialogs.showFailedToast(message: locale.session_expired);
        AppRoutes.router.go(Routes.login);
      });
    } catch (e) {
      DebugHelper.logError('Error handling force disconnect', error: e);
      Future.delayed(const Duration(milliseconds: 100), () {
        AppRoutes.router.go(Routes.login);
      });
    }
  }
}
