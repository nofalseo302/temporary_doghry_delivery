import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:delivery/core/MainWidgets/Button/app_button.dart';
import 'package:delivery/core/utils/app_styles.dart';
import 'package:delivery/core/utils/assets.dart';
import 'package:delivery/features/home/data/models/trip_assigned_model.dart';
import 'package:delivery/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:delivery/core/utils/app_colors.dart';

class StartTripBottomSheet extends StatelessWidget {
  final VoidCallback onStart;
  final VoidCallback onCancel;
  final TripAssignedModel tripAssigned;
  final VoidCallback? onChatOpened;
  final VoidCallback? onCallPressed;
  final bool showChatBadge;

  const StartTripBottomSheet({
    super.key,
    required this.onStart,
    required this.onCancel,
    required this.tripAssigned,
    this.onChatOpened,
    this.onCallPressed,
    this.showChatBadge = false,
  });

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context);

    return Container(
      height: 230.h,
      width: 1.sw,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.r),
          topRight: Radius.circular(20.r),
        ),
        color: AppColors.whiteColor,
      ),
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  '${locale.waitingFor} "${tripAssigned.name}" !',
                  style: AppStyles.font16w600.copyWith(
                    color: AppColors.primaryColor,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),

            ],
          ),
          10.verticalSpace,
          AppButton.build(
            type: AppButtonType.filled,
            textColor: AppColors.whiteColor,
            backgroundColor: AppColors.primaryColor,
            text: locale.startTheTrip,
            onPressed: onStart,
          ),
          10.verticalSpace,
          AppButton.build(
            type: AppButtonType.outline,
            textColor: AppColors.red,
            backgroundColor: AppColors.red,
            text: locale.cancel,
            onPressed: onCancel,
          ),
        ],
      ),
    );
  }
}

/// Floating customer info card to display on the map
/// RTL-compatible: Avatar and name on the right, action buttons on the left
class FloatingCustomerInfoCard extends StatelessWidget {
  final TripAssignedModel tripAssigned;
  final String destinationAddress;
  final VoidCallback? onChatOpened;
  final VoidCallback? onCallPressed;
  final bool showChatBadge;

  const FloatingCustomerInfoCard({
    super.key,
    required this.tripAssigned,
    required this.destinationAddress,
    this.onChatOpened,
    this.onCallPressed,
    this.showChatBadge = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.1),
            blurRadius: 15,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          // Left side: Call and Chat buttons (for RTL layout)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Call button
              GestureDetector(
                onTap: onCallPressed,
                child: Container(
                  padding: EdgeInsets.all(10.w),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.lightBlue,
                  ),
                  child: SvgPicture.asset(
                    Assets.call,
                    width: 22.w,
                    height: 22.h,
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              // Chat button with optional badge
              GestureDetector(
                onTap: onChatOpened,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      padding: EdgeInsets.all(10.w),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color.fromRGBO(25, 152, 0, 0.12),
                      ),
                      child: SvgPicture.asset(
                        Assets.chat,
                        width: 22.w,
                        height: 22.h,
                      ),
                    ),
                    if (showChatBadge)
                      Positioned(
                        top: -4,
                        right: -4,
                        child: Container(
                          height: 12.h,
                          width: 12.h,
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),

          SizedBox(width: 16.w),

          // Center: Customer Name and Destination
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  tripAssigned.name,
                  style: AppStyles.font16w600.copyWith(
                    color: AppColors.blackColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                ),
                SizedBox(height: 4.h),
                Text(
                  destinationAddress,
                  style: AppStyles.font13w400.copyWith(
                    color: AppColors.primaryColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                ),
              ],
            ),
          ),

          SizedBox(width: 12.w),

          // Right side: Customer Avatar
          ClipOval(
            child: CachedNetworkImage(
              imageUrl: tripAssigned.avatar,
              width: 56.w,
              height: 56.w,
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(
                width: 56.w,
                height: 56.w,
                color: AppColors.lightGray,
                child: Icon(Icons.person, color: AppColors.grey),
              ),
              errorWidget: (context, url, error) => Container(
                width: 56.w,
                height: 56.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.lightGray,
                ),
                child: Icon(Icons.person, color: AppColors.grey, size: 30.w),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
