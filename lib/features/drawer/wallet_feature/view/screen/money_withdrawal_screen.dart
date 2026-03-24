import 'package:delivery/core/MainWidgets/AppBar/custom_app_bar.dart';
import 'package:delivery/core/MainWidgets/Button/app_button.dart';
import 'package:delivery/core/MainWidgets/dialogs/toast_dialogs.dart';
import 'package:delivery/core/MainWidgets/textField/text_field_component.dart';
import 'package:delivery/core/utils/app_colors.dart';
import 'package:delivery/core/utils/app_styles.dart';
import 'package:delivery/core/utils/assets.dart';
import 'package:delivery/features/drawer/wallet_feature/logic/cubit/balance_cubit/balance_cubit.dart';
import 'package:delivery/features/drawer/wallet_feature/logic/cubit/wallet_cubit/wallet_cubit.dart';
import 'package:delivery/features/drawer/wallet_feature/view/widget/wallet_top_part_widget.dart';
import 'package:delivery/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

class MoneyWithdrawalScreen extends StatefulWidget {
  const MoneyWithdrawalScreen({super.key});

  @override
  State<MoneyWithdrawalScreen> createState() => _MoneyWithdrawalScreenState();
}

class _MoneyWithdrawalScreenState extends State<MoneyWithdrawalScreen> {
  final List<int> rechargeAmounts = const [100, 200, 300, 500];
  final TextEditingController _customAmountController = TextEditingController();
  final TextEditingController _withdrawalPhoneController =
      TextEditingController();

  double? selectedAmount;
  String? selectedMethodId;

  @override
  void initState() {
    super.initState();
    context.read<BalanceCubit>().getBalance();
    context.read<WalletCubit>().getWithdrawalMethods();

    _customAmountController.addListener(() {
      if (_customAmountController.text.isNotEmpty && selectedAmount != null) {
        setState(() => selectedAmount = null);
      }
    });
  }

  @override
  void dispose() {
    _customAmountController.dispose();
    _withdrawalPhoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context)!;
    final balanceCubit = context.read<BalanceCubit>();

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(70.h),
        child: CustomAppBar(title: locale.withdraw, elevation: 1),
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.all(20.r),
        child: BlocConsumer<WalletCubit, WalletState>(
          listener: (context, state) {
            if (state is RequestWithdrawalSuccess) {
              Dialogs.showSuccessToast(message: state.message);
              context.pop();
            } else if (state is RequestWithdrawalFailure) {
              Dialogs.showFailedToast(message: state.errorMessage);
            }
          },
          builder: (context, state) {
            if (state is RequestWithdrawalLoading) {
              return const SizedBox(
                height: 50,
                child: Center(
                    child: CircularProgressIndicator(
                        color: AppColors.primaryColor)),
              );
            }
            return AppButton.build(
              type: AppButtonType.filled,
              text: locale.withdraw,
              backgroundColor: AppColors.primaryColor,
              textColor: AppColors.whiteColor,
              onPressed: () {
                final amountToPay = selectedAmount ??
                    double.tryParse(_customAmountController.text) ??
                    0;
                if (amountToPay > balanceCubit.balance) {
                  Dialogs.showFailedToast(
                      message: "الرصيد غير كافٍ لإتمام عملية السحب");
                  return;
                }
                if (amountToPay <= 0 ||
                    selectedMethodId == null ||
                    _withdrawalPhoneController.text.isEmpty) {
                  Dialogs.showFailedToast(
                      message: "برجاء استكمال كافة البيانات");
                  return;
                }

                context.read<WalletCubit>().requestWithdrawal(
                      amount: amountToPay.toString(),
                      withdrawalMethodId: selectedMethodId!,
                      phoneNumber: _withdrawalPhoneController.text,
                    );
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
                  Text(locale.selectAmountToWithdraw,
                      style: AppStyles.font16w500),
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
                        onTap: () => setState(() {
                          selectedAmount = amount;
                          _customAmountController.clear();
                        }),
                        child: Container(
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.primaryColor
                                : Colors.white,
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(
                                color: isSelected
                                    ? AppColors.primaryColor
                                    : AppColors.lightGray),
                          ),
                          alignment: Alignment.center,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '${amount.toInt()} ',
                                style: AppStyles.font14w400.copyWith(
                                  fontSize: 24.sp,
                                  color: isSelected
                                      ? Colors.white
                                      : AppColors.primaryColor,
                                ),
                              ),
                              Text(
                                locale.egp,
                                style: AppStyles.font12w400.copyWith(
                                    color: isSelected
                                        ? Colors.white70
                                        : AppColors.primaryColor2),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  16.verticalSpace,
                  TextFieldComponent(
                    controller: _customAmountController,
                    keyboardType: TextInputType.number,
                    hint: locale.otherAmount,
                    prefixIcon: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: SvgPicture.asset(Assets.anotherAmount,
                          color: AppColors.lightGray, height: 20, width: 20),
                    ),
                  ),
                  24.verticalSpace,
                  const Divider(color: AppColors.lightGray),
                  24.verticalSpace,
                  Text("طريقة السحب", style: AppStyles.font16w500),
                  12.verticalSpace,
                  BlocBuilder<WalletCubit, WalletState>(
                    buildWhen: (p, c) =>
                        c is GetWithdrawalMethodsSuccess ||
                        c is GetWithdrawalMethodsLoading ||
                        c is GetWithdrawalMethodsFailure,
                    builder: (context, state) {
                      if (state is GetWithdrawalMethodsLoading) {
                        return const Center(
                            child: CircularProgressIndicator(
                                color: AppColors.primaryColor));
                      } else if (state is GetWithdrawalMethodsSuccess) {
                        return ListView.builder(
                          itemCount: state.withdrawalMethods.length,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemBuilder: (context, index) {
                            final method = state.withdrawalMethods[index];
                            bool isSelected =
                                selectedMethodId == method.id.toString();

                            return GestureDetector(
                              onTap: () => setState(() =>
                                  selectedMethodId = method.id.toString()),
                              child: Container(
                                margin: EdgeInsets.only(bottom: 12.h),
                                padding: EdgeInsets.symmetric(
                                    horizontal: 16.w, vertical: 12.h),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.primaryColor.withOpacity(0.05)
                                      : Colors.white,
                                  borderRadius: BorderRadius.circular(16.r),
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColors.primaryColor
                                        : AppColors.lightGray.withOpacity(0.5),
                                    width: 1.5,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 20.r,
                                      height: 20.r,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: isSelected
                                              ? AppColors.primaryColor
                                              : AppColors.lightGray,
                                          width: 2,
                                        ),
                                      ),
                                      child: isSelected
                                          ? Center(
                                              child: Container(
                                                width: 10.r,
                                                height: 10.r,
                                                decoration: const BoxDecoration(
                                                  color: AppColors.primaryColor,
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                            )
                                          : null,
                                    ),
                                    16.horizontalSpace,
                                    Expanded(
                                      child: Text(
                                        method.title,
                                        style: AppStyles.font14w400.copyWith(
                                          fontWeight: isSelected
                                              ? FontWeight.w600
                                              : FontWeight.w400,
                                        ),
                                      ),
                                    ),
                                    12.horizontalSpace,
                                    Image.network(
                                      method.image,
                                      height: 30.h,
                                      width: 30.w,
                                      errorBuilder: (_, __, ___) => const Icon(
                                          Icons.account_balance_wallet,
                                          color: Colors.grey),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                  if (selectedMethodId != null) ...[
                    24.verticalSpace,
                    Text("رقم الهاتف للتحويل", style: AppStyles.font16w500),
                    12.verticalSpace,
                    TextFieldComponent(
                      controller: _withdrawalPhoneController,
                      keyboardType: TextInputType.phone,
                      hint: locale.phoneNumber,
                      prefixIcon: const Icon(Icons.phone_android,
                          color: AppColors.lightGray),
                    ),
                  ],
                  40.verticalSpace,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
