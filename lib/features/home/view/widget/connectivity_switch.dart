import 'package:animated_toggle_switch/animated_toggle_switch.dart';
import 'package:delivery/core/utils/assets.dart';
import 'package:delivery/core/utils/app_colors.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';

class ConnectivitySwitch extends StatefulWidget {
  const ConnectivitySwitch({
    super.key,
    required this.onTap,
    required this.init,
  });

  final Future<bool?> Function() onTap;
  final bool init;

  @override
  State<ConnectivitySwitch> createState() => _ConnectivitySwitchState();
}

class _ConnectivitySwitchState extends State<ConnectivitySwitch> {
  bool isEnabled = true;
  late bool _currentValue;

  @override
  void initState() {
    super.initState();
    _currentValue = widget.init;
  }

  @override
  void didUpdateWidget(ConnectivitySwitch oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Update state when parent widget changes the init value
    if (oldWidget.init != widget.init) {
      setState(() {
        _currentValue = widget.init;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context);

    return Padding(
      padding: const EdgeInsets.all(4.0),
      child: AnimatedToggleSwitch<bool>.dual(
        current: _currentValue && isEnabled,
        active: isEnabled,
        first: false,
        second: true,
        spacing: 20.0,
        style: ToggleStyle(
          backgroundColor:
              _currentValue ? AppColors.primaryColor : AppColors.lightGray,
          borderColor: Colors.transparent,
        ),
        borderWidth: 5.0,
        height: 55,
        onChanged: (b) async {
          setState(() {
            isEnabled = false; // Disable during API call
          });
          await widget.onTap();
          await Future.delayed(const Duration(milliseconds: 500));

          if (mounted) {
            setState(() {
              isEnabled = true;
            });
          }
        },
        styleBuilder: (_) =>
            const ToggleStyle(indicatorColor: AppColors.whiteColor),
        iconBuilder: (value) => value
            ? Image.asset(
                Assets.online,
                height: 25,
                width: 25,
                color: AppColors.primaryColor,
              )
            : Image.asset(Assets.offline),
        textBuilder: (value) => Center(
          child: Text(
            value ? locale.online : locale.offline,
            style: TextStyle(
              color: value ? AppColors.whiteColor : AppColors.darkGray,
            ),
          ),
        ),
      ),
    );
  }
}
