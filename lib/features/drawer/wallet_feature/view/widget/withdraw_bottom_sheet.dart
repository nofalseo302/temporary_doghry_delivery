import 'package:delivery/core/MainWidgets/dialogs/toast_dialogs.dart';
import 'package:delivery/core/MainWidgets/textField/text_field_builder.dart';
import 'package:delivery/core/utils/app_styles.dart';
import 'package:delivery/features/drawer/wallet_feature/logic/cubit/wallet_cubit/wallet_cubit.dart';
import 'package:delivery/features/drawer/wallet_feature/logic/repo/wallet_repo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:delivery/core/utils/app_colors.dart';

import '../../../../../core/MainWidgets/Button/app_button.dart';
import '../../../../../core/MainWidgets/DropDown/custom_drop_down.dart';
import '../../../../../l10n/app_localizations.dart';

class WithdrawBottomSheetUI extends StatefulWidget {
  const WithdrawBottomSheetUI({super.key});

  @override
  State<WithdrawBottomSheetUI> createState() => _WithdrawBottomSheetUIState();
}

class _WithdrawBottomSheetUIState extends State<WithdrawBottomSheetUI> {
  String? selectedPaymentMethodId;
  String? selectedPaymentMethodType;
  bool? isInstaPay = false;
  final TextEditingController amountController = TextEditingController();
  final TextEditingController phoneNumber = TextEditingController();
  final TextEditingController paymentAddress = TextEditingController();

  @override
  void initState() {
    super.initState();

    // Add listeners to clear the other field when typing
    phoneNumber.addListener(() {
      if (isInstaPay == true && phoneNumber.text.isNotEmpty) {
        if (paymentAddress.text.isNotEmpty) {
          paymentAddress.clear();
        }
      }
    });

    paymentAddress.addListener(() {
      if (isInstaPay == true && paymentAddress.text.isNotEmpty) {
        if (phoneNumber.text.isNotEmpty) {
          phoneNumber.clear();
        }
      }
    });
  }

  @override
  void dispose() {
    amountController.dispose();
    phoneNumber.dispose();
    paymentAddress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context);
    return BlocProvider(
      create: (context) => WalletCubit(WalletRepo())..getWithdrawalMethods(),
      child: SingleChildScrollView(
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
          decoration: BoxDecoration(
            color: AppColors.whiteColor,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20.r),
              topRight: Radius.circular(20.r),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Stack(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Money Withdrawal',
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
                          height: 50,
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
              12.verticalSpace,
              Text(
                'Enter the amount you want to\nwithdraw from your wallet',
                textAlign: TextAlign.center,
                style: AppStyles.font13w400.copyWith(
                  color: AppColors.black.withOpacity(.5)
                ),
              ),
              12.verticalSpace,
              // BlocBuilder<WalletCubit, WalletState>(
              //   builder: (context, state) {
              //     if (state is GetWithdrawalMethodsLoading) {
              //       return const Center(child: CircularProgressIndicator());
              //     } else if (state is GetWithdrawalMethodsFailure) {
              //       return Center(child: Text(state.errorMessage));
              //     } else if (state is GetWithdrawalMethodsSuccess) {
              //       if (state.withdrawalMethods.isEmpty) {
              //         return Center(
              //             child: ElevatedButton(
              //                 onPressed: () {}, child: Text(locale.add)));
              //       }
              //       final withdrawalMethods = state.withdrawalMethods;
              //
              //       // Set initial value if not set
              //       if (selectedPaymentMethodId == null &&
              //           withdrawalMethods.isNotEmpty) {
              //         selectedPaymentMethodId = withdrawalMethods.last.id;
              //         selectedPaymentMethodType = withdrawalMethods.last.type;
              //       }
              //
              //       return SizedBox(
              //         height: 60.h,
              //         child: CustomDropDownFormField(
              //           value: selectedPaymentMethodId,
              //           items: withdrawalMethods
              //               .map((method) => DropdownMenuItem(
              //                   value: method.id, child: Text(method.title)))
              //               .toList(),
              //           onChanged: (val) {
              //             setState(() {
              //               selectedPaymentMethodId = val;
              //               // Find the selected method to get its type
              //               final selectedMethod = withdrawalMethods.firstWhere(
              //                 (method) => method.id == val,
              //                 orElse: () => withdrawalMethods.first,
              //               );
              //               selectedPaymentMethodType = selectedMethod.type;
              //
              //               // Check if it's InstaPay
              //               isInstaPay = selectedPaymentMethodType!
              //                   .toLowerCase()
              //                   .contains('instapay');
              //
              //               // Clear fields when changing payment method
              //               phoneNumber.clear();
              //               paymentAddress.clear();
              //             });
              //           },
              //         ),
              //       );
              //     }
              //     return SizedBox(
              //       height: 60.h,
              //       child: CustomDropDownFormField(
              //         value: selectedPaymentMethodId,
              //         items: [
              //           DropdownMenuItem(
              //               value: '1', child: Text(''))
              //         ],
              //
              //         onChanged: (val) {
              //         },
              //       ),
              //     );
              //   },
              // ),
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Text('Payment',
                      style:
                      AppStyles.font16w500.copyWith(color: AppColors.black500)),
                ],
              ),
              8.verticalSpace,
              SizedBox(
                height: 60.h,
                child: CustomDropDownFormField(
                  value: selectedPaymentMethodId,
                  items: [
                    DropdownMenuItem(
                        value: '1', child: Text('insta pay'))
                  ],

                  onChanged: (val) {
                  },
                ),
              ),
              TextFieldBuilder(
                controller: amountController,
                keyboardType: TextInputType.number,
                title: locale.pleaseEnterTheAmount,
              ),
              TextFieldBuilder(
                controller: phoneNumber,
                keyboardType: TextInputType.phone,
                title: locale.phoneNumber,
              ),
              if (isInstaPay == true) ...[
                Center(
                  child: Text(
                    locale.or,
                    style: AppStyles.font16w500
                        .copyWith(color: AppColors.black500),
                  ),
                ),
                TextFieldBuilder(
                  controller: paymentAddress,
                  keyboardType: TextInputType.text,
                  showTitle: false,
                  title: locale.paymentAddress,
                ),
              ],
              16.verticalSpace,
              BlocListener<WalletCubit, WalletState>(
                listener: (context, state) {
                  if (state is RequestWithdrawalSuccess) {
                    Navigator.of(context).pop();
                    amountController.clear();
                    Dialogs.showSuccessToast(message: state.message);
                  } else if (state is RequestWithdrawalFailure) {
                    return Dialogs.showFailedToast(message: state.errorMessage);
                  }
                },
                child: BlocBuilder<WalletCubit, WalletState>(
                  builder: (context, state) {
                    if (state is RequestWithdrawalLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    return AppButton.build(
                        type: AppButtonType.filled,
                        backgroundColor: AppColors.primaryColor,
                        textColor: AppColors.white500,
                        text: locale.apply,
                        onPressed: () {
                          if (amountController.text.isEmpty) {
                            Dialogs.showFailedToast(
                                message: locale.pleaseEnterTheAmount);
                            return;
                          }
                          if (selectedPaymentMethodId == null) {
                            Dialogs.showFailedToast(
                                message: locale.payementMeathod);
                            return;
                          }

                          // Validation for InstaPay: must have either phone or payment address
                          if (isInstaPay == true) {
                            if (phoneNumber.text.isEmpty &&
                                paymentAddress.text.isEmpty) {
                              Dialogs.showFailedToast(
                                  message:
                                      locale.pleaseEnterPhoneOrPaymentAddress);
                              return;
                            }
                            
                            // For InstaPay: use paymentAddress if provided, otherwise use phoneNumber as instaPayName
                            // Never send phoneNumber field for InstaPay
                            final instaPayValue = paymentAddress.text.trim().isNotEmpty
                                ? paymentAddress.text.trim()
                                : phoneNumber.text.trim();
                            
                            context.read<WalletCubit>().requestWithdrawal(
                                amount: amountController.text.trim(),
                                withdrawalMethodId: selectedPaymentMethodId!,
                                instaPayName: instaPayValue,
                                phoneNumber: null);
                          } else {
                            // For other payment methods, phone number is required
                            if (phoneNumber.text.isEmpty) {
                              Dialogs.showFailedToast(
                                  message: locale.please_enter_phone_number);
                              return;
                            }
                            
                            // For non-InstaPay: only send phoneNumber, never send instaPayName
                            context.read<WalletCubit>().requestWithdrawal(
                                amount: amountController.text.trim(),
                                withdrawalMethodId: selectedPaymentMethodId!,
                                instaPayName: null,
                                phoneNumber: phoneNumber.text.trim());
                          }
                        });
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
