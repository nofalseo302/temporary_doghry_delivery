import 'dart:async';

import 'package:dotted_line/dotted_line.dart';
import 'package:delivery/core/MainWidgets/Button/app_button.dart';
import 'package:delivery/core/MainWidgets/Button/rounded_button.dart';
import 'package:delivery/core/MainWidgets/rating_stars.dart';
import 'package:delivery/core/utils/app_colors.dart';
import 'package:delivery/core/utils/app_styles.dart';
import 'package:delivery/core/utils/assets.dart';
import 'package:delivery/features/home/data/models/trip_model.dart';
import 'package:delivery/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

class CircularCountdown extends StatefulWidget {
  final int seconds;

  const CircularCountdown({super.key, this.seconds = 30});

  @override
  State<CircularCountdown> createState() => _CircularCountdownState();
}

class _CircularCountdownState extends State<CircularCountdown> {
  late int remainingSeconds;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    remainingSeconds = widget.seconds;
    startTimer();
  }

  void startTimer() {
    timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (remainingSeconds == 0) {
        timer.cancel();
      } else {
        setState(() {
          remainingSeconds--;
        });
      }
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context);
    double progress = remainingSeconds / widget.seconds;

    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final timeText =
        "${twoDigits(remainingSeconds ~/ 60)}:${twoDigits(remainingSeconds % 60)}";

    return SizedBox(
      width: 170,
      height: 170,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Outer circle progress
          SizedBox(
            width: 150,
            height: 150,
            child: CircularProgressIndicator(
              value: progress,
              strokeWidth: 7,
              strokeCap: StrokeCap.round,
              backgroundColor: AppColors.main50,
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryColor),
            ),
          ),

          // White inner circle
          Container(
            width: 135,
            height: 135,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
          ),

          // Text
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(timeText,
                  style: AppStyles.font30w600
                      .copyWith(color: AppColors.primaryColor)),
              4.verticalSpace,
              Text(
                locale.timeLeft,
                style: AppStyles.font13w400.copyWith(
                  color: AppColors.black,
                ),
              ),
            ],
          )
        ],
      ),
    );
  }
}
