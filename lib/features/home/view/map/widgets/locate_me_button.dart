import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:delivery/core/utils/assets.dart';

class LocateMeButton extends StatelessWidget {
  const LocateMeButton({super.key, required this.onPressed, this.loading = false});
  final VoidCallback onPressed;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44.h,
      width: 44.h,
      child: Material(
        color: Colors.white,
        shape: const CircleBorder(),
        elevation: 4,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: loading ? null : onPressed,
          child: Center(
            child: loading
                ? SizedBox(height: 18.h, width: 18.h, child: const CircularProgressIndicator(strokeWidth: 2))
                : SvgPicture.asset(Assets.location, height: 20.h, width: 20.h),
          ),
        ),
      ),
    );
  }
}


