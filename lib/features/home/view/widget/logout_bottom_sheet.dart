import 'package:delivery/core/MainWidgets/Button/app_button.dart';
import 'package:delivery/core/MainWidgets/dialogs/toast_dialogs.dart';
import 'package:delivery/core/utils/app_styles.dart';
import 'package:delivery/core/utils/assets.dart';
import 'package:delivery/features/drawer/my_account/logic/repo/my_account_repo.dart';
import 'package:delivery/l10n/app_localizations.dart';
import 'package:delivery/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:delivery/core/utils/app_colors.dart';
import 'package:go_router/go_router.dart';

import '../../../drawer/my_account/logic/cubit/my_account_cubit.dart';

class LogoutBottomSheet extends StatelessWidget {
  const LogoutBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context);

    return BlocProvider(
      create: (context) => MyAccountCubit(MyAccountRepo()),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.whiteColor,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20.r),
            topRight: Radius.circular(20.r),
          ),
        ),
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                GestureDetector(
                  onTap: () => context.pop(),
                  child: const CircleAvatar(
                    backgroundColor: AppColors.bgGrey,
                    radius: 25,
                    child: Center(child: Icon(Icons.close)),
                  ),
                ),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(Assets.logoutt),
              ],
            ),
            Text(
              locale.logout,
              style: AppStyles.font24w700,
            ),
            Text(
              locale.areYouSureWantToLogout,
              style: AppStyles.font20w400.copyWith(
                color: AppColors.black300,

              ),
            ),
            20.verticalSpace,
            Row(
              children: [
                Expanded(
                  child:             BlocConsumer<MyAccountCubit, MyAccountState>(
                    listener: (context, state) {
                      if (state is LogoutSuccess) {
                        Dialogs.showSuccessToast(message: state.message ?? '');
                        context.go(Routes.login);
                      }
                      if (state is LogoutFailure) {
                        Dialogs.showFailedToast(message: state.errorMessage);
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
                        text: locale.logout,
                        backgroundColor: AppColors.red,
                        textColor: AppColors.white500,
                        onPressed: () =>  context.read<MyAccountCubit>().logout(),

    );                   }
                  ),

                ),
                10.horizontalSpace,
                Expanded(
                  child: AppButton.build(
                    type: AppButtonType.outline,
                    text: locale.back,
                    backgroundColor: AppColors.lightGray,
                    textColor: AppColors.redColor,
                    onPressed: () => context.pop(),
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
