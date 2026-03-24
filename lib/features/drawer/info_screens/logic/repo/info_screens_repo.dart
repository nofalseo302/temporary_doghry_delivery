import 'dart:io';

import 'package:delivery/core/Network/network.dart';
import 'package:delivery/core/Network/response_handler.dart';
import 'package:delivery/core/helpers/hive_helper.dart';

import '../models/notifications_model.dart';

class InfoScreensRepo {
  final NetworkService _networkService = NetworkService.instance;

  // Get About Us
  Future<ApiResponse<dynamic>> getAboutUs() async {
    try {
      final token = HiveHelper.getToken() ?? '';
      final response = await _networkService.get(
        ApiEndpoints.getAbout(type: 'about'),
        headers: {
          'Authorization': 'Bearer $token',
          'lang': HiveHelper.getLanguage() ?? 'en',
        },
      );
      return ResponseHandler.handleSimpleResponse(
        response,
      );
    } catch (e) {
      return ApiResponse.error(message: e.toString());
    }
  }



  // Get Privacy Policy
  Future<ApiResponse<dynamic>> getPrivacyAndTerms({
    required String type,
}) async {
    try {
      final token = HiveHelper.getToken() ?? '';
      final response = await _networkService.get(
        ApiEndpoints.getAbout(type: type),
        headers: {
          'Authorization': 'Bearer $token',
          'lang': HiveHelper.getLanguage() ?? 'en',
        },
      );
      return ResponseHandler.handleSimpleResponse(
        response,
      );
    } catch (e) {
      return ApiResponse.error(message: e.toString());
    }
  }

  // Get Problem Types
  Future<ApiResponse<dynamic>> getProblemTypes() async {
    try {
      final token = HiveHelper.getToken() ?? '';
      final response = await _networkService.get(
        ApiEndpoints.getProblemTypes,
        headers: {
          'Authorization': 'Bearer $token',
          'lang': HiveHelper.getLanguage() ?? 'en',
        },
      );
      return ResponseHandler.handleSimpleResponse(response);
    } catch (e) {
      return ApiResponse.error(message: e.toString());
    }
  }

  // Get Notifications with pagination
  Future<ApiResponse<dynamic>> getNotifications({
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final token = HiveHelper.getToken();
      final response = await _networkService.get(
        '${ApiEndpoints.getNotifications}?page=$page&limit=$limit&t=${DateTime.now().millisecondsSinceEpoch}',
        headers: {
          'Authorization': 'Bearer $token',
          'lang': HiveHelper.getLanguage() ?? 'ar',
        },
      );
      
      if (response.statusCode == 200 || response.status) {
        List<NotificationsModel> notifications = [];
        
        if (response.data != null && response.data is List) {
          notifications = (response.data as List)
              .map((item) => NotificationsModel.fromJson(item as Map<String, dynamic>))
              .toList();
        }
        
        return ApiResponse(
          status: true,
          message: response.message ?? 'Success',
          data: {
            'notifications': notifications,
            'pagination': response.paginate,
          },
        );
      } else {
        return ApiResponse(
          status: false,
          message: response.message ?? 'Failed to load notifications',
          data: null,
        );
      }
    } catch (e) {
      return ApiResponse.error(message: e.toString());
    }
  }

  // contact us
  Future<ApiResponse<dynamic>> contactUs({
    required String problemTypeId,
    required String title,
    required String description,
    File? attachment,
  }) async {
    try {
      final token = HiveHelper.getToken();
      final formData = {
        'problemId': problemTypeId,
        'title': title,
        'description': description,
      };

      if (attachment == null) {
        final response = await _networkService.post(
            ApiEndpoints.contactUs,
            data: formData,
            headers: {
              'Authorization': 'Bearer $token',
              'lang': HiveHelper.getLanguage() ?? 'en',
            }
        );
        return ResponseHandler.handleSimpleResponse(response);
      }

      final response = await _networkService.uploadFile(
          ApiEndpoints.contactUs,
          data: formData,
          attachment.path,
          fileName: attachment.path.split('/').last,
          fileFieldName: 'attachment',
          headers: {
            'Authorization': 'Bearer $token',
            'lang': HiveHelper.getLanguage() ?? 'en',
          }
      );
      return ResponseHandler.handleSimpleResponse(response);
    } catch (e) {
      return ApiResponse.error(message: e.toString());
    }
  }
}
