// ignore_for_file: prefer_const_constructors

import 'dart:async';
import 'package:delivery/core/MainWidgets/AppBar/custom_app_bar.dart';
import 'package:delivery/core/MainWidgets/dialogs/toast_dialogs.dart';
import 'package:delivery/core/helpers/hive_helper.dart';
import 'package:delivery/core/utils/app_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import 'package:pin_code_fields/pin_code_fields.dart';

import '../../../../core/MainWidgets/Button/app_button.dart';
import '../../../../core/Utils/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../routes/app_routes.dart';
import '../logic/cubit/auth_cubit.dart';
import '../logic/cubit/auth_state.dart';

class VerifyOtpScreen extends StatefulWidget {
  final bool isForgetPassword;
  final String? phone;

  const VerifyOtpScreen({
    super.key,
    this.isForgetPassword = false,
    this.phone,
  });

  @override
  State<VerifyOtpScreen> createState() => _VerifyOtpScreenState();
}

class _VerifyOtpScreenState extends State<VerifyOtpScreen> {
  late TextEditingController _otpController;
  Timer? _timer;
  int _remainingSeconds = 60;
  bool _canResend = false;

  @override
  void initState() {
    super.initState();
    _otpController = TextEditingController();
    _startTimer();
  }

  @override
  void dispose() {
    _otpController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    setState(() {
      _remainingSeconds = 60;
      _canResend = false;
    });

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_remainingSeconds > 0) {
          _remainingSeconds--;
        } else {
          _canResend = true;
          timer.cancel();
        }
      });
    });
  }

  void _resendOtp() async {
    if (_canResend && widget.phone != null) {
      // Call the resend OTP method
      context.read<AuthCubit>().resendOtp(phone: widget.phone!);
      _startTimer();
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context);
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is ResendOtpSuccess) {
          Dialogs.showSuccessToast(message: state.message ?? '');
        } else if (state is ResendOtpFailure) {
          Dialogs.showFailedToast(message: state.errorMessage);
        }
      },
      child: Scaffold(
        appBar: PreferredSize(
            preferredSize: Size.fromHeight(60.sp),
            child: CustomAppBar(title: '',)),
        body: SingleChildScrollView(
          child: Form(
            // key: controller.formKey,
            child: Padding(
              padding: EdgeInsets.only(left: 20, right: 20, top: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                      widget.isForgetPassword
                          ? locale.passwordRecovery
                          : locale.confirmAccount,
                      style: AppStyles.font24w700
                          .copyWith(color: AppColors.black)),
                  16.verticalSpace,
                  RichText(
                    text: TextSpan(children: [
                      TextSpan(
                        text: locale.enterTheCodeThatWasSentTo,
                        style: AppStyles.font14w400
                            .copyWith(color: AppColors.black200),
                      ),
                      TextSpan(
                        text: ' ${widget.phone ?? locale.email}  ',
                        style: AppStyles.font14w400
                            .copyWith(color: AppColors.black),
                      ),
                      TextSpan(
                        text: widget.isForgetPassword
                            ? locale.accountRecovery
                            : locale.toConfirmYourAccount,
                        style: AppStyles.font14w400
                            .copyWith(color: AppColors.black.withOpacity(.5)),
                      )
                    ]),
                  ),
                  20.verticalSpace,
                  // Text(Get.arguments.toString()),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: PinCodeTextField(
                      appContext: context,
                      autoDisposeControllers: false,
                      controller: _otpController,
                      length: 6,
                      obscureText: false,
                      autoFocus: true,
                      animationType: AnimationType.scale,
                      animationDuration: const Duration(milliseconds: 300),
                      keyboardType: TextInputType.number,
                      enableActiveFill: true,
                      cursorHeight: 20,
                      errorTextSpace: 5,
                      autovalidateMode: AutovalidateMode.always,
                      textStyle: Theme.of(context).textTheme.headlineMedium,
                      pinTheme: PinTheme(
                        shape: PinCodeFieldShape.box,
                        borderRadius: BorderRadius.circular(10),
                        fieldHeight: 60,
                        fieldWidth: 50,

                        // Error
                        errorBorderColor: AppColors.redAlertColor,
                        errorBorderWidth: 1,
                        // Active
                        activeColor: AppColors.blackColor,
                        activeFillColor: Colors.white,
                        activeBorderWidth: 1,
                        // Selected
                        selectedColor: AppColors.primaryColor,
                        selectedFillColor: Colors.white,
                        // Inactive
                        inactiveFillColor: Colors.transparent,
                        inactiveColor: const Color(0xffE8ECF4),
                        inactiveBorderWidth: 1,
                      ),
                      onChanged: (String value) {
                        // Auto-validate when OTP is complete
                        if (value.length == 6) {
                          // Could add auto-submit logic here
                        }
                      },
                      beforeTextPaste: (text) {
                        return true;
                      },
                    ),
                  ),
                  20.verticalSpace,
                  BlocConsumer<AuthCubit, AuthState>(
                    listener: (context, state) {
                      if (state is VerifyOtpFailure) {
                        Dialogs.showFailedToast(message: state.errorMessage);
                      }
                      if (state is VerifyOtpSuccess) {
                        Dialogs.showSuccessToast(message: state.message ?? '');
                        _timer?.cancel();
                        if (!mounted) return;
                        if (widget.isForgetPassword) {
                          context.pushReplacement(
                            Routes.resetPassword,
                            extra: {'phone': widget.phone},
                          );
                        } else {
                          HiveHelper.savePhone('${widget.phone}');
                          context.pushReplacement(Routes.login);
                        }
                      }
                    },
                    builder: (context, state) {
                      if (state is VerifyOtpLoading) {
                        return const Center(
                          child: CircularProgressIndicator(
                              color: AppColors.primaryColor),
                        );
                      }

                      return AppButton.build(
                        type: AppButtonType.filled,
                        backgroundColor: AppColors.primaryColor,
                        textColor: AppColors.white500,
                        text: locale.send,
                        onPressed: () async {
                          if (_otpController.text.length == 6) {
                            context.read<AuthCubit>().verifyOtp(
                                  phone: widget.phone ?? '',
                                  otp: _otpController.text,
                                );
                            // if (widget.isForgetPassword) {
                            //   context.pushReplacement(
                            //     Routes.resetPassword,
                            //     extra: {'phone': widget.phone},
                            //   );
                            // } else {
                            //   HiveHelper.savePhone('${widget.phone}');
                            //   // context.pushReplacement(Routes.firstCompleteRegister);
                            // }
                          } else {
                            Dialogs.showFailedToast(
                                message: locale.enter_valid_otp);
                          }
                        },
                      );
                    },
                  ),
                  20.verticalSpace,
                  Center(
                    child: _canResend
                        ? GestureDetector(
                            onTap: _resendOtp,
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                color: AppColors.primaryColor,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                locale.resend,
                                style: AppStyles.font14w500.copyWith(
                                  color: AppColors.white700,
                                ),
                              ),
                            ),
                          )
                        : Text.rich(
                            TextSpan(
                              text: locale.resend,
                              style: AppStyles.font16w400,
                              children: [
                                TextSpan(
                                  text: ' ${formatSeconds(_remainingSeconds)}',
                                  style: AppStyles.font16w400
                                      .copyWith(color: AppColors.primaryColor2),
                                ),
                              ],
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String formatSeconds(int seconds) {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final remainingSeconds = (seconds % 60).toString().padLeft(2, '0');
    return '($minutes:$remainingSeconds)';
  }
}
