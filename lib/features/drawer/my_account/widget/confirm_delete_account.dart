import 'package:delivery/core/MainWidgets/Button/app_button.dart';
import 'package:delivery/core/MainWidgets/dialogs/toast_dialogs.dart';
import 'package:delivery/core/MainWidgets/textField/text_field_component.dart';
import 'package:delivery/core/utils/app_colors.dart';
import 'package:delivery/core/utils/app_styles.dart';
import 'package:delivery/features/drawer/my_account/logic/cubit/my_account_cubit.dart';
import 'package:delivery/features/drawer/my_account/logic/repo/my_account_repo.dart';
import 'package:delivery/l10n/app_localizations.dart';
import 'package:delivery/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class ConfirmPasswordBottomSheet extends StatefulWidget {
  const ConfirmPasswordBottomSheet({super.key});

  @override
  State<ConfirmPasswordBottomSheet> createState() =>
      _ConfirmPasswordBottomSheetState();
}

class _ConfirmPasswordBottomSheetState
    extends State<ConfirmPasswordBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  final _passwordCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context);

    return BlocProvider(
      create: (context) => MyAccountCubit(MyAccountRepo()),
      child: Form(
        key: _formKey,
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.whiteColor,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20.r),
              topRight: Radius.circular(20.r),
            ),
          ),
          padding: EdgeInsets.only(
            left: 20.w,
            right: 20.w,
            top: 20.h,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20.h,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [GestureDetector(
                  onTap: () => context.pop(),
                  child: const CircleAvatar(
                    backgroundColor: AppColors.bgGrey,
                    radius: 25,
                    child: Center(
                        child: Icon(Icons.close, color: AppColors.black500)),
                  ),
                ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        locale.enterPassword,
                        style: AppStyles.font24w700,
                      ),
                      Text(
                        locale.pleaseEnterPasswordToDeleteAccount,
                        textAlign: TextAlign.center,
                        style: AppStyles.font20w400.copyWith(
                          color: AppColors.black300,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              24.verticalSpace,
              TextFieldComponent(
                hasShowPasswordIcon: true,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return locale.passwordMustBeEntered;
                  }
                  return null;
                },
                hint: locale.password,
                controller: _passwordCtrl,
              ),
              24.verticalSpace,
              Row(
                children: [
                  Expanded(
                    child: BlocConsumer<MyAccountCubit, MyAccountState>(
                      listener: (context, state) {
                        if (state is LogoutFailure) {
                          Dialogs.showFailedToast(message: state.errorMessage);
                        }
                        if (state is LogoutSuccess) {
                          Dialogs.showSuccessToast(
                              message: state.message ??
                                  locale.accountDeletedSuccessfully);
                          context.go(Routes.login);
                        }
                      },
                      builder: (context, state) {
                        if (state is LogoutLoading) {
                          return const Center(
                            child: CircularProgressIndicator(
                              color: AppColors.primaryColor,
                            ),
                          );
                        }
                        return AppButton.build(
                          type: AppButtonType.filled,
                          text: locale.deleteAccount,
                          backgroundColor: AppColors.red,
                          textColor: AppColors.white500,
                          onPressed: () {
                            if (_formKey.currentState!.validate()) {
                              context.read<MyAccountCubit>().deleteAccount(
                                    password: _passwordCtrl.text,
                                  );
                            }
                          },
                        );
                      },
                    ),
                  ),
                  9.horizontalSpace,
                  Expanded(
                    child: AppButton.build(
                      type: AppButtonType.outline,
                      text: locale.back,
                      backgroundColor: AppColors.lightGray,
                      textColor: AppColors.red,
                      onPressed: () => context.pop(),
                    ),
                  )
                ],
              ),
              16.verticalSpace,
            ],
          ),
        ),
      ),
    );
  }
}
