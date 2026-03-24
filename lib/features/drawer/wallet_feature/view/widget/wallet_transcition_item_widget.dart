import 'package:delivery/core/utils/app_styles.dart';
 import 'package:delivery/core/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class WalletTransactionsWidgetUI extends StatelessWidget {
  final String createdAt;
  final String message;
  final String rightIcon;
  final String value;
  final String operation;

  const WalletTransactionsWidgetUI({
    super.key,
    required this.createdAt,
    required this.message,
    required this.rightIcon,
    required this.value,
    required this.operation,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.only(
          start: 6, end: 20, top: 8, bottom: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          width: 2,
          color: AppColors.lightGray.withOpacity(.2),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsetsDirectional.all(8),
            decoration: BoxDecoration(
              color: AppColors.lightGreen.withOpacity(.07),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: SvgPicture.asset(rightIcon),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  createdAt,
                  style: AppStyles.font12w500.copyWith(
                    fontSize: 12,
                    color: AppColors.grey.withOpacity(.8),
                  ),
                ),
                Text(
                  message,
                  style: AppStyles.font12w500
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          Text(
            "$value",
            textDirection: TextDirection.ltr,
            style: AppStyles.font12w500.copyWith(
              color: operation == "minus"
                  ? AppColors.redColor
                  : AppColors.greenColor,
            ),
          ),
        ],
      ),
    );
  }
}
