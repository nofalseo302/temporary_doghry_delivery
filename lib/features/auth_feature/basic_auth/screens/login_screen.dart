// ignore_for_file: prefer_const_constructors

import 'package:delivery/core/MainWidgets/AppBar/custom_app_bar.dart';
import 'package:delivery/core/MainWidgets/Button/app_button.dart';
import 'package:delivery/core/MainWidgets/dialogs/toast_dialogs.dart';
import 'package:delivery/core/helpers/hive_helper.dart';
import 'package:flutter/material.dart';
import 'package:delivery/core/utils/app_colors.dart';
import 'package:delivery/core/MainWidgets/textField/text_field_builder.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/app_styles.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../routes/app_routes.dart';
import '../logic/cubit/auth_cubit.dart';
import '../logic/cubit/auth_state.dart';
import '../logic/models/driver_status_model.dart';

class LoginScreen extends StatelessWidget {
  LoginScreen({super.key});

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
  }


  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context);

    return Scaffold(
      appBar: PreferredSize(
          preferredSize: Size.fromHeight(70), child: CustomAppBar(title: '')),
      body: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                24.verticalSpace,
                Text(
                  locale.login,
                  style: AppStyles.font24w700
                      .copyWith(color: AppColors.primaryColor),
                ),
                16.verticalSpace,
                Text(
                  locale.loginSubTitle,
                  style: AppStyles.font16w400.copyWith(
                    color: AppColors.black200,
                  ),
                ),
                const SizedBox(height: 32),
                TextFieldBuilder(
                  title: locale.phoneNumber,
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  // isPhone: true,
                ),
                TextFieldBuilder(
                  title: locale.password,
                  isPassword: true,
                  controller: _passwordController,
                ),
                16.verticalSpace,
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: GestureDetector(
                    onTap: () {
                      context.push(Routes.forgetPassword);
                    },
                    child: Text(
                      locale.forgotPassword,
                      style: AppStyles.font12w700.copyWith(
                        color: AppColors.primaryColor2,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                BlocListener<AuthCubit, AuthState>(
                  listener: (context, state) {
                    if (state is LoginSuccess) {
                      context.go(Routes.bottomBar);
                      Dialogs.showSuccessToast(message: state.message ?? '');
                    } else if (state is LoginFailure) {
                      if (state.driverStatus != null) {
                        HiveHelper.saveDriverID(
                            state.driverStatus?.driverId ?? '');
                        HiveHelper.savePhone(state.driverStatus?.phone ?? '');
                      } else if (state.statusCode == 203) {
                        Dialogs.showFailedToast(message: state.errorMessage);
                        context
                            .read<AuthCubit>()
                            .resendOtp(phone: _phoneController.text);
                        context.push(Routes.verifyOtp, extra: {
                          'isForgetPassword': false,
                          'phone': _phoneController.text,
                        });
                      } else {
                        Dialogs.showFailedToast(message: state.errorMessage);
                      }
                    }
                  },
                  child: BlocBuilder<AuthCubit, AuthState>(
                    builder: (context, state) {
                      if (state is LoginLoading) {
                        return const Center(
                          child: CircularProgressIndicator(
                              color: AppColors.primaryColor),
                        );
                      }

                      return SizedBox(
                        child: AppButton.build(
                          textColor: AppColors.white500,
                          backgroundColor: AppColors.primaryColor,
                          type: AppButtonType.filled,
                          text: locale.login,
                          onPressed: () {
                            if (_phoneController.text.isNotEmpty &&
                                _formKey.currentState!.validate()) {
                              final phone = _phoneController.text.trim();
                              final password = _passwordController.text.trim();
                              context.read<AuthCubit>().login(
                                    phone: phone,
                                    password: password,
                                  );
                            } else {
                              Dialogs.showFailedToast(
                                  message: locale.completeYourData);
                            }
                          },
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
