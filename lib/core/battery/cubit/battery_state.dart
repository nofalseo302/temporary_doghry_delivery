import 'package:equatable/equatable.dart';

class BatteryStatusState extends Equatable {
  final int level;
  final bool isCharging;

  const BatteryStatusState({
    required this.level,
    required this.isCharging,
  });

  factory BatteryStatusState.initial() =>
      const BatteryStatusState(level: 100, isCharging: false);

  BatteryStatusState copyWith({
    int? level,
    bool? isCharging,
  }) {
    return BatteryStatusState(
      level: level ?? this.level,
      isCharging: isCharging ?? this.isCharging,
    );
  }

  bool get isLow => level >= 0 && level < 10 && !isCharging;

  @override
  List<Object> get props => [level, isCharging];
}


