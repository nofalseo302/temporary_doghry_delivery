import 'package:delivery/core/Network/api_endpoints.dart';
import 'package:delivery/core/Network/api_response.dart';
import 'package:delivery/core/Network/network_service.dart';
import 'package:delivery/core/helpers/hive_helper.dart';

class HomeRepo {
  final NetworkService _networkService = NetworkService.instance;

  // get cancel reasons
  Future<ApiResponse<dynamic>> getCancelReasons() async {
    try {
      final token = HiveHelper.getToken();
      final response = await _networkService
          .get(ApiEndpoints.getCancelTripReasons, headers: {
        'Authorization': 'Bearer $token',
      });

      return response;
    } catch (e) {
      return ApiResponse(
        status: false,
        message: 'Error fetching cancel reasons: $e',
      );
    }
  }
}
