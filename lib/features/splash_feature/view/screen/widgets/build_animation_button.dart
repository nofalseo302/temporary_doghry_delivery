import 'package:delivery/core/Utils/app_colors.dart';
import 'package:delivery/core/utils/app_styles.dart';
import 'package:delivery/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

Widget buildAnimatedButton(
  AppLocalizations locale,
  int currentIndex,
  List<String> images,
) {
  final totalSteps = images.length;
  final progressValue = (currentIndex + 1) / totalSteps;
  final isLast = currentIndex == totalSteps - 1;

  return TweenAnimationBuilder<double>(
    tween: Tween<double>(
      begin: currentIndex == 0 ? progressValue : (currentIndex / totalSteps),
      end: progressValue,
    ),
    duration: const Duration(milliseconds: 600),
    curve: Curves.easeOutCubic,
    builder: (context, value, child) {
      return Container(
        width: 90.w,
        height: 90.w,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryColor.withValues(alpha: 0.3),
              blurRadius: 25,
              spreadRadius: 3,
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Outer progress ring
            SizedBox(
              width: 90.w,
              height: 90.w,
              child: CircularProgressIndicator(
                value: isLast ? 1.0 : value,
                strokeWidth: 3.5,
                color: AppColors.primaryColor,
                backgroundColor: AppColors.primaryColor2,
              ),
            ),
            // Inner button
            Container(
              width: 74.w,
              height: 74.w,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.primaryColor,
                    AppColors.primaryColor.withValues(alpha: 0.9),
                  ],
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryColor.withValues(alpha: 0.5),
                    blurRadius: 4,
                    spreadRadius: 1,
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (child, animation) {
                  return ScaleTransition(
                    scale: animation,
                    child: FadeTransition(opacity: animation, child: child),
                  );
                },
                child: isLast
                    ? Text(
                        locale.go,
                        key: const ValueKey('go'),
                        textAlign: TextAlign.center,
                        style: AppStyles.font16w600.copyWith(
                          color: AppColors.whiteColor,
                          letterSpacing: 0.5,
                        ),
                      )
                    : Icon(
                        Icons.arrow_back,
                        key: const ValueKey('arrow'),
                        color: AppColors.whiteColor,
                        size: 32.r,
                      ),
              ),
            ),
          ],
        ),
      );
    },
  );
}
