import 'package:delivery/core/MainWidgets/AppBar/custom_app_bar.dart';
import 'package:delivery/core/MainWidgets/Button/app_button.dart';
import 'package:delivery/core/MainWidgets/dialogs/toast_dialogs.dart';
import 'package:delivery/core/MainWidgets/textField/text_field_component.dart';
import 'package:delivery/core/utils/app_colors.dart';
import 'package:delivery/features/drawer/my_account/logic/cubit/my_account_cubit.dart';
import 'package:delivery/l10n/app_localizations.dart';
import 'package:delivery/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class EditPasswordScreen extends StatelessWidget {
  const EditPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final locale = AppLocalizations.of(context);
    final TextEditingController currentPassword = TextEditingController();
    final TextEditingController newPassword = TextEditingController();
    final TextEditingController confirmNewPassword = TextEditingController();

    return Scaffold(
      backgroundColor: AppColors.whiteColor,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(70.h),
        child: CustomAppBar(
            title: locale.changePassword, hasBackButton: true),
      ),
      body: SingleChildScrollView(
        child: Form(
          key: formKey,
          child: Column(
            children: [
              Container(
                height: 8.h,
                color: AppColors.lightGray,
              ),

              Padding(
                padding: const EdgeInsets.all(20).r,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(locale.currentPassword,
                        style: Theme.of(context).textTheme.bodyLarge),
                    15.verticalSpace,
                    TextFieldComponent(
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return locale.currentPassword;
                        }
                        return null;
                      },
                      controller: currentPassword,
                      borderColor: Colors.grey.withValues(alpha: 0.4),
                      hint: locale.enterCurrentPassword,
                      hasShowPasswordIcon: true,
                    ),
                    15.verticalSpace,
                    Text(locale.newPassword,
                        style: Theme.of(context).textTheme.bodyLarge),
                    15.verticalSpace,
                    TextFieldComponent(
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return locale.newPassword;
                        }
                        return null;
                      },
                      controller: newPassword,
                      borderColor: Colors.grey.withValues(alpha: 0.4),
                      hint: locale.enterNewPassword,
                      hasShowPasswordIcon: true,
                    ),
                    15.verticalSpace,
                    Text(locale.confirmPassword,
                        style: Theme.of(context)
                            .textTheme
                            .bodyLarge!
                            .copyWith(color: Colors.black)),
                    15.verticalSpace,
                    TextFieldComponent(
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return locale.confirmPassword;
                        }
                        return null;
                      },
                      controller: confirmNewPassword,
                      borderColor: Colors.grey.withValues(alpha: 0.4),
                      hint: locale.confirmPassword,
                      hasShowPasswordIcon: true,
                    ),
                    40.verticalSpace,
                    BlocConsumer<MyAccountCubit, MyAccountState>(
                      listener: (context, state) {
                        if (state is ChangePasswordFailure) {
                          Dialogs.showFailedToast(message: state.errorMessage);
                        }
                        if (state is ChangePasswordSuccess) {
                          Dialogs.showSuccessToast(message: state.message!);
                          // Use post frame callback to avoid setState during build
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            context.pushReplacement(Routes.account);
                          });
                        }
                      },
                      builder: (context, state) {
                        if (state is ChangePasswordLoading) {
                          return const Center(
                              child: CircularProgressIndicator(
                            color: AppColors.primaryColor,
                          ));
                        }
                        return AppButton.build(
                            type: AppButtonType.filled,
                            backgroundColor: AppColors.primaryColor,
                            textColor: AppColors.white500,
                            text: locale.confirm,
                            onPressed: () {
                              if (formKey.currentState!.validate()) {
                                final currentPass = currentPassword.text.trim();
                                final newPass = newPassword.text.trim();
                                final confirmNewPass =
                                    confirmNewPassword.text.trim();

                                context.read<MyAccountCubit>().changePassword(
                                    currentPassword: currentPass,
                                    newPassword: newPass,
                                    confirmPassword: confirmNewPass);
                              }
                            });
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
