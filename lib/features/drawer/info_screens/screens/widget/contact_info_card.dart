import 'package:delivery/core/utils/app_colors.dart';
import 'package:delivery/core/utils/app_styles.dart';
import 'package:delivery/core/utils/assets.dart';
import 'package:delivery/features/home/view/widget/url_luncher.dart';
import 'package:delivery/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

 

class ContactInfoCard extends StatelessWidget {
  final String phoneNumber;
  final String email;
  final String supportLink;

  const ContactInfoCard({
    super.key,
    required this.phoneNumber,
    required this.email,
    required this.supportLink,
  });

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context);
    return Card(
      color: AppColors.whiteColor,
      shape: RoundedRectangleBorder(
        side: BorderSide(
          color: const Color(0x0ff00000).withOpacity(0.1),
        ),
        borderRadius: BorderRadius.circular(10.0),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle(locale.contacts),
            SizedBox(height: 15.h),
            GestureDetector(
              onTap: (){
                makePhoneCallWidget(phoneNumber);
              },
              child: _buildContactRow(
                icon: Assets.phone,
                label: locale.phoneNumber,
                value: phoneNumber,
              ),
            ),
            SizedBox(height: 15.h),
            GestureDetector(
              onTap: (){
                launchGmail(email:email);
              },
              child: _buildContactRow(
                icon: Assets.email,
                label:locale.email,
                value: email,
              ),
            ),
            SizedBox(height: 15.h),
            _buildContactRow(
              icon:Assets.sendFast,
              label: locale.support,
              value: supportLink,
            ),
          ],
        ),
      ),
    );
  }
}

Widget _buildSectionTitle(String title) {
  return Text(
    title,
    style: AppStyles.font30w600.copyWith(
      fontSize: 16.sp,
      fontWeight: FontWeight.w500,
    ),
  );
}

Widget _buildContactRow({
  required String icon,
  required String label,
  required String value,
}) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.start,
    children: [
      _buildIconContainer(icon),
      SizedBox(width: 8.w),
      _buildContactInfo(label, value),
    ],
  );
}

Widget _buildIconContainer(String icon) {
  return Container(
    width: 40.w,
    height: 38.h,
    decoration: const BoxDecoration(
      shape: BoxShape.circle,
      color: Color(0xfff7f3f3),
    ),
    child: Padding(
      padding: const EdgeInsets.all(10),
      child: SvgPicture.asset(
          icon, color: AppColors.primaryColor),
    ),
  );
}


Widget _buildContactInfo(String label, String value) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style:AppStyles.font14w500.copyWith(
          color: AppColors.grey500,
        )
      ),
      SizedBox(height: 5.h),
      Text(
        value,
        style: AppStyles.font14w500,
      ),
    ],
  );
}
