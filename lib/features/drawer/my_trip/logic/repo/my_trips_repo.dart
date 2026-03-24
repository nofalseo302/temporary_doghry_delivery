import 'package:delivery/core/Network/network.dart';
import 'package:delivery/features/drawer/my_trip/logic/models/trips_model.dart';

import '../../../../../core/helpers/hive_helper.dart';

class MyTripsRepo {
  final NetworkService networkService = NetworkService.instance;

  // get trips with pagination and search
  Future<ApiResponse<Map<String, dynamic>>> getMyTrips({
    required int page,
    String search = '',
  }) async {
    try {
      final token = HiveHelper.getToken() ?? '';
      final endpoint = ApiEndpoints.getTripsHistory(page: page, search: search);
      
      final response = await networkService.get(
        '$endpoint&t=${DateTime.now().millisecondsSinceEpoch}',
        headers: {
          'Accept': 'application/json',
          'Cache-Control': 'no-cache, no-store, must-revalidate',
          'Pragma': 'no-cache',
          'Expires': '0',
          'lang': HiveHelper.getLanguage() ?? 'ar',
          'Authorization': 'Bearer $token',
        },
      );

      // Check if response is successful
      if (response.status) {
        try {

          final tripsJson = response.data is List<dynamic>
              ? response.data as List<dynamic>
              : <dynamic>[];
          

          final trips = <TripsModel>[];
          for (var i = 0; i < tripsJson.length; i++) {
              final tripJson = tripsJson[i] as Map<String, dynamic>;
              trips.add(TripsModel.fromJson(tripJson));
          }
          
          
          // Get pagination info from response.paginate
          final paginateInfo = response.paginate ?? {};
          final currentPage = paginateInfo['currentPage'] is int 
              ? paginateInfo['currentPage'] as int
              : int.tryParse(paginateInfo['currentPage']?.toString() ?? '') ?? page;
          final lastPage = paginateInfo['lastPage'] is int
              ? paginateInfo['lastPage'] as int
              : int.tryParse(paginateInfo['lastPage']?.toString() ?? '') ?? 1;
          final hasMore = currentPage < lastPage;
          
          
          return ApiResponse(
            status: true,
            message: response.message ?? 'Success',
            data: {
              'trips': trips,
              'hasMore': hasMore,
              'currentPage': currentPage,
              'totalPages': lastPage,
            },
          );
        } catch (e) {
          return ApiResponse(
            status: false,
            message: 'Failed to parse trips data: ${e.toString()}',
          );
        }
      } else {
        return ApiResponse(
          status: false,
          message: response.message ?? 'Failed to load trips',
        );
      }
    } catch (e) {
      return ApiResponse(
        status: false,
        message: 'Error loading trips: ${e.toString()}',
      );
    }
  }
}
