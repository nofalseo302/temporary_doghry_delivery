import 'package:delivery/core/MainWidgets/Button/app_button.dart';
import 'package:delivery/core/MainWidgets/rating_stars.dart';
import 'package:delivery/core/helpers/hive_helper.dart';
import 'package:delivery/core/utils/app_colors.dart';
import 'package:delivery/core/utils/app_styles.dart';
import 'package:delivery/core/utils/assets.dart';
import 'package:delivery/features/home/data/models/trip_model.dart';
import 'package:delivery/features/home/view/widget/journeyBottomSheets/trip_request_location_data.dart';
import 'package:delivery/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

class DestinationBottomSheet extends StatelessWidget {
  const DestinationBottomSheet({
    super.key,
    required this.tripRequest,
    this.onAccept,
    this.onReject,
  });

  final TripRequest tripRequest;
  final VoidCallback? onAccept;
  final VoidCallback? onReject;

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context);
    final bool hasStop = tripRequest.hasStops;
    final double roundedRating = double.parse(tripRequest.averageRating.toStringAsFixed(1));
    // Calculate dynamic height based on stops count
    final double containerHeight = hasStop 
        ? (320 + (tripRequest.stopsCount * 60)).h
        : 320.h;
    return
        Container(
          height: containerHeight,
          padding: EdgeInsets.all(20.w),
          width: double.infinity,
          decoration: _buildBoxDecoration(),
          child: Column(
            children: [
              _buildDragHandle(),
              // 11.verticalSpace,
              // Text(
              //   locale.newRideRequest,
              //   style: AppStyles.font20w600.copyWith(
              //     color: AppColors.blackColor,
              //   ),
              // ),
              // 16.verticalSpace,
              // _buildUserInfoSection(
              //   context: context,
              //   roundedRating: roundedRating,
              // ),
              SizedBox(height: 10.h),
              RideTimeline(
                hasStop: hasStop,
                tripRequest: tripRequest,
              ),
              24.verticalSpace,
              _buildRideDetailsSection(
                context: context,
                // price: '${tripRequest.price} ${isEgypt!?locale.egypt:'\$'}',
                price: '${tripRequest.price}',
                distance: '${tripRequest.distance.toStringAsFixed(1)} ${locale.kilometer}',
                duration: tripRequest.time.toString(),
                paymentMethod: tripRequest.paymentMethod,
                paymentMethodImage: tripRequest.paymentMethodImage,
              ),
              20.verticalSpace,
              _buildActionButtons(context),
            ],
          ),
        );
  }

  BoxDecoration _buildBoxDecoration() {
    return BoxDecoration(
      color: AppColors.whiteColor,
      borderRadius: BorderRadius.only(
        topLeft: Radius.circular(20.r),
        topRight: Radius.circular(20.r),
      ),
      boxShadow: [
        BoxShadow(
          color: AppColors.blackColor.withOpacity(0.15),
          blurRadius: 20,
          spreadRadius: 0,
          offset: const Offset(0, -5),
        ),
      ],
    );
  }

  Widget _buildDragHandle() {
    return Container(
      width: 100.w,
      height: 4.h,
      decoration: BoxDecoration(
        color: AppColors.lightGray,
        borderRadius: BorderRadius.circular(2.r),
      ),
    );
  }

  Widget _buildUserInfoSection({
    required BuildContext context,
    required double roundedRating,
  }) {
    return Row(
      children: [
        CircleAvatar(
          radius: 30.r,
          backgroundImage: NetworkImage(tripRequest.avatar),
          onBackgroundImageError: (_, __) {},
          child: tripRequest.avatar.isEmpty ? SvgPicture.asset(Assets.user) : null,
        ),
        12.horizontalSpace,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tripRequest.name,
              style: AppStyles.font18w600.copyWith(
                color: AppColors.blackColor,
              ),
            ),
            StarRating(rating: roundedRating),
          ],
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return Divider(
      height: 2.h,
      color: AppColors.lightGray,
    );
  }

  Widget _buildRideDetailsSection({
    required BuildContext context,
    required String price,
    required String distance,
    required String duration,
    required String paymentMethod,
    required String paymentMethodImage,
  }) {
    final locale = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildDetailColumn(
                label: locale.distance,
                value: "$distance ${locale.kilometer}",
              ),
              _buildDetailColumn(
                label: locale.totalFare,
                value: price,
              ),
              _buildDetailColumn(
                label: locale.payementMeathod,
                value: paymentMethod,
              ),
            ],
          ),
          // SizedBox(height: 12.h),
          // // Payment method row
          // Row(
          //   children: [
          //     if (paymentMethodImage.isNotEmpty) ...[
          //       Image.network(
          //         paymentMethodImage,
          //         width: 24.w,
          //         height: 24.h,
          //         errorBuilder: (context, error, stackTrace) =>
          //           Icon(Icons.payment, size: 24.w),
          //       ),
          //       SizedBox(width: 8.w),
          //     ],
          //     Text(
          //       paymentMethod.isNotEmpty
          //           ? paymentMethod
          //           : 'Payment',
          //       style: AppStyles.font14w500.copyWith(
          //         color: AppColors.black.withOpacity(0.7),
          //       ),
          //     ),
          //   ],
          // ),
        ],
      ),
    );
  }

  Widget _buildDetailColumn({
    required String label,
    required String value,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppStyles.font13w400.copyWith(
            color: AppColors.black.withOpacity(.5),
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          value,
          overflow: TextOverflow.ellipsis,
          style: AppStyles.font16w600.copyWith(
            color: AppColors.black,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    final locale = AppLocalizations.of(context);
    return Row(
      children: [
        Expanded(
          child: AppButton.build(
            type: AppButtonType.filled,
            textColor: AppColors.whiteColor,
            backgroundColor: AppColors.primaryColor,
            text: locale.accept,
            onPressed: onAccept ?? () {},
          ),
        ),
        SizedBox(width: 16.w),
        Expanded(
          child: AppButton.build(
            type: AppButtonType.outline,
            textColor: AppColors.red,
            backgroundColor: AppColors.white700,
            text: locale.reject,
            onPressed: onReject ?? () {},
          ),
        ),
      ],
    );
  }
}
