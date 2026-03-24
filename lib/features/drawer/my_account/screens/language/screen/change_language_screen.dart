import 'package:delivery/core/MainWidgets/AppBar/custom_app_bar.dart';
import 'package:delivery/core/MainWidgets/Button/app_button.dart';
import 'package:delivery/core/MainWidgets/dialogs/toast_dialogs.dart';
import 'package:delivery/core/helpers/hive_helper.dart';
import 'package:delivery/core/utils/app_colors.dart';
import 'package:delivery/core/utils/app_styles.dart';
import 'package:delivery/core/utils/assets.dart';
import 'package:delivery/features/drawer/my_account/screens/language/screen/widgets/language_option_card.dart';
import 'package:delivery/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../../../../routes/app_routes.dart';
import '../cubit/language_cubit.dart';

class ChangeLanguageScreen extends StatefulWidget {
  final bool isFromOnboarding;
  const ChangeLanguageScreen({
    super.key,
    required this.isFromOnboarding,
  });

  @override
  State<ChangeLanguageScreen> createState() => _ChangeLanguageScreenState();
}

class _ChangeLanguageScreenState extends State<ChangeLanguageScreen> {
  late String selectedLanguage;

  @override
  void initState() {
    super.initState();
    final savedLangCode = HiveHelper.getLanguage();
    selectedLanguage = savedLangCode == 'en' ? "English" : "Arabic";
  }

  @override
  Widget build(BuildContext context) {
    final local = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColors.white500,
      appBar: PreferredSize(
          preferredSize: Size.fromHeight(70.h),
          child: CustomAppBar(title: local.changeLanguage)),
      body: Column(
        children: [
          Container(
            height: 8.h,
            color: AppColors.lightGray,
          ),

          Expanded(
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 24).r,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Section title
                  Text(
                    local.changeLanguage,
                    style: AppStyles.font18w600,
                  ),
                  16.verticalSpace,

                  // Language options
                  Row(
                    children: [
                      Expanded(
                        child: LanguageOptionCard(
                          isSelected: selectedLanguage == "Arabic",
                          onTap: () {
                            setState(() {
                              selectedLanguage = "Arabic";
                            });
                          },
                          language: "عربي",
                          flag: Assets.arabic,
                        ),
                      ),
                      16.horizontalSpace,
                      Expanded(
                        child: LanguageOptionCard(
                          isSelected: selectedLanguage == "English",
                          onTap: () {
                            setState(() {
                              selectedLanguage = "English";
                            });
                          },
                          language: "English",
                          flag: Assets.english,
                        ),
                      ),
                    ],
                  ),

                  const Spacer(),

                  // Save button
                  AppButton.build(
                    type: AppButtonType.filled,
                    text: local.save,
                    textColor: AppColors.white500,
                    backgroundColor: AppColors.primaryColor,
                    onPressed: () {
                      final langCode =
                          selectedLanguage == "Arabic" ? 'ar' : 'en';
                      final cubit = context.read<LanguageCubit>();

                      Dialogs.showSuccessToast(
                          message: selectedLanguage == "Arabic"
                              ? "تم حفظ اللغة بنجاح"
                              : "Language saved successfully");

                      if (widget.isFromOnboarding) {
                        context.go(Routes.login);
                        cubit.changeLanguage(langCode);
                      } else {
                        // Pop the screen first to avoid Navigator locked during dispose error
                        context.pop();
                        // Schedule the language change for the next frame
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          cubit.changeLanguage(langCode);
                        });
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
