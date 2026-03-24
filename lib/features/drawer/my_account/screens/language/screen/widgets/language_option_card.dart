import 'package:delivery/core/utils/app_colors.dart';
import 'package:delivery/core/utils/app_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

class LanguageOptionCard extends StatelessWidget {
  const LanguageOptionCard({
    super.key,
    required this.language,
    required this.flag,
    required this.isSelected,
    required this.onTap,
  });

  final String language;
  final String flag;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white500,
          borderRadius: BorderRadius.circular(14).r,
          border: Border.all(
            color: isSelected
                ? AppColors.blue500
                : AppColors.black.withValues(alpha: 0.1),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.black.withValues(alpha: 0.25),
              blurRadius: 3,
              spreadRadius: 0,
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 17).r,
          child: Column(
            children: [
              SvgPicture.asset(flag),
              6.verticalSpace,
              Text(
                language,
                style: AppStyles.font22w600.copyWith(color: AppColors.black500),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
