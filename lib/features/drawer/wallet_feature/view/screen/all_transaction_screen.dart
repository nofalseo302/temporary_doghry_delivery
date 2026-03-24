import 'package:delivery/core/MainWidgets/AppBar/custom_app_bar.dart';
import 'package:delivery/core/MainWidgets/dialogs/toast_dialogs.dart';
import 'package:delivery/core/utils/app_colors.dart';
import 'package:delivery/core/utils/app_styles.dart';
import 'package:delivery/features/drawer/wallet_feature/logic/cubit/wallet_cubit/wallet_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/helpers/hive_helper.dart';
import '../../../../../l10n/app_localizations.dart';
import '../widget/wallet_transcition_item_widget.dart';

class AllTransactionsScreenUI extends StatefulWidget {
  const AllTransactionsScreenUI({super.key});

  @override
  State<AllTransactionsScreenUI> createState() =>
      _AllTransactionsScreenUIState();
}

class _AllTransactionsScreenUIState extends State<AllTransactionsScreenUI> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    // Load initial transactions
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context
          .read<WalletCubit>()
          .getTransactions(page: 1, perPage: 20, refresh: true);
    });

    // Setup scroll listener for pagination
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      // Load more when user scrolls near the bottom
      context.read<WalletCubit>().loadMoreTransactions();
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.lightWhiteColor,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(60.h),
        child: CustomAppBar(title: locale.transactions),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await context.read<WalletCubit>().getTransactions(page: 1, perPage: 20, refresh: true);
        },
        child: BlocConsumer<WalletCubit, WalletState>(
          listener: (context, state) {
            if (state is GetTransactionsFailure) {
              Dialogs.showFailedToast(message: state.errorMessage);
            }
          },
          builder: (context, state) {
            if (state is GetTransactionsLoading) {
              return const Center(
                child: CircularProgressIndicator(
                  color: AppColors.primaryColor,
                ),
              );
            } else if (state is GetTransactionsFailure) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      state.errorMessage,
                      style: AppStyles.font14w500
                          .copyWith(color: Colors.redAccent),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () {
                        context.read<WalletCubit>().getTransactions(
                            page: 1, perPage: 20, refresh: true);
                      },
                      child: Text(locale.retry),
                    ),
                  ],
                ),
              );
            } else if (state is GetTransactionsSuccess) {
              // if (state.transactions.isEmpty) {
              //   return Center(
              //     child: Text(
              //       locale.noTransactions,
              //       style: AppStyles.font14w500,
              //     ),
              //   );
              // }

              return ListView.separated(
                controller: _scrollController,
                padding: const EdgeInsets.all(20),
                itemCount:
                    state.transactions.length + (state.hasMorePages ? 1 : 0),
                itemBuilder: (context, index) {
                  // Show loading indicator at the bottom if loading more
                  if (index == state.transactions.length &&
                      state.hasMorePages) {
                    return Padding(
                      padding: EdgeInsets.symmetric(vertical: 16.h),
                      child: const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primaryColor,
                        ),
                      ),
                    );
                  }

                  // Show load more button if not loading more
                  if (index == state.transactions.length &&
                      state.hasMorePages &&
                      !state.isLoadingMore) {
                    context.read<WalletCubit>().loadMoreTransactions();
                  }

                  final item = state.transactions[index];
                  return WalletTransactionsWidgetUI(
                    createdAt: item.time ?? "Unknown",
                    message: item.description ?? 'transaction',
                    rightIcon: "assets/icons/coin.png",
                    value: '${item.amount} ${locale.egp}' ?? '0',
                    operation: (item.isAdded ?? false) ? "plus" : "minus",
                  );
                },
                separatorBuilder: (context, index) {
                  return const SizedBox(height: 8);
                },
              );
            }

            return Center(
              child: Text(
                locale.noTransactions,
                style: AppStyles.font14w500,
              ),
            );
          },
        ),
      ),
    );
  }
}
