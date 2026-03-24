import 'dart:async';

import 'package:battery_plus/battery_plus.dart' as battery_plus;
import 'package:flutter_bloc/flutter_bloc.dart';

import 'battery_state.dart';

class BatteryCubit extends Cubit<BatteryStatusState> {
  final battery_plus.Battery _battery = battery_plus.Battery();
  StreamSubscription<battery_plus.BatteryState>? _batteryStateSubscription;
  Timer? _levelTimer;
  bool _isCharging = false;

  BatteryCubit() : super(BatteryStatusState.initial()) {
    _initializeBatteryMonitoring();
  }

  Future<void> _initializeBatteryMonitoring() async {
    await _emitBatteryStatus();

    _batteryStateSubscription =
        _battery.onBatteryStateChanged.listen((battery_plus.BatteryState state) {
      _isCharging = state == battery_plus.BatteryState.charging;
      _emitBatteryStatus();
    });

    _levelTimer = Timer.periodic(
      const Duration(seconds: 20),
      (_) => _emitBatteryStatus(),
    );
  }

  Future<void> _emitBatteryStatus() async {
    try {
      final level = await _battery.batteryLevel;
      if (!isClosed) {
        emit(BatteryStatusState(level: level, isCharging: _isCharging));
      }
    } catch (_) {
      if (!isClosed) {
        emit(state.copyWith());
      }
    }
  }

  @override
  Future<void> close() {
    _batteryStateSubscription?.cancel();
    _levelTimer?.cancel();
    return super.close();
  }
}


