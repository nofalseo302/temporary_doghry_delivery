import 'package:delivery/core/MainWidgets/dialogs/toast_dialogs.dart';
import 'package:delivery/core/MainWidgets/textField/text_field_builder.dart';
import 'package:delivery/core/utils/app_colors.dart';
import 'package:delivery/core/utils/app_styles.dart';
import 'package:delivery/features/drawer/wallet_feature/logic/cubit/balance_cubit/balance_cubit.dart';
import 'package:delivery/features/drawer/wallet_feature/logic/cubit/wallet_cubit/wallet_cubit.dart';
import 'package:delivery/features/drawer/wallet_feature/logic/repo/wallet_repo.dart';
import 'package:delivery/features/drawer/wallet_feature/view/widget/payment_web_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/MainWidgets/Button/app_button.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../../routes/app_pages.dart';
import '../../../../../routes/app_routes.dart';

class RechargeWalletBottomSheet extends StatelessWidget {
  const RechargeWalletBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context);
    final TextEditingController amountController = TextEditingController();

    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => WalletCubit(WalletRepo()),
        ),
        BlocProvider(
          create: (context) => BalanceCubit(WalletRepo()),
        ),
      ],
      child: BlocConsumer<WalletCubit, WalletState>(
        listener: (context, state) async {
          if (state is RechargeWalletFailure) {
            Dialogs.showFailedToast(message: state.errorMessage);
          }
          if (state is RechargeWalletSuccess) {
            amountController.clear();
            final paymentUrl = state.data?.toString() ?? '';
            if (paymentUrl.isNotEmpty && paymentUrl.startsWith('http')) {
              // Close bottom sheet first
              Navigator.of(context).pop();

              // Open payment URL in WebView
              final result = await Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => PaymentWebView(
                    initialUrl: paymentUrl,
                    successUrlPrefix: 'https://yourapp.com/payment/success',
                    failureUrlPrefix: 'https://yourapp.com/payment/fail',
                  ),
                ),
              );

              if (result != null && result is Map) {
                final status = result['status'];
                if (status == 'success') {
                  Dialogs.showSuccessToast(message: 'تم الدفع بنجاح');
                  AppRoutes.router.go(Routes.walletScreen);
                  await context
                      .read<WalletCubit>()
                      .getTransactions(page: 1, perPage: 20, refresh: true);
                  await context.read<BalanceCubit>().getBalance();
                } else if (status == 'failure') {
                  Dialogs.showFailedToast(message: 'فشل الدفع');
                } else if (status == 'cancelled') {
                  Dialogs.showFailedToast(message: 'تم إلغاء الدفع');
                }
              }
            } else {
              Dialogs.showFailedToast(message: 'رابط الدفع غير صحيح');
            }
          }
        },
        builder: (context, state) {
          final isLoading = state is RechargeWalletLoading;
          return SingleChildScrollView(
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
              decoration: BoxDecoration(
                color: AppColors.whiteColor,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20.r),
                  topRight: Radius.circular(20.r),
                ),
              ),
              child: isLoading
                  ? SizedBox(
                      height: 200.h,
                      width: double.infinity,
                      child: const Center(child: CircularProgressIndicator()))
                  : Column(
                      children: [
                        Stack(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Recharge your Wallet',
                                  style: AppStyles.font16w600,
                                ),
                              ],
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    Navigator.of(context).pop();
                                    amountController.clear();
                                  },
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: AppColors.textWhiteSubtitleColor
                                          .withOpacity(0.4),
                                      shape: BoxShape.circle,
                                    ),
                                    padding: EdgeInsets.all(5.sp),
                                    child: const Icon(Icons.close),
                                  ),
                                )
                              ],
                            ),
                          ],
                        ),
                        8.verticalSpace,
                        Text(
                          'Enter the amount you want to \ncharge your wallet with ',
                          textAlign: TextAlign.center,
                          style: AppStyles.font13w400
                              .copyWith(color: AppColors.black.withOpacity(.5)),
                        ),
                        8.verticalSpace,
                        Row(
                          children: [
                            Text('Amount',
                                style: AppStyles.font16w500
                                    .copyWith(color: AppColors.black500)),
                          ],
                        ),
                        TextFieldBuilder(
                          controller: amountController,
                          keyboardType: TextInputType.number,
                          title: locale.pleaseEnterTheAmount,
                          showTitle: false,
                        ),
                        20.verticalSpace,
                        Row(
                          children: [
                            Expanded(
                              child: AppButton.build(
                                  type: AppButtonType.outline,
                                  backgroundColor: AppColors.primaryColor,
                                  textColor: AppColors.primaryColor,
                                  text: locale.back,
                                  onPressed: () {
                                    context.pop();
                                  }),
                            ),
                            15.horizontalSpace,
                            Expanded(
                              child: AppButton.build(
                                  type: AppButtonType.filled,
                                  backgroundColor: AppColors.primaryColor,
                                  textColor: AppColors.white500,
                                  text: locale.apply,
                                  onPressed: () {
                                    final amountText =
                                        amountController.text.trim();
                                    if (amountText.isEmpty) {
                                      Dialogs.showFailedToast(
                                          message: locale.pleaseEnterTheAmount);
                                      return;
                                    }
                                    final amount = double.tryParse(amountText);
                                    if (amount == null || amount <= 0) {
                                      Dialogs.showFailedToast(
                                          message: 'pleaseEnterAValidAmount');
                                      return;
                                    }
                                    context.read<WalletCubit>().rechargeWallet(
                                        amount: amount.toString());
                                  }),
                            ),
                          ],
                        ),
                        SizedBox(height: 16.h),
                      ],
                    ),
            ),
          );
        },
      ),
    );
  }
}
