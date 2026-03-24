import 'package:delivery/core/MainWidgets/AppBar/custom_app_bar.dart';
import 'package:delivery/features/drawer/info_screens/logic/cubit/info_screens_cubit.dart';
import 'package:flutter/material.dart';
import 'package:delivery/core/utils/app_colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/utils/app_styles.dart';
import '../../../../l10n/app_localizations.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});


  Future<void> _onRefresh(BuildContext context) async {
    await context.read<InfoScreensCubit>().getNotifications(refresh: true);
  }

  void _loadNotifications(BuildContext context) {
    context.read<InfoScreensCubit>().getNotifications();
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context);
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<InfoScreensCubit>().getNotifications();
    });

    return Scaffold(
      backgroundColor: const Color(0xffFdfdfd),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(70),
        child: CustomAppBar(
          title: locale.notifications,
        ),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            height: 8.h,
            color: AppColors.lightGray,
          ),

          Expanded(
            child: BlocConsumer<InfoScreensCubit, InfoScreensState>(
              listener: (context, state) {
                if (state is GetNotificationsFailure) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.message),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              builder: (context, state) {
                if (state is GetNotificationsLoading && !state.isLoadingMore) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (state is GetNotificationsFailure && !state.isLoadingMore) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 64,
                          color: Colors.red.shade300,
                        ),
                        const SizedBox(height: 16),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Text(
                            state.message,
                            style: const TextStyle(color: Colors.red),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => _loadNotifications(context),
                          child: Text(locale.retry),
                        ),
                      ],
                    ),
                  );
                }

                if (state is GetNotificationsSuccess) {
                  final notifications = state.notifications;
                  final pagination = state.pagination;

                  if (notifications.isEmpty && !state.isLoadingMore) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.notifications_none,
                            size: 64,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            locale.noNotifications,
                            style: AppStyles.font16w600.copyWith(
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return NotificationListener<ScrollNotification>(
                    onNotification: (ScrollNotification scrollInfo) {
                      if (scrollInfo.metrics.pixels >=
                              scrollInfo.metrics.maxScrollExtent - 200 &&
                          pagination?.hasMorePages == true &&
                          !state.isLoadingMore) {
                        context.read<InfoScreensCubit>().loadMoreNotifications();
                      }
                      return false;
                    },
                    child: RefreshIndicator(
                      onRefresh: () => _onRefresh(context),
                      color: AppColors.primaryColor,
                      child: ListView.separated(
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 16),
                        padding: const EdgeInsets.all(16),
                        itemCount: notifications.length +
                            (pagination?.hasMorePages == true ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (index >= notifications.length) {
                            return Center(
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 16),
                                child: state.isLoadingMore
                                    ? const CircularProgressIndicator(
                                        color: AppColors.primaryColor,
                                      )
                                    : const SizedBox.shrink(),
                              ),
                            );
                          }

                          final notification = notifications[index];
                          return Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              border: Border.all(color: AppColors.bgGrey),
                              color: AppColors.whiteColor,
                              borderRadius: BorderRadius.circular(13),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  height: 48,
                                  width: 48,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    color: const Color(0xffF2F5F5),
                                  ),
                                  child: const Center(
                                    child: Icon(
                                      Icons.notifications,
                                      color: AppColors.primaryColor,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        notification.timeAdd,
                                        style: AppStyles.font14w600.copyWith(
                                          fontSize: 10,
                                          color: const Color(0xff545454),
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        notification.title,
                                        style: AppStyles.font14w600.copyWith(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        notification.body,
                                        style: AppStyles.font14w600.copyWith(
                                          fontSize: 12,
                                          height: 1.5,
                                          fontWeight: FontWeight.w400,
                                          color: const Color(0xff8A8A8A),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  );
                }

                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }
}
