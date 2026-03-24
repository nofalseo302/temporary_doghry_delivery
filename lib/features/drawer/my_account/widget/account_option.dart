import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
 
import 'package:delivery/core/utils/app_colors.dart';

import '../../../../../../../core/utils/app_styles.dart';

class AccountOption extends StatelessWidget {
  final String title;
  final String icon;
  final VoidCallback? onTap;

  const AccountOption({
    super.key,
    required this.title,
    required this.icon,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.whiteColor,
            borderRadius: BorderRadius.circular(20.r),
            boxShadow: [
              BoxShadow(
                color: AppColors.blackColor.withOpacity(0.25),
                blurRadius: 11,
                spreadRadius: -5,
                offset: const Offset(0, 0),
              ),
            ],
          ),
          // padding: EdgeInsets.symmetric(horizontal: 5),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 20.w),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Image.asset(
                  icon,
                  fit: BoxFit.fill,
                  height: 30,
                ),
                12.horizontalSpace,
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: AppStyles.font16w600,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
