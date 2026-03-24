import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:delivery/core/MainWidgets/Button/app_button.dart';
import 'package:delivery/core/utils/app_colors.dart';
import 'package:delivery/core/utils/app_styles.dart';
import 'package:delivery/core/utils/assets.dart';
import 'package:delivery/features/home/data/models/trip_assigned_model.dart';
import 'package:delivery/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

class NextStopBottomSheet extends StatelessWidget {
  const NextStopBottomSheet({
    super.key,
    required this.trip,
    required this.currentDestination,
    required this.onStopLocation,
    required this.onEndTrip,
    required this.hasStop,
  });

  final TripAssignedModel trip;
  final LocationModel? currentDestination;
  final VoidCallback onStopLocation;
  final VoidCallback onEndTrip;
  final bool hasStop;

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context);
    return Container(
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
          Container(
            width: 40.w,
            height: 4.h,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),
          16.verticalSpace,
          // Destination info
          Container(
            decoration: BoxDecoration(
              // color: Colors.grey[50],
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Row(
              children: [
                Container(
                  height: 50.w,
                  width: 50.w,
                  decoration: BoxDecoration(
                    color: AppColors.primaryColor.withOpacity(.1),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: SvgPicture.asset(
                      Assets.dropLocation,
                      color: AppColors.primaryColor,
                      width: 24.w,
                      height: 24.w,
                    ),
                  ),
                ),
                16.horizontalSpace,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hasStop ? locale.stopLocation : locale.destinationLocation,
                        style: AppStyles.font14w400.copyWith(color: Colors.grey),
                      ),
                      Text(
                        currentDestination?.address ?? trip.destination.address,
                        style: AppStyles.font16w600,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          16.verticalSpace,
          // Buttons row
          Row(
            children: [
              if (hasStop)
                Expanded(
                  child: AppButton.build(
                    type: AppButtonType.filled,
                    text: locale.stopLocation,
                    backgroundColor: Color(0xFF008955),
                    textColor: Colors.white,
                    onPressed: onStopLocation,
                  ),
                ),
              if (hasStop) SizedBox(width: 16.w),
              Expanded(
                child: AppButton.build(
                  type: AppButtonType.outline,
                  text: locale.endTrip,
                  backgroundColor: Colors.white,
                  textColor: Colors.red,
                  onPressed: onEndTrip,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
