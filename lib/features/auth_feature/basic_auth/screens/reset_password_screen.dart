import 'package:delivery/core/MainWidgets/AppBar/custom_app_bar.dart';
import 'package:delivery/core/MainWidgets/Button/app_button.dart';
import 'package:delivery/core/MainWidgets/dialogs/toast_dialogs.dart';
import 'package:delivery/core/utils/app_colors.dart';
import 'package:delivery/core/utils/app_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/MainWidgets/textField/text_field_component.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../routes/app_routes.dart';
import '../logic/cubit/auth_cubit.dart';
import '../logic/cubit/auth_state.dart';

class ResetPasswordScreen extends StatelessWidget {
  final String phone;

  ResetPasswordScreen({
    super.key,
    required this.phone,
  });

  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context);

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(50.h),
        child: const CustomAppBar(title: '',),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              locale.newPassword,
              style: AppStyles.font24w700.copyWith(color: AppColors.primaryColor),
            ),
            16.verticalSpace,
            Text(
              locale.enterStrongPassword,
              style: AppStyles.font14w400.copyWith(color: AppColors.black200),
            ),
            16.verticalSpace,
            // FORM
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLabel(locale.password, context),
                  const SizedBox(height: 15),
                  TextFieldComponent(
                    hint: locale.enterNewPassword,
                    controller: _passwordController,
                    hasShowPasswordIcon: true,
                  ),
                  const SizedBox(height: 15),
                  _buildLabel(locale.confirmPassword, context),
                  const SizedBox(height: 15),
                  TextFieldComponent(
                    hint: locale.enterNewPassword,
                    controller: _confirmPasswordController,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return locale.passwordMustBeEntered;
                      }
                      if (value != _passwordController.text) {
                        return locale.passwordNotMatch;
                      }
                      return null;
                    },
                    hasShowPasswordIcon: true,
                  ),
                  const SizedBox(height: 40),

                  // Bloc Consumer for side effects + button
                  BlocConsumer<AuthCubit, AuthState>(
                    listener: (context, state) {
                      if (state is ResetPasswordFailure) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(state.errorMessage),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                      if (state is ResetPasswordSuccess) {
                        Dialogs.showSuccessToast(message: state.message ?? '');
                        context.go(Routes.login);
                      }
                    },
                    builder: (context, state) {
                      if (state is ResetPasswordLoading) {
                        return const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primaryColor,
                          ),
                        );
                      }
                      return AppButton.build(
                        type: AppButtonType.filled,
                        backgroundColor: AppColors.primaryColor,
                        textColor: AppColors.white500,
                        text: locale.save,
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            context.read<AuthCubit>().resetPassword(
                                  phone: phone,
                                  password: _passwordController.text,
                                  confirmPassword:
                                      _confirmPasswordController.text,
                                );
                          }
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text, BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.bodyLarge!.copyWith(
            color: Colors.black,
          ),
    );
  }
}
