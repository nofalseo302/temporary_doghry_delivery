import 'package:delivery/core/MainWidgets/AppBar/custom_app_bar.dart';
import 'package:delivery/core/MainWidgets/Button/app_button.dart';
import 'package:delivery/core/MainWidgets/dialogs/toast_dialogs.dart';
import 'package:delivery/core/MainWidgets/textField/text_field_component.dart';
import 'package:delivery/core/utils/app_colors.dart';
import 'package:delivery/core/utils/app_styles.dart';
import 'package:delivery/core/utils/assets.dart';
import 'package:delivery/features/drawer/wallet_feature/logic/cubit/balance_cubit/balance_cubit.dart';
import 'package:delivery/features/drawer/wallet_feature/logic/cubit/wallet_cubit/wallet_cubit.dart';
import 'package:delivery/features/drawer/wallet_feature/view/widget/payment_web_view.dart';
import 'package:delivery/features/drawer/wallet_feature/view/widget/wallet_top_part_widget.dart';
import 'package:delivery/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

class RechargeWalletScreen extends StatefulWidget {
  const RechargeWalletScreen({super.key});

  @override
  State<RechargeWalletScreen> createState() => _RechargeWalletScreenState();
}

class _RechargeWalletScreenState extends State<RechargeWalletScreen> {
  final List<int> rechargeAmounts = const [100, 200, 300, 500];
  final TextEditingController _customAmountController = TextEditingController();

  double? selectedAmount;

  @override
  void initState() {
    super.initState();
    // Fetch balance once on init, not in build
    context.read<BalanceCubit>().getBalance();

    // Deselect grid if user starts typing a custom amount
    _customAmountController.addListener(() {
      if (_customAmountController.text.isNotEmpty && selectedAmount != null) {
        setState(() => selectedAmount = null);
      }
    });
  }

  @override
  void dispose() {
    _customAmountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(70.h),
        child: CustomAppBar(title: locale.recharageWallet,elevation: 1),
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.all(20.r),
        child: BlocConsumer<WalletCubit, WalletState>(
          listener: (context, state) {
            if (state is RechargeWalletSuccess) {
              final paymentUrl = state.data;
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PaymentWebView(
                    initialUrl: paymentUrl,
                    successUrlPrefix: 'https://yourapp.com/payment/success',
                    failureUrlPrefix: 'https://yourapp.com/payment/fail',
                  ),
                ),
              ).then((result) {
                // Handle payment result
                if (result != null && result is Map) {
                  final status = result['status'];
                  if (status == 'success') {
                    Dialogs.showSuccessToast(message: locale.rechargeSuccess);
                    // Refresh balance
                    context.pop();
                    context.read<BalanceCubit>().getBalance();
                    // Go back to wallet screen
                  } else if (status == 'failure') {
                    Dialogs.showFailedToast(message: locale.rechargeFailed);

                  } else if (status == 'cancelled') {
                   Dialogs.showFailedToast(message: locale.paymentCancelled);
                  }
                }
              });
            } else if (state is RechargeWalletFailure) {
              Dialogs.showFailedToast(message: state.errorMessage);
            }
          },
          builder: (context, state) {
            if (state is RechargeWalletLoading) {
              return const SizedBox(
                height: 50,
                child: Center(child: CircularProgressIndicator(color: AppColors.primaryColor)),
              );
            }
            return AppButton.build(
              type: AppButtonType.filled,
              text: locale.confirmCharge,
              backgroundColor: AppColors.primaryColor,
              textColor: AppColors.whiteColor,
              onPressed: () {
                final amountToPay = selectedAmount ?? double.tryParse(_customAmountController.text) ?? 0;
                if (amountToPay > 0) {
                  context.read<WalletCubit>().rechargeWallet(amount: amountToPay.toString());
                }
              },
            );
          },
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const WalletTopPartWidget(isFromWalletScreen: false),
                  24.verticalSpace,
                  Text(locale.selectAmountToRecharge, style: AppStyles.font16w500),
                  12.verticalSpace,
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12.h,
                      crossAxisSpacing: 12.w,
                      childAspectRatio: 2.5,
                    ),
                    itemCount: rechargeAmounts.length,
                    itemBuilder: (context, index) {
                      final amount = rechargeAmounts[index].toDouble();
                      bool isSelected = selectedAmount == amount;
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedAmount = amount;
                            _customAmountController.clear(); // Clear text if grid is picked
                          });
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: isSelected ? AppColors.primaryColor : Colors.white,
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(color: isSelected ? AppColors.primaryColor : AppColors.lightGray),
                          ),
                          alignment: Alignment.center,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '${amount.toInt()} ',
                                style: AppStyles.font14w400.copyWith(
                                  fontSize: 24.sp, // Reduced size to fit better
                                  color: isSelected ? Colors.white : AppColors.primaryColor,
                                ),
                              ),
                              Text(
                                locale.egp,
                                style: AppStyles.font12w400.copyWith(
                                  color: isSelected ? Colors.white70 : AppColors.primaryColor2,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  24.verticalSpace,
                  Text(locale.otherAmount, style: AppStyles.font16w500),
                  12.verticalSpace,
                  TextFieldComponent(
                    controller: _customAmountController,
                    keyboardType: TextInputType.number,
                    hint: locale.otherAmount,
                    prefixIcon: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: SvgPicture.asset(Assets.anotherAmount, color: AppColors.lightGray, height: 20, width: 20),
                    ),
                    // ... rest of your styling
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}