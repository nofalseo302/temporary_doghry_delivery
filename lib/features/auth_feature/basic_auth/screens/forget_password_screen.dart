// ignore_for_file: prefer_const_literals_to_create_immutables, prefer_const_constructors
import 'package:delivery/core/MainWidgets/AppBar/custom_app_bar.dart';
import 'package:delivery/core/MainWidgets/Button/app_button.dart';
import 'package:delivery/core/MainWidgets/dialogs/toast_dialogs.dart';
import 'package:delivery/core/utils/app_colors.dart';
import 'package:delivery/core/utils/app_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/MainWidgets/textField/text_field_builder.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../routes/app_routes.dart';
import '../logic/cubit/auth_cubit.dart';
import '../logic/cubit/auth_state.dart';

class ForgetPasswordScreen extends StatelessWidget {
  ForgetPasswordScreen({super.key});

  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _countryController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _phoneController.dispose();
    _countryController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context);

    return Form(
      key: _formKey,
      child: Scaffold(
        appBar: PreferredSize(
          preferredSize: Size.fromHeight(70),
          child: CustomAppBar(
            title: '',
          ),
        ),
        body: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              16.verticalSpace,
              Text(locale.passwordRecovery,
                  style:
                      AppStyles.font28w400.copyWith(color: AppColors.primaryColor)),
              16.verticalSpace,
              Text(locale.forgetPassword,
                  style:
                      AppStyles.font14w400.copyWith(color: AppColors.black200)),
             35.verticalSpace,
              TextFieldBuilder(
                title: locale.phoneNumber,
                controller: _phoneController,
                isPhone: true,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return locale.requiredField;
                  }
                  return null;
                },
              ),
              35.verticalSpace,
              BlocListener<AuthCubit, AuthState>(
                listener: (context, state) {
                  if (state is ResetPassOtpSuccess) {
                    Dialogs.showSuccessToast(message: state.message ?? '');
                    context.push(
                      Routes.verifyOtp,
                      extra: {
                        'isForgetPassword': true,
                        'phone': _phoneController.text,
                      },
                    );
                  } else if (state is ResetPassOtpFailure) {
                    Dialogs.showFailedToast(message: state.errorMessage);
                  }
                },
                child: BlocBuilder<AuthCubit, AuthState>(
                  builder: (context, state) {
                    if (state is ResetPassOtpLoading) {
                      return const Center(
                        child: CircularProgressIndicator(
                            color: AppColors.primaryColor),
                      );
                    } else if (state is ResetPassOtpFailure) {
                      Dialogs.showFailedToast(message: state.errorMessage);
                    }
                    return AppButton.build(
                      type: AppButtonType.filled,
                      backgroundColor: AppColors.primaryColor,
                      textColor: AppColors.white500,
                      text: locale.confirm,
                      onPressed: () {
                        if (_formKey.currentState!.validate()&& _phoneController.text.isNotEmpty) {
                          context.read<AuthCubit>().sendResetPassOtp(
                                phone: _phoneController.text,
                              );

                        } else {
                          Dialogs.showFailedToast(message: locale.requiredField);
                        }
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
