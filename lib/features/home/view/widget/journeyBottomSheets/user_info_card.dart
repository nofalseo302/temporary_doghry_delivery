import 'package:delivery/core/utils/app_colors.dart';
import 'package:delivery/core/utils/app_styles.dart';
import 'package:delivery/core/utils/assets.dart';
import 'package:delivery/features/home/data/models/trip_assigned_model.dart';
import 'package:delivery/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:go_router/go_router.dart';

class TripCustomerInfoCard extends StatelessWidget {
  final TripAssignedModel trip;

  const TripCustomerInfoCard({
    super.key,
    required this.trip,
  });

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    final isArabic = lang == 'ar';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16).r,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12).r,
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.blackColor.withValues(alpha: 0.1),
            blurRadius: 10,
            spreadRadius: 0,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildActionButton(
                icon: Assets.call,
                backgroundColor: Colors.blue.shade100,
                iconColor: Colors.blue.shade700,
                onTap: () => _makePhoneCall(trip.phone),
              ),
              12.horizontalSpace,
              _buildActionButton(
                icon: Assets.chat,
                backgroundColor: Colors.green.shade100,
                iconColor: Colors.green.shade700,
                onTap: () => _openChat(context),
              ),
            ],
          ),
          16.horizontalSpace,
          Expanded(
            child: Column(
              crossAxisAlignment:
              isArabic ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  trip.name,
                  style: AppStyles.font18w600.copyWith(
                    color: AppColors.primaryColor,
                  ),
                  textAlign: isArabic ? TextAlign.right : TextAlign.left,
                ),
                4.verticalSpace,
                Text(
                  trip.pickupLocation.address,
                  style: AppStyles.font14w500.copyWith(
                    color: Colors.amber.shade700,
                  ),
                  textAlign: isArabic ? TextAlign.left : TextAlign.right,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          12.horizontalSpace,
          CircleAvatar(
            radius: 30.r,
            backgroundImage:
            trip.avatar.isNotEmpty ? NetworkImage(trip.avatar) : null,
            onBackgroundImageError: (_, __) {},
            child: trip.avatar.isEmpty
                ? SvgPicture.asset(
              Assets.user,
              fit: BoxFit.cover,
            )
                : null,
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required String icon,
    required Color backgroundColor,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44.w,
        height: 44.w,
        decoration: BoxDecoration(
          color: backgroundColor,
          shape: BoxShape.circle,
        ),
        child: Center(
          child: SvgPicture.asset(
            icon,
            width: 20.w,
            height: 20.w,
            colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
          ),
        ),
      ),
    );
  }

  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri phoneUri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(phoneUri)) {
      await launchUrl(phoneUri);
    }
  }

  void _openChat(BuildContext context) {
    context.push(
      Routes.chat,
      extra: {
        'tripId': trip.tripId,
        'chatRoomId': '',
        'customerName': trip.name,
        'customerImage': trip.avatar,
      },
    );
  }
}
