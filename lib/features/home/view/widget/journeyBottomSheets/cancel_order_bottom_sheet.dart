import 'package:delivery/core/MainWidgets/Button/rounded_button.dart';
import 'package:delivery/core/utils/app_styles.dart';
import 'package:delivery/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:delivery/core/utils/app_colors.dart';

class CancelOrderBottomSheet extends StatelessWidget {
  final String? cancelText;
  final VoidCallback onConfirmCancel;
  final VoidCallback onAbortCancel;

  const CancelOrderBottomSheet({
    super.key,
    this.cancelText,
    required this.onConfirmCancel,
    required this.onAbortCancel,
  });

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context);

    return Container(
      height: 230.h,
      width: 1.sw,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.r),
          topRight: Radius.circular(20.r),
        ),
        color: AppColors.whiteColor,
      ),
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                 locale.doYouWannaCancelTheJourney,style: AppStyles.font16w600,
              ),
              Container(
                decoration: const BoxDecoration(
                  color: AppColors.lightGray,
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  onPressed: onAbortCancel,
                  icon: const Icon(Icons.close),
                ),
              ),
            ],
          ),
          10.verticalSpace,
          RoundedButtonWidget(
            textColor: AppColors.whiteColor,
            backgroundColor: AppColors.redColor,
            text: locale.cancel,
            onPressed: onConfirmCancel,
          ),
          10.verticalSpace,
          RoundedButtonWidget(
            textColor: AppColors.black,
            backgroundColor: AppColors.white700,
            text: locale.no,
            onPressed: onAbortCancel,
          ),
        ],
      ),
    );
  }
}
