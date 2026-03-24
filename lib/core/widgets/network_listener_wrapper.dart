import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../Network/Network_connection/cubit/network_cubit.dart';
import '../Network/Network_connection/cubit/network_state.dart';
import '../battery/cubit/battery_cubit.dart';
import '../battery/cubit/battery_state.dart';
import 'low_battery_dialog.dart';
import 'no_internet_dialog.dart';

class NetworkListenerWrapper extends StatelessWidget {
  final Widget child;

  const NetworkListenerWrapper({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BatteryCubit, BatteryStatusState>(
      builder: (context, batteryState) {
        final isBatteryLow = batteryState.isLow;
        return BlocBuilder<NetworkCubit, NetworkState>(
          builder: (context, networkState) {
            final isDisconnected = networkState is NetworkDisconnected;

            return Stack(
              children: [
                child,
                if (isDisconnected)
                  const Positioned.fill(
                    child: Material(
                      color: Colors.black54,
                      child: Center(
                        child: NoInternetDialog(),
                      ),
                    ),
                  ),
                if (isBatteryLow)
                  Positioned.fill(
                    child: Material(
                      color: Colors.black54,
                      child: Center(
                        child: LowBatteryDialog(
                          batteryLevel: batteryState.level,
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
  }
}

