import 'package:bloc/bloc.dart';
import 'package:delivery/features/drawer/my_trip/logic/models/trips_model.dart';
import 'package:delivery/features/drawer/my_trip/logic/repo/my_trips_repo.dart';
import 'package:meta/meta.dart';

part 'my_trips_state.dart';

class MyTripsCubit extends Cubit<MyTripsState> {
  MyTripsRepo myTripsRepo;
  MyTripsCubit(this.myTripsRepo) : super(MyTripsInitial());

  String _currentSearchQuery = '';
  
  Future<void> getMyTrips({
    int page = 1,
    String search = '',
    bool isRefresh = false,
  }) async {
    if (page == 1 && !isRefresh) {
      emit(GetMyTripsLoading());
    }
    
    _currentSearchQuery = search;
    
    try {
      final result = await myTripsRepo.getMyTrips(
        page: page,
        search: search,
      );
      
      if (result.status && result.data != null) {
        final data = result.data!;
        final trips = data['trips'] as List<TripsModel>;
        final hasMore = data['hasMore'] as bool;
        final currentPage = data['currentPage'] as int;
        
        emit(GetMyTripsSuccess(
          trips: trips,
          hasMore: hasMore,
          currentPage: currentPage,
        ));
      } else {
        emit(GetMyTripsFailure(
          error: result.message!,
        ));
      }
    } catch (e) {
      emit(GetMyTripsFailure(error: e.toString()));
    }
  }
  
  // Load more trips (pagination)
  Future<void> loadMoreTrips() async {
    final currentState = state;
    
    if (currentState is! GetMyTripsSuccess) return;
    if (!currentState.hasMore) return;
    if (currentState.isLoadingMore) return;
    
    // Set loading more flag
    emit(currentState.copyWith(isLoadingMore: true));
    
    try {
      final nextPage = currentState.currentPage + 1;
      final result = await myTripsRepo.getMyTrips(
        page: nextPage,
        search: _currentSearchQuery,
      );
      
      if (result.status && result.data != null) {
        final data = result.data!;
        final newTrips = data['trips'] as List<TripsModel>;
        final hasMore = data['hasMore'] as bool;
        final currentPage = data['currentPage'] as int;
        
        // Combine old and new trips
        final allTrips = [...currentState.trips, ...newTrips];
        
        emit(GetMyTripsSuccess(
          trips: allTrips,
          hasMore: hasMore,
          currentPage: currentPage,
          isLoadingMore: false,
        ));
      } else {
        // Keep the current state but stop loading
        emit(currentState.copyWith(isLoadingMore: false));
      }
    } catch (e) {
      // Keep the current state but stop loading
      emit(currentState.copyWith(isLoadingMore: false));
    }
  }
  
  // Search trips
  Future<void> searchTrips(String query) async {
    // Reset to page 1 when searching
    await getMyTrips(page: 1, search: query);
  }
  
  // Refresh trips
  Future<void> refreshTrips() async {
    await getMyTrips(page: 1, search: _currentSearchQuery, isRefresh: true);
  }
}
