import 'package:delivery/core/utils/app_styles.dart';
import 'package:flutter/material.dart';
import 'package:delivery/core/utils/app_colors.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class TitleSubtitleWidget extends StatelessWidget {
  final String tit, sub;

  const TitleSubtitleWidget({super.key, required this.tit, required this.sub});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          tit,
          style: AppStyles.font13w400.copyWith(
            color: AppColors.black.withOpacity(.5),
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          sub,
          overflow: TextOverflow.ellipsis,
          style: AppStyles.font16w600.copyWith(
            color: AppColors.black,
          ),
        ),
      ],
    );
  }
}
