import 'dart:async';
import 'package:delivery/features/home/data/models/cancel_reasons_model.dart';
import 'package:delivery/features/home/logic/repo/home_repo.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/socket/socket_manager.dart';
import '../../../../core/helpers/debugging_helper.dart';
import '../../data/models/driver_progress_model.dart';
import 'driver_progress_state.dart';

/// Cubit for managing delivery progress data with periodic updates
class DriverProgressCubit extends Cubit<DriverProgressState> {
  final SocketManager _socketManager;
  StreamSubscription<Map<String, dynamic>>? _progressSubscription;
  StreamSubscription<SocketStatus>? _connectionSubscription;
  Timer? _periodicTimer;
  bool _hasRequestedInitialData = false;
  final HomeRepo homeRepo = HomeRepo();
  DriverProgressCubit(this._socketManager) : super(const DriverProgressInitial());

  /// Initialize and start listening to delivery progress data
  void initialize() {
    DebugHelper.logSocket('Initializing DriverProgressCubit');

    // Listen to socket progress data stream
    _progressSubscription = _socketManager.onDriverProgressData.listen(
      _handleProgressData,
      onError: (error) {
        DebugHelper.logError('Error receiving delivery progress data', error: error);
        emit(DriverProgressError('Error receiving progress data: $error'));
      },
    );

    // Listen to connection status to request data when connected
    _connectionSubscription = _socketManager.connectionStatus.listen((status) {
      DebugHelper.logSocketConnection(status.toString(), details: 'DriverProgressCubit');
      if (status == SocketStatus.connected && !_hasRequestedInitialData) {
        DebugHelper.logInfo('Socket connected, requesting initial progress data');
        Future.delayed(const Duration(seconds: 1), () {
          requestProgressUpdate();
          _hasRequestedInitialData = true;
        });
      }
    });

    // If already connected, request immediately
    if (_socketManager.isConnected) {
      DebugHelper.logInfo('Socket already connected, requesting progress data immediately');
      requestProgressUpdate();
      _hasRequestedInitialData = true;
    }

    // Start periodic timer to request progress every 5 minutes
    _startPeriodicTimer();
    DebugHelper.logInfo('Periodic timer started (5 minutes interval)');
  }

  /// Start periodic timer to emit driverProgress every 5 minutes
  void _startPeriodicTimer() {
    _periodicTimer?.cancel();
    
    _periodicTimer = Timer.periodic(
      const Duration(minutes: 5),
      (_) {
        requestProgressUpdate();
      },
    );
    
  }

  /// Stop periodic timer
  void _stopPeriodicTimer() {
    _periodicTimer?.cancel();
    _periodicTimer = null;
  }

  /// Request delivery progress update from server
  void requestProgressUpdate() {
    if (!_socketManager.isConnected) {
      DebugHelper.logWarning('Cannot request progress: Socket not connected');
      return;
    }
    
    DebugHelper.logSocketEmit('driverProgress');
    _socketManager.emitDriverProgress();
  }

  /// Handle incoming progress data from socket
  void _handleProgressData(Map<String, dynamic> data) {
    DebugHelper.logSocketReceive('driverProgressData', data: data);
    try {
      final progressModel = DriverProgressModel.fromJson(data);
      DebugHelper.logSuccess(
        'Progress data loaded: ${progressModel.completedTrips} trips, ${progressModel.todayEarnings} earnings',
      );
      emit(DriverProgressLoaded(progressModel));
    } catch (e) {
      DebugHelper.logError('Error parsing delivery progress data', error: e);
      emit(const DriverProgressError('Error parsing progress data'));
    }
  }

  /// Pause periodic updates (e.g., when app goes to background)
  void pause() {
    _stopPeriodicTimer();
  }

  /// Resume periodic updates
  void resume() {
    requestProgressUpdate();
    _startPeriodicTimer();
  }

  @override
  Future<void> close() {
    _stopPeriodicTimer();
    _progressSubscription?.cancel();
    _connectionSubscription?.cancel();
    return super.close();
  }

  // get cancel reasons
  void getCancelReasons() async {
    emit(const CancellationReasonsLoading());
    try {
      final response = await homeRepo.getCancelReasons();
      if (response.status && response.data != null) {
        // response.data is already a List<dynamic>, not a Map
        List<CancelReason> reasons = [];
        
        if (response.data is List) {
          reasons = (response.data as List)
              .map((item) {
                if (item is Map<String, dynamic>) {
                  return CancelReason.fromJson(item);
                } else {
                  // Handle case where item might be dynamic
                  return CancelReason.fromJson(item as Map<String, dynamic>);
                }
              })
              .toList();
        } else if (response.data is Map<String, dynamic>) {
          // Fallback: if data is wrapped in a Map with 'data' key
          final dataMap = response.data as Map<String, dynamic>;
          if (dataMap.containsKey('data') && dataMap['data'] is List) {
            reasons = (dataMap['data'] as List)
                .map((item) => CancelReason.fromJson(item as Map<String, dynamic>))
                .toList();
          }
        }
        
        emit(CancellationReasonsLoaded(reasons));
      } else {
        emit(CancellationReasonsFailure(
          response.message ?? 'Error fetching cancel reasons',
        ));
      }
    } catch (e) {
      emit(CancellationReasonsFailure(
        'Error parsing cancel reasons: $e',
      ));
    }
  }
}

