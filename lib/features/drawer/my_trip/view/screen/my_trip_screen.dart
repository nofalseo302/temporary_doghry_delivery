import 'package:delivery/features/drawer/my_trip/logic/cubit/my_trips_cubit.dart';
import 'package:delivery/features/drawer/my_trip/logic/models/trips_model.dart';
import 'package:flutter/material.dart';
import 'package:delivery/core/utils/app_colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/MainWidgets/Button/app_button.dart';
import '../../../../../core/MainWidgets/dialogs/toast_dialogs.dart';
import '../../../../../core/utils/skeleton_loaders.dart';
import '../../../../../l10n/app_localizations.dart';
import '../widget/my_trip_app_bar_widget.dart';
import '../widget/my_trip_item_widget.dart';

class MyTripScreen extends StatelessWidget {
  const MyTripScreen({super.key});

  void _onSearchChanged(BuildContext context, String query) {
    context.read<MyTripsCubit>().searchTrips(query);
  }

  Future<void> _onRefresh(BuildContext context) async {
    await context.read<MyTripsCubit>().getMyTrips();
  }
  void _loadTrips(BuildContext context) {
    context.read<MyTripsCubit>().getMyTrips();
  }

 
  @override
  Widget build(BuildContext context) {
    final myTripsCubit = context.read<MyTripsCubit>();
    final locale = AppLocalizations.of(context);
    //

    WidgetsBinding.instance.addPostFrameCallback((_) {
      myTripsCubit.getMyTrips();
    });

    return Scaffold(
      backgroundColor: AppColors.lightWhiteColor,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(150),
        child: MyTripAppBarWidget(
          onSearchChanged: (query) => _onSearchChanged(context, query),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: BlocConsumer<MyTripsCubit, MyTripsState>(
              listener: (context, state) {
                if (state is GetMyTripsFailure) {
                  Dialogs.showFailedToast(message: state.error);
                }
              },
              builder: (context, state) {
                if (state is GetMyTripsLoading) {
                  return SkeletonLoaders.trips(count: 10);
                }

                if (state is GetMyTripsFailure) {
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
                            state.error,
                            style: const TextStyle(color: Colors.red),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(height: 16),
                        AppButton.build(
                          text: locale.retry,
                          type: AppButtonType.filled,
                          backgroundColor: AppColors.primaryColor,
                          textColor: AppColors.white500,
                          onPressed: () => _loadTrips(context),
                        ),
                      ],
                    ),
                  );
                }

                if (state is GetMyTripsSuccess) {
                  final trips = state.trips;

                  if (trips.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.inbox_outlined,
                            size: 64,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            locale.noTrips,
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return NotificationListener<ScrollNotification>(
                    onNotification: (ScrollNotification scrollInfo) {
                      if (scrollInfo.metrics.pixels ==
                              scrollInfo.metrics.maxScrollExtent &&
                          state.hasMore &&
                          !state.isLoadingMore) {
                        context.read<MyTripsCubit>().loadMoreTrips();
                      }
                      return false;
                    },
                    child: RefreshIndicator(
                      onRefresh: () => _onRefresh(context),
                      color: AppColors.primaryColor,
                      child: ListView.separated(
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 16),
                        padding: const EdgeInsets.all(20),
                        itemCount: trips.length + (state.hasMore ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (index >= trips.length) {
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
                          final trip = trips[index];
                          return MyTripItemWidget(trip: trip);
                        },
                      ),
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
            // child: ListView.separated(
            //   separatorBuilder: (context, index) => const SizedBox(height: 16),
            //   padding: const EdgeInsets.all(20),
            //   itemCount: _getMockTrips().length,
            //   itemBuilder: (context, index) {
            //     return MyTripItemWidget(trip: _getMockTrips()[index]);
            //   },
            // ),
          ),
        ],
      ),
    );
  }
}
