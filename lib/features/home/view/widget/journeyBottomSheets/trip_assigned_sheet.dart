import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:dotted_line/dotted_line.dart';
import 'package:delivery/core/MainWidgets/Button/app_button.dart';
import 'package:delivery/core/MainWidgets/rating_stars.dart';
import 'package:delivery/core/utils/app_colors.dart';
import 'package:delivery/core/utils/app_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:delivery/core/utils/assets.dart';
import 'package:flutter_svg/svg.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../data/models/trip_assigned_model.dart';
import '../url_luncher.dart';

enum TripSheetMode {
  arrivedAtPickup,
  readyToStart,
  inProgress,
}

class DriverArriveBottomSheet extends StatelessWidget {
  const DriverArriveBottomSheet({
    super.key,
    this.onArrived,
    this.onEndTrip,
    this.onCancelTrip,
    this.onChatOpened,
    this.onChatClosed,
    this.showChatBadge = false,
    required this.tripAssigned,
    this.mode = TripSheetMode.arrivedAtPickup,
  });

  final TripAssignedModel tripAssigned;
  final VoidCallback? onArrived;
  final VoidCallback? onEndTrip;
  final VoidCallback? onCancelTrip;
  final VoidCallback? onChatOpened;
  final VoidCallback? onChatClosed;
  final TripSheetMode mode;
  final bool showChatBadge;

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context);
    // Calculate dynamic height based on stops count
    final double containerHeight = tripAssigned.hasStops
        ? (260 + (tripAssigned.stopsCount * 60)).sp
        : 260.sp;

    return Container(
      height: containerHeight,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.r),
          topRight: Radius.circular(20.r),
        ),
        color: AppColors.whiteColor,
      ),
      padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 20.h),
      child: Column(
        children: [
          // Column(
          //   crossAxisAlignment: CrossAxisAlignment.start,
          //   children: [
          //     Text(
          //       '${locale.arrivingIn} 10 min',
          //       style: AppStyles.font20w600.copyWith(
          //         color: AppColors.blackColor,
          //       ),
          //     ),
          //     15.verticalSpace,
          //     Row(
          //       children: [
          //         ClipOval(
          //           child: CachedNetworkImage(
          //             imageUrl: tripAssigned.avatar,
          //             width: 50.w,
          //             height: 50.w,
          //             errorWidget: (context, url, error) => Image.asset(
          //               Assets.profile,
          //               width: 50.w,
          //               height: 50.w,
          //               color: AppColors.grey,
          //             ),
          //           ),
          //         ),
          //         const SizedBox(width: 5),
          //         Expanded(
          //           child: Column(
          //             crossAxisAlignment: CrossAxisAlignment.start,
          //             mainAxisAlignment: MainAxisAlignment.spaceAround,
          //             children: [
          //               Text(
          //                 tripAssigned.name,
          //                 style: AppStyles.font12w500.copyWith(
          //                   color: AppColors.blackColor,
          //                   fontSize: 20.sp,
          //                   fontWeight: FontWeight.w500,
          //                 ),
          //               ),
          //               StarRating(
          //                   rating: double.parse(
          //                       tripAssigned.averageRating.toStringAsFixed(2))),
          //             ],
          //           ),
          //         ),
          //         Row(
          //           children: [
          //             GestureDetector(
          //               onTap: onChatOpened,
          //               child: Stack(
          //                 clipBehavior: Clip.none,
          //                 children: [
          //                   Container(
          //                     padding: const EdgeInsets.all(8),
          //                     decoration: BoxDecoration(
          //                       shape: BoxShape.circle,
          //                       color: const Color(0xff199800).withOpacity(0.1),
          //                     ),
          //                     child: SvgPicture.asset(Assets.chat),
          //                   ),
          //                   if (showChatBadge)
          //                     Positioned(
          //                       top: -2,
          //                       right: -2,
          //                       child: Container(
          //                         height: 10,
          //                         width: 10,
          //                         decoration: const BoxDecoration(
          //                             color: Colors.red,
          //                             shape: BoxShape.circle),
          //                       ),
          //                     ),
          //                 ],
          //               ),
          //             ),
          //             const SizedBox(width: 10),
          //             GestureDetector(
          //               onTap: () {
          //                 makePhoneCallWidget(tripAssigned.phone);
          //               },
          //               child: Container(
          //                 padding: const EdgeInsets.all(8),
          //                 decoration: const BoxDecoration(
          //                   shape: BoxShape.circle,
          //                   color: AppColors.lightBlue,
          //                 ),
          //                 child: SvgPicture.asset(Assets.call),
          //               ),
          //             ),
          //           ],
          //         ),
          //       ],
          //     ),
          //   ],
          // ),
          // 20.verticalSpace,
          // Divider(
          //   height: 2.h,
          //   color: AppColors.lightGray,
          // ),
          SizedBox(height: 20.h),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    children: [
                      SvgPicture.asset(Assets.pickUpSvg),
                      if (tripAssigned.hasStops) ...[
                        SizedBox(height: 4.h),
                        for (int i = 0; i < tripAssigned.stops.length; i++) ...[
                          DottedLine(
                            direction: Axis.vertical,
                            lineLength: 40.h,
                            lineThickness: 2.w,
                            dashLength: 4.w,
                            dashColor: AppColors.darkGray,
                            dashGapLength: 4.w,
                          ),
                          SvgPicture.asset(Assets.stopSvg),
                          SizedBox(height: 4.h),
                        ],
                      ],
                      DottedLine(
                        direction: Axis.vertical,
                        lineLength: 40.h,
                        lineThickness: 2.w,
                        dashLength: 4.w,
                        dashColor: AppColors.darkGray,
                        dashGapLength: 4.w,
                      ),
                      SvgPicture.asset(Assets.dropOffSvg),
                    ],
                  ),
                  12.horizontalSpace,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _build_distination(
                          locale.stopAt,
                          tripAssigned.pickupLocation.address,
                        ),
                        if (tripAssigned.hasStops) ...[
                          for (int i = 0;
                              i < tripAssigned.stops.length;
                              i++) ...[
                            16.verticalSpace,
                            _build_distination(
                              "${locale.stopLocation} ${i + 1}",
                              tripAssigned.stops[i].address,
                            ),
                          ],
                        ],
                        16.verticalSpace,
                        _build_distination(
                          locale.dropOffAt,
                          tripAssigned.destination.address,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          const Spacer(),
          _buildButtons(context, locale),
        ],
      ),
    );
  }

  Column _build_distination(String label, String address) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppStyles.font13w400
              .copyWith(color: AppColors.black.withOpacity(.5)),
        ),
        Text(
          address,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: AppStyles.font12w500.copyWith(fontSize: 16),
        ),
      ],
    );
  }

  Widget _buildButtons(BuildContext context, AppLocalizations locale) {
    // switch (mode) {
    //   case TripSheetMode.arrivedAtPickup:
    return Row(
      children: [
        Expanded(
          child: AppButton.build(
            type: AppButtonType.filled,
            textColor: AppColors.white700,
            backgroundColor: AppColors.primaryColor,
            text: locale.arrived,
            onPressed: onArrived ?? () {},
          ),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: AppButton.build(
            type: AppButtonType.outline,
            textColor: AppColors.redAlertColor,
            backgroundColor: AppColors.white700,
            text: locale.cancel,
            onPressed: onCancelTrip ?? () {},
          ),
        ),
      ],
    );

    //   case TripSheetMode.readyToStart:
    //     return Row(
    //       children: [
    //         Expanded(
    //           child: AppButton.build(
    //             type: AppButtonType.filled,
    //             textColor: AppColors.white700,
    //             backgroundColor: AppColors.primaryColor,
    //             text: locale.startTheTrip,
    //             onPressed: onStartTrip ?? () {},
    //           ),
    //         ),
    //         SizedBox(width: 10.w),
    //         Expanded(
    //           child: AppButton.build(
    //             type: AppButtonType.outline,
    //             textColor: AppColors.redAlertColor,
    //             backgroundColor: AppColors.white700,
    //             text: locale.cancelJourney,
    //             onPressed: onCancelTrip ?? () {},
    //           ),
    //         ),
    //       ],
    //     );
    //
    //   case TripSheetMode.inProgress:
    //     // TODO: Handle this case.
    //     return SizedBox.shrink();
    // }
  }
}
