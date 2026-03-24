import 'package:delivery/core/MainWidgets/Button/custom_back_button.dart';
import 'package:delivery/core/utils/app_styles.dart';
import 'package:flutter/material.dart';
import 'package:delivery/core/utils/app_colors.dart';

class CustomAppBar extends StatelessWidget {
  final String title;
  final bool hasBackButton;
  final double? elevation;
  final List<Widget>? actions;

  const CustomAppBar(
      {super.key,
      required this.title,
      this.hasBackButton = true,
      this.elevation,
      this.actions});

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    final isArabic = lang == 'ar';
    return Directionality(
      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: AppBar(
        backgroundColor: AppColors.whiteColor,
        leading: hasBackButton ? const CustomBackButton() : null,
        leadingWidth: 80,
        toolbarHeight: 60,
        title: Text(
          title,
          style: AppStyles.font24w700,
        ),
        centerTitle: true,
        actions: actions,

        elevation: elevation ?? 0,
        // Use provided elevation or default to 5
        shadowColor: AppColors.grey
            .withValues(alpha: 0.2), // Optional: customize shadow color
      ),
    );
  }
}
