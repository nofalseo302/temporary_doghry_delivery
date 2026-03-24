part of 'my_trips_cubit.dart';

@immutable
sealed class MyTripsState {}

final class MyTripsInitial extends MyTripsState {}

// get my trips state
final class GetMyTripsLoading extends MyTripsState {}

final class GetMyTripsSuccess extends MyTripsState {
  final List<TripsModel> trips;
  final bool hasMore;
  final int currentPage;
  final bool isLoadingMore;
  
  GetMyTripsSuccess({
    required this.trips,
    required this.hasMore,
    required this.currentPage,
    this.isLoadingMore = false,
  });
  
  GetMyTripsSuccess copyWith({
    List<TripsModel>? trips,
    bool? hasMore,
    int? currentPage,
    bool? isLoadingMore,
  }) {
    return GetMyTripsSuccess(
      trips: trips ?? this.trips,
      hasMore: hasMore ?? this.hasMore,
      currentPage: currentPage ?? this.currentPage,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}

final class GetMyTripsFailure extends MyTripsState {
  final String error;
  GetMyTripsFailure({required this.error});
}

