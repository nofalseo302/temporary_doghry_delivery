import 'package:delivery/core/utils/app_colors.dart';
import 'package:delivery/core/utils/assets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../../home/view/widget/url_luncher.dart';

class SocialMediaCard extends StatelessWidget {
  final String instagram;
  final String facebook;
  final String telegram;
  final String twitter;

  const SocialMediaCard({
    super.key,
    required this.instagram,
    required this.facebook,
    required this.telegram,
    required this.twitter,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.whiteColor,
      shape: RoundedRectangleBorder(
        side: BorderSide(
          color: const Color(0xff000000).withOpacity(0.1),
        ),
        borderRadius: BorderRadius.circular(10.0),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildSocialMediaIcon(Assets.telegram, telegram),
            SizedBox(width: 25.w),
            _buildSocialMediaIcon(Assets.x, twitter),
            SizedBox(width: 25.w),
            _buildSocialMediaIcon(Assets.facebook, facebook),
            SizedBox(width: 25.w),
            _buildSocialMediaIcon(Assets.instagram, instagram),
          ],
        ),
      ),
    );
  }
  
  Widget _buildSocialMediaIcon(String image, String url) {
    return GestureDetector(
      onTap: () => urlLuncher(url),
      child: Container(
        width: 50.w,
        height: 50.h,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: const Color(0xFFECECEC),
        ),
        child: SvgPicture.asset(image),
      ),
    );
  }

}
