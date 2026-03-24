import 'dart:async';

import 'package:delivery/core/MainWidgets/Button/app_button.dart';
import 'package:delivery/core/utils/app_colors.dart';
import 'package:delivery/core/utils/app_styles.dart';
import 'package:delivery/features/home/data/models/trip_assigned_model.dart';
import 'package:delivery/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:cached_network_image_ce/cached_network_image.dart';

import '../../../../../core/utils/assets.dart';

class WaitingBottomSheet extends StatefulWidget {
  const WaitingBottomSheet({
    super.key,
    required this.trip,
    this.stopReachedData,
    required this.onContinue,
    required this.onCancel,
  });

  final TripAssignedModel trip;
  final StopReachedModel? stopReachedData;
  final VoidCallback onContinue;
  final VoidCallback onCancel;

  @override
  State<WaitingBottomSheet> createState() => _WaitingBottomSheetState();
}

class _WaitingBottomSheetState extends State<WaitingBottomSheet> {
  Timer? _timer;
  int _seconds = 0;
  int _minutes = 0;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _seconds++;
          if (_seconds == 60) {
            _seconds = 0;
            _minutes++;
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20.r),
              topRight: Radius.circular(20.r),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.start  ,
                children: [
                  Text(
                    "Waiting for \"${widget.trip.name}\" ",
                    style: AppStyles.font20w600.copyWith(
                      color: AppColors.primaryColor,
                    ),
                  ),
                ],
              ),
              8.verticalSpace,
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildTimeBox(
                      _minutes.toString().padLeft(2, '0'), locale.minutes),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 15, vertical: 20),
                    child: Text(
                      ":",
                      style: TextStyle(
                        fontSize: 24.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  _buildTimeBox(
                      _seconds.toString().padLeft(2, '0'), locale.seconds),
                ],
              ),
              18.verticalSpace,
              Column(
                children: [
                  Text(
                    "${locale.waitingDescription1} ${widget.stopReachedData?.waitingTimeBeforeCalculateFees} ${locale.minutes}.",
                    textAlign: TextAlign.center,
                    style: AppStyles.font13w400.copyWith(
                      color: AppColors.black.withOpacity(0.5),
                    ),
                  ),
                  Text(
                    locale.waitingDescription2,
                    textAlign: TextAlign.center,
                    style: AppStyles.font13w400.copyWith(
                      color: AppColors.black.withOpacity(0.5),
                    ),
                  ),
                ],
              ),
              20.verticalSpace,
              AppButton.build(
                type: AppButtonType.filled,
                text: locale.continueTrip,
                backgroundColor: AppColors.primaryColor,
                textColor: Colors.white,
                onPressed: widget.onContinue,
              ),
              SizedBox(height: 16.h),
              AppButton.build(
                type: AppButtonType.outline,
                text: locale.cancelTrip,
                backgroundColor: Colors.white,
                textColor: Colors.red,
                onPressed: widget.onCancel,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTimeBox(String value, String label) {
    return Expanded(
      child: Column(
        children: [
          Container(
            // width: 100.w,
            height: 60.h,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Color(0xFFE8F5E9),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Text(
              value,
              style: AppStyles.font24w500.copyWith(
                color: AppColors.primaryColor,
              ),
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            label,
            style: AppStyles.font13w400,
          ),
        ],
      ),
    );
  }
}
