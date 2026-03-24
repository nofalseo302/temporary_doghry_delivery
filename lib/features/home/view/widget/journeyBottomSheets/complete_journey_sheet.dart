import 'package:delivery/core/MainWidgets/rating_stars.dart';
import 'package:delivery/core/utils/app_colors.dart';
import 'package:delivery/core/utils/app_styles.dart';
import 'package:delivery/core/utils/assets.dart';
import 'package:delivery/features/home/view/widget/journeyBottomSheets/slider_button.dart';
import 'package:delivery/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';

class CompleteJourneySheet extends StatelessWidget {
  const CompleteJourneySheet({
    super.key,
    required this.customerName,
    required this.customerImage,
    required this.customerRate,
    required this.destination,
    required this.createdAt,
    required this.onComplete,
    required this.mobile,
    required this.orderId,
  });

  final String customerName;
  final String customerImage;
  final double customerRate;
  final String destination;
  final DateTime createdAt;
  final VoidCallback onComplete;
  final String mobile;
  final int orderId;

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context);

    return Container(
      height: 300.sp,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.r),
          topRight: Radius.circular(20.r),
        ),
        color: AppColors.whiteColor,
      ),
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
      child: SingleChildScrollView(
        child: Column(
          children: [
            CustomerUserTile(
              name: customerName,
              image: customerImage,
              rate: customerRate,
              mobile: mobile,
              orderId: orderId,
            ),
            20.verticalSpace,
            Divider(
              height: 2.h,
              color: AppColors.lightGray,
            ),
            20.verticalSpace,
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              mainAxisSize: MainAxisSize.max,
              children: [
                SvgPicture.asset(Assets.location),
                8.horizontalSpace,
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      locale.to,
                      style: AppStyles.font12w500
                          .copyWith(color: AppColors.darkGray),
                    ),
                    SizedBox(
                      width: 240.w,
                      child: Text(
                        destination,
                        overflow: TextOverflow.ellipsis,
                        style: AppStyles.font12w500.copyWith(fontSize: 16),
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Text(
                  DateFormat('hh:mm a').format(createdAt),
                  style:
                      AppStyles.font12w500.copyWith(color: AppColors.darkGray),
                ),
              ],
            ),
            20.verticalSpace,

          ],
        ),
      ),
    );
  }
}

class CustomerUserTile extends StatelessWidget {
  const CustomerUserTile({
    super.key,
    required this.name,
    required this.image,
    required this.rate,
    required this.mobile,
    required this.orderId,
  });

  final String name;
  final String image;
  final double rate;
  final String mobile;
  final int orderId;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        radius: 25.r,
        child: Image.network(
          width: 60.w,
          image,
          fit: BoxFit.fill,
          errorBuilder: (context, error, stackTrace) {
            return SvgPicture.asset(Assets.profile);
          },
        ),
      ),
      title: Text(name),
      subtitle: StarRating(rating: rate),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: () {
              // handle chat action
            },
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xff199800).withOpacity(0.1),
              ),
              child: SvgPicture.asset(Assets.chat),
            ),
          ),
          10.horizontalSpace,
          GestureDetector(
            onTap: () {
              // handle call action
            },
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.lightBlue,
              ),
              child: SvgPicture.asset(Assets.call),
            ),
          ),
        ],
      ),
    );
  }
}
