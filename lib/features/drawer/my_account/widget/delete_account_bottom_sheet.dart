import 'package:delivery/core/MainWidgets/Button/app_button.dart';
import 'package:delivery/core/utils/app_styles.dart';
import 'package:delivery/core/utils/assets.dart';
import 'package:delivery/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:delivery/core/utils/app_colors.dart';
import 'package:go_router/go_router.dart';

import 'confirm_delete_account.dart';

class DeleteAccountBottomSheet extends StatelessWidget {
  const DeleteAccountBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.r),
          topRight: Radius.circular(20.r),
        ),
      ),
      padding: const EdgeInsets.all(20.0).r,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: () => context.pop(),
                child: const CircleAvatar(
                  backgroundColor: AppColors.bgGrey,
                  radius: 25,
                  child: Center(child: Icon(Icons.close)),
                ),
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(Assets.deleteAccountt),
            ],
          ),
          Text(
            locale.deleteAccount,
            style: AppStyles.font24w700,
          ),
          Text(
            locale.areYouSureWantToDeleteAccount,
            style: AppStyles.font20w400.copyWith(
              color: AppColors.black300,
            ),
          ),
          20.verticalSpace,
          Row(
            children: [
              Expanded(
                child: AppButton.build(
                  type: AppButtonType.filled,
                  text: locale.deleteAccount,
                  backgroundColor: AppColors.red,
                  textColor: AppColors.white500,
                  onPressed: () {
                    final mediaQuery = MediaQuery.of(context);
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (_) => Padding(
                        padding: EdgeInsets.only(
                          bottom: mediaQuery.viewInsets.bottom,
                        ),
                        child: const ConfirmPasswordBottomSheet(),
                      ),
                    );
                  },
                ),
              ),
              10.horizontalSpace,
              Expanded(
                child: AppButton.build(
                  type: AppButtonType.outline,
                  text: locale.back,
                  backgroundColor: AppColors.lightGray,
                  textColor: AppColors.redColor,
                  onPressed: () => context.pop(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
