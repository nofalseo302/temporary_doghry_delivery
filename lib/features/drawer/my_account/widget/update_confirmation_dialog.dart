import 'package:delivery/core/utils/app_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:delivery/core/utils/app_colors.dart';
import 'package:delivery/l10n/app_localizations.dart';

class UpdateConfirmationDialog extends StatelessWidget {
  final VoidCallback onConfirmed;

  const UpdateConfirmationDialog({
    super.key,
    required this.onConfirmed,
  });

  static Future<bool?> show(BuildContext context,
      {required VoidCallback onConfirmed}) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => UpdateConfirmationDialog(onConfirmed: onConfirmed),
    );
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context);
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: 20.r),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.whiteColor,
          borderRadius: BorderRadius.circular(16).r,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Title
            Padding(
              padding: EdgeInsets.fromLTRB(20.r, 24.r, 20.r, 16.r),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8).r,
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Icon(
                      Icons.info_outline,
                      color: Colors.orange.shade700,
                      size: 24.r,
                    ),
                  ),
                  12.horizontalSpace,
                  Expanded(
                    child: Text(
                      locale.confirmUpdate,
                      style: AppStyles.font20w600.copyWith(
                        color: AppColors.black500,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Content
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.r),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    locale.areYouSureToSaveChanges,
                    style: AppStyles.font16w600.copyWith(
                      color: AppColors.black500,
                    ),
                  ),
                  16.verticalSpace,
                  Container(
                    padding: const EdgeInsets.all(12).r,
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(8.r),
                      border: Border.all(color: Colors.orange.shade200),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.warning_amber_rounded,
                          color: Colors.orange.shade700,
                          size: 20.r,
                        ),
                        10.horizontalSpace,
                        Expanded(
                          child: Text(
                            locale.accountWillBeSentForReview,
                            style: AppStyles.font14w600.copyWith(
                              color: AppColors.primaryColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            24.verticalSpace,

            // Buttons
            Divider(height: 1.r, color: AppColors.grey300),
            Row(
              children: [
                // Cancel button
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 16.r),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.only(
                          bottomLeft: Radius.circular(16.r),
                        ),
                      ),
                    ),
                    child: Text(
                      locale.cancel,
                      style: AppStyles.font16w600.copyWith(
                        color: AppColors.grey500,
                      ),
                    ),
                  ),
                ),
                VerticalDivider(width: 1, color: Colors.grey.shade200),
                // Confirm button
                Expanded(
                  child: TextButton(
                    onPressed: () {
                      Navigator.of(context).pop(true);
                      onConfirmed();
                    },
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 16.r),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.only(
                          bottomRight: Radius.circular(16.r),
                        ),
                      ),
                    ),
                    child: Text(
                      locale.confirm,
                      style: AppStyles.font16w600.copyWith(
                        color: AppColors.primaryColor,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
