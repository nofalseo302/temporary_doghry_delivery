import 'package:delivery/core/utils/app_styles.dart';
import 'package:delivery/core/utils/app_colors.dart';
import 'package:delivery/features/drawer/wallet_feature/logic/cubit/balance_cubit/balance_cubit.dart';
import 'package:delivery/features/drawer/wallet_feature/logic/cubit/wallet_cubit/wallet_cubit.dart';
import 'package:delivery/l10n/app_localizations.dart';
import 'package:delivery/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:delivery/core/utils/assets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class WalletTopPartWidget extends StatelessWidget {
  final bool isFromWalletScreen;

  const WalletTopPartWidget({super.key, required this.isFromWalletScreen});

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context);
    final balanceCubit = context.read<BalanceCubit>();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 34, vertical: 24).r,
      decoration: BoxDecoration(
        color: AppColors.primaryColor,
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.topEnd,
          colors: [
            AppColors.primaryColor,
            AppColors.primaryColor.withOpacity(0.6),
          ],
        ),
        borderRadius: BorderRadius.circular(24.r),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              locale.currentBalance,
              style: AppStyles.font18w500.copyWith(
                color: AppColors.whiteColor,
              ),
            ),
            8.verticalSpace,
            BlocBuilder<BalanceCubit, BalanceState>(
              builder: (context, state) {
                if (state is GetBalanceLoading) {
                  return const CircularProgressIndicator(
                    color: AppColors.whiteColor,
                  );
                }
                if (state is GetBalanceSuccess) {
                  final balance = state.data['balance'];
                  // Handle both String and double types from API
                  final currentBalance = balance is double
                      ? balance
                      : double.tryParse(balance.toString()) ?? 0;
                  balanceCubit.setBalance = currentBalance;

                  return Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        " ${currentBalance.toStringAsFixed(2)}",
                        style: AppStyles.font30w600.copyWith(
                          color: AppColors.whiteColor,
                          fontSize: 32.sp,
                        ),
                      ),
                      4.horizontalSpace,
                      Text(
                        locale.egp,
                        style: AppStyles.font14w400.copyWith(
                          color: AppColors.primaryColor2,
                          fontSize: 14.sp,
                        ),
                      ),
                    ],
                  );
                }
                return Text(
                  "EGP 0.0",
                  style: AppStyles.font14w400.copyWith(
                    color: AppColors.whiteColor,
                  ),
                );
              },
            ),
            16.verticalSpace,
            isFromWalletScreen
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [

                      Expanded(
                      child: GestureDetector(
                        onTap: () {
                          context.push(Routes.withdrawScreen);
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.primaryColor2.withOpacity(.5),
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          height: 48.h,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8).r,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SvgPicture.asset(
                                  Assets.withdraw,
                                  width: 24.w,
                                  height: 24.h,
                                  color: AppColors.primaryColor2,
                                ),
                                6.horizontalSpace,
                                Flexible(
                                  child: Text(
                                    locale.withdraw,
                                    style: AppStyles.font18w500.copyWith(
                                      color: AppColors.primaryColor2,
                                      fontSize: 14.sp,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 1,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                      12.horizontalSpace,
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            context.push(Routes.rechargeWalletScreen);
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppColors.whiteColor,
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            height: 48.h,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SvgPicture.asset(
                                  Assets.wallet,
                                  width: 24.w,
                                  height: 24.h,
                                  color: AppColors.primaryColor2,
                                ),
                                6.horizontalSpace,
                                Flexible(
                                  child: Text(
                                    locale.recharageWallet,
                                    style: AppStyles.font18w500.copyWith(
                                      color: AppColors.primaryColor2,
                                      fontSize: 14.sp,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 1,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                : SizedBox.shrink(),
          ],
        ),
      ),
    );
  }
}
