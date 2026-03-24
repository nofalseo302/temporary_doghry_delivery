import 'package:delivery/core/MainWidgets/AppBar/custom_app_bar.dart';
import 'package:delivery/core/MainWidgets/dialogs/toast_dialogs.dart';
import 'package:delivery/core/utils/app_colors.dart';
import 'package:delivery/core/utils/assets.dart';
import 'package:delivery/features/drawer/wallet_feature/logic/cubit/wallet_cubit/wallet_cubit.dart';
import 'package:flutter/material.dart';
import 'package:delivery/core/utils/app_styles.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../../../core/helpers/hive_helper.dart';
import '../../../../../core/utils/skeleton_loaders.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../../routes/app_routes.dart';
import '../../logic/cubit/balance_cubit/balance_cubit.dart';
import '../widget/wallet_top_part_widget.dart';
import '../widget/wallet_transcition_item_widget.dart';

class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context
          .read<WalletCubit>()
          .getTransactions(page: 1, perPage: 10, refresh: true);
      context.read<BalanceCubit>().getBalance();
    });
    return Scaffold(
      backgroundColor: AppColors.lightWhiteColor,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(60.h),
        child: CustomAppBar(title: locale.wallet,elevation: 1,),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await context
              .read<WalletCubit>()
              .getTransactions(page: 1, perPage: 10, refresh: true);
          await context.read<BalanceCubit>().getBalance();
        },
        child: BlocConsumer<WalletCubit, WalletState>(
          listener: (context, state) {
            if (state is GetTransactionsFailure) {
              Dialogs.showFailedToast(message: state.errorMessage);
            }
          },
          builder: (context, state) {
            try {
              return CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Column(
                      children: [

                       const Padding(
                          padding:  EdgeInsets.all(16.0),
                          child:  WalletTopPartWidget(isFromWalletScreen: true,),
                        ),
                        const SizedBox(height: 20),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(locale.latestTransactions,
                                  style: AppStyles.font14w600),
                              // GestureDetector(
                              //   onTap: () {
                              //     context.push(Routes.allTransactionsScreen);
                              //   },
                              //   child: Text(
                              //     locale.showMore,
                              //     style: AppStyles.font12w500.copyWith(
                              //       color:
                              //           AppColors.primaryColor.withOpacity(.5),
                              //     ),
                              //   ),
                              // ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                  if (state is GetTransactionsLoading)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(child: SkeletonLoaders.simple()),
                    )
                  else if (state is GetTransactionsFailure)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Text(
                          state.errorMessage,
                          style: AppStyles.font14w500
                              .copyWith(color: Colors.redAccent),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  else if (state is GetTransactionsSuccess ||
                      state is GetTransactionsLoadingMore)
                    Builder(
                      builder: (context) {
                        // Get transactions from the cubit's cached data
                        final cubit = context.read<WalletCubit>();
                        final transactions = cubit.allTransactions;
                        final hasMorePages = cubit.hasMorePages;
                        final isLoadingMore = state is GetTransactionsLoadingMore;

                        if (transactions.isEmpty) {
                          return SliverFillRemaining(
                            hasScrollBody: false,
                            child: Center(
                              child: Text(locale.noTransactions,
                                  style: AppStyles.font14w500),
                            ),
                          );
                        }

                        return SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              // Show loading indicator for pagination
                              if (index >= transactions.length) {
                                if (isLoadingMore || hasMorePages) {
                                  return const Padding(
                                    padding: EdgeInsets.all(16.0),
                                    child: Center(
                                      child: CircularProgressIndicator(),
                                    ),
                                  );
                                }
                                return const SizedBox.shrink();
                              }

                              final item = transactions[index];
                              return WalletTransactionsWidgetUI(
                                createdAt: item.time ?? "Unknown",
                                message: item.description ?? 'transaction',
                                rightIcon: item.isAdded!
                                    ? Assets.profit
                                    : Assets.withdraw,
                                value:
                                    '${item.amount ?? 0} ${locale.egp }',
                                operation:
                                    (item.isAdded ?? false) ? "plus" : "minus",
                              );
                            },
                            childCount: transactions.length +
                                ((isLoadingMore || hasMorePages) ? 1 : 0),
                          ),
                        );
                      },
                    )
                  else
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(child: SkeletonLoaders.simple()),
                    ),
                ],
              );
            } catch (e) {
              Dialogs.showFailedToast(message: locale.someThingWentWrong);
              return Center(
                child: Text(
                  'somethingWentWrong',
                  style: AppStyles.font14w500.copyWith(color: Colors.redAccent),
                  textAlign: TextAlign.center,
                ),
              );
            }
          },
        ),
      ),
    );
  }
}
