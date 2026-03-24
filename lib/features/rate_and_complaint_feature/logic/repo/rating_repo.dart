import 'dart:io';

import 'package:delivery/core/Network/network.dart';
import 'package:delivery/core/helpers/hive_helper.dart';

class RatingRepo {
  final NetworkService networkService = NetworkService.instance;

  // send rating
  Future<ApiResponse<dynamic>> submitRating({
    required String tripId,
    required int rating,
    required String comment,
    List<File>? image,
  }) async {
    try {
      final token = HiveHelper.getToken();
      final data = {
        'tripId': tripId,
        'rating': rating,
        'comment': comment,
      };

      ApiResponse response;
      if (image != null) {
        final List<String> filePaths = image.map((file) => file.path).toList();
        final List<String> fileNames = image.map((file) => file.path.split('/').last).toList();


        response = await networkService.uploadMultipleFiles(
          ApiEndpoints.submitRating,
          filePaths,
          fileNames: fileNames,
          fileFieldName: 'attachments',
          data: data,
          headers: {
            'authorization': 'Bearer $token',
          }
        );
      } else {
        response = await networkService.post(
          ApiEndpoints.submitRating,
          data: data,
            headers: {
              'authorization': 'Bearer $token',
            }
        );
      }

      if (response.statusCode == 200 || response.status) {
        return ApiResponse(
          status: true,
          message: response.message ?? 'Rating submitted successfully',
          data: response.data,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse(
          status: false,
          message: response.message ?? 'Failed to submit rating',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      return ApiResponse(
        status: false,
        message: e.toString(),
      );
    }
  }
  // send complaint
  Future<ApiResponse<dynamic>> submitComplaint({
    required String tripId,
    required String description,
     List<File>? image,
  }) async {
    try {
      final token = HiveHelper.getToken();
      final data = {
        'tripId': tripId,
        'description': description,
      };
      ApiResponse response;
      if (image != null) {
        final List<String> filePaths = image.map((file) => file.path).toList();
        final List<String> fileNames = image.map((file) => file.path.split('/').last).toList();


        response = await networkService.uploadMultipleFiles(
          ApiEndpoints.submitComplaint,
          filePaths,
          fileNames: fileNames,
          fileFieldName: 'attachments',
          data: data,
            headers: {
              'authorization': 'Bearer $token',
            }
        );
      } else {
        response = await networkService.post(
          ApiEndpoints.submitComplaint,
          data: data,
            headers: {
              'authorization': 'Bearer $token',
            }
        );
      }

      if (response.statusCode == 200 || response.status) {
        return ApiResponse(
          status: true,
          message: response.message ?? 'Complaint submitted successfully',
          data: response.data,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse(
          status: false,
          message: response.message ?? 'Failed to submit complaint',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      return ApiResponse(
        status: false,
        message: e.toString(),
      );
    }
  }

}