import 'package:delivery/core/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomBackButton extends StatelessWidget {
  final VoidCallback? onTap;
  final bool? withBackground;

  const CustomBackButton({super.key, this.onTap,this.withBackground});

  @override
  Widget build(BuildContext context) {
    bool hasBackground = withBackground ?? true;
    return Align(
      child: GestureDetector(
        onTap: onTap ?? () => Navigator.pop(context),
        child: Container(
          width: 40.w,
          height: 40.w,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(11.r),
            color: hasBackground? AppColors.lightGray: Colors.transparent,
          ),
          padding: EdgeInsets.all(10.r),
          child: Icon(
            hasBackground? Icons.arrow_back_ios_new: Icons.arrow_back_ios,
            size: 16.sp,
          ),
        ),
      ),
    );
  }
}
