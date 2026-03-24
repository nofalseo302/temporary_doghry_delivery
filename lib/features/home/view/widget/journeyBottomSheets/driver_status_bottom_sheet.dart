import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:delivery/core/utils/app_colors.dart';

import '../../../../../core/utils/app_styles.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../logic/cubit/driver_progress_cubit.dart';
import '../../../logic/cubit/driver_progress_state.dart';

class DriverStatusSheet extends StatelessWidget {
  const DriverStatusSheet({
    super.key,
  });

  /// Extract earnings value from string like "0 EGP" or "2500 EGP"
  String _extractEarnings(String earningsStr) {
    return earningsStr.replaceAll(RegExp(r'[^\d]'), '');
  }

  /// Extract trips count from string like "0 trips" or "4 trips"
  String _extractTripsCount(String tripsStr) {
    return tripsStr.replaceAll(RegExp(r'[^\d]'), '');
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context);

    return BlocBuilder<DriverProgressCubit, DriverProgressState>(
      builder: (context, state) {
        // Default values
        String completedTrips = '0';
        String todayEarnings = '0';
        String onlineDuration = '0m';
        String formatedEarnings = '0.00';

        if (state is DriverProgressLoaded) {
          // Parse data from the loaded state
          final data = state.progressData;
          completedTrips = _extractTripsCount(data.completedTrips);
          todayEarnings = data.todayEarnings;
          onlineDuration = data.onlineDuration;
          formatedEarnings = formatEarnings(todayEarnings);
        }

        return Container(
          // height: 110.sp,
          padding:
              EdgeInsets.only(top: 30, right: 20.w, left: 20.w, bottom: 30.w),
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.primaryColor,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.blackColor.withOpacity(0.25),
                blurRadius: 26,
                spreadRadius: -10,
                offset: const Offset(0, 0),
              )
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: _buildStatusRow(
                  tit: locale.completedJournies,
                  sub: completedTrips,
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: _buildStatusRow(
                  tit: locale.todayEarnings,
                  sub: formatedEarnings,
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: _buildStatusRow(
                  tit: locale.onlineFor,
                  sub: onlineDuration,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Column _buildStatusRow({
    required String tit,
    required String sub,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          tit,
          style: AppStyles.font14w600.copyWith(
            color: AppColors.white500,
            fontSize: 12.sp,
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          sub,
          overflow: TextOverflow.ellipsis,
          style: AppStyles.font18w600.copyWith(
            color: AppColors.white700,
            fontSize: 14.sp,
          ),
        ),
      ],
    );
  }
}

String formatEarnings(String earnings) {
  final numberString = earnings.split(' ').first;

  final value = double.tryParse(numberString) ?? 0.0;

  final formatted = value.toStringAsFixed(2);

  final currency = earnings.contains(' ') ? earnings.split(' ').last : '';

  return '$formatted $currency';
}
