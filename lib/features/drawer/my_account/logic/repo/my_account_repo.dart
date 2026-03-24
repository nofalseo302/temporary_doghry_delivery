import 'dart:io';

import 'package:dio/dio.dart';
import 'package:delivery/core/Network/api_endpoints.dart';
import 'package:delivery/core/Network/api_response.dart';
import 'package:delivery/core/Network/network_service.dart';
import 'package:delivery/core/helpers/hive_helper.dart';
import 'package:intl/intl.dart';

class MyAccountRepo {
  final NetworkService _networkService = NetworkService.instance;

  /// get data

  // get personal info
  Future<ApiResponse<dynamic>> getPersonalInfo() async {
    try {
      final token = HiveHelper.getToken();
      final response =
          await _networkService.get(ApiEndpoints.getProfile, headers: {
        'Authorization': 'Bearer $token',
        'lang': HiveHelper.getLanguage() ?? 'en',
      });
      if (response.statusCode == 200) {
        return ApiResponse(
            status: true, data: response.data, statusCode: response.statusCode);
      } else {
        return ApiResponse(
            status: false,
            message: response.message ?? 'Something went wrong',
            statusCode: response.statusCode);
      }
    } catch (e) {
      if (e is DioException) {
        return ApiResponse(
          status: false,
          message: e.response?.data['message'] ?? e.message,
        );
      }
      return ApiResponse(
        status: false,
        message: e.toString(),
      );
    }
  }

  // update personal info (name and/or avatar)
  Future<ApiResponse<dynamic>> updatePersonalInfo({
    File? avatar,
    String? name,
  }) async {
    try {
      final token = HiveHelper.getToken();
      late ApiResponse response;

      // Case 1: Update only avatar
      if (avatar != null && name == null) {
        response = await _networkService.uploadFilePut(
          ApiEndpoints.updateProfile,
          avatar.path,
          fileFieldName: 'avatar',
          fileName: avatar.path.split('/').last,
          headers: {
            'Authorization': 'Bearer $token',
            'lang': HiveHelper.getLanguage() ?? 'en',
          },
        );
      }
      // Case 2: Update only name
      else if (name != null && avatar == null) {
        response = await _networkService.put(
          ApiEndpoints.updateProfile,
          headers: {
            'Authorization': 'Bearer $token',
            'lang': HiveHelper.getLanguage() ?? 'en',
          },
          data: {'name': name},
        );
      }
      // Case 3: Update both name and avatar
      else if (name != null && avatar != null) {
        response = await _networkService.uploadFilePut(
          ApiEndpoints.updateProfile,
          avatar.path,
          fileFieldName: 'avatar',
          fileName: avatar.path.split('/').last,
          data: {'name': name},
          headers: {
            'Authorization': 'Bearer $token',
            'lang': HiveHelper.getLanguage() ?? 'en',
          },
        );
      }
      // Case 4: Nothing to update
      else {
        return ApiResponse(
          status: false,
          message: 'No data provided for update',
        );
      }

      // Check response and fetch updated profile data
      if (response.statusCode == 200 && response.status) {
        return ApiResponse(
          status: true,
          data: response.data,
          message: response.message ?? 'Profile updated successfully',
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse(
          status: false,
          message: response.message ?? 'Something went wrong',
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

  //================= change password ==========
  Future<ApiResponse<dynamic>> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmNewPassword,
  }) async {
    try {
      final token = HiveHelper.getToken();

      final response = await _networkService.patch(
        ApiEndpoints.changePassword,
        data: {
          'currentPassword': currentPassword,
          'newPassword': newPassword,
          'confirmPassword': confirmNewPassword,
        },
        headers: {
          'Authorization': 'Bearer $token',
          'lang': HiveHelper.getLanguage() ?? 'ar',
        },
      );
      if (response.statusCode == 200) {
        return ApiResponse(
            status: true,
            data: response.data,
            message: response.message ?? 'Password changed successfully',
            statusCode: response.statusCode);
      } else {
        return ApiResponse(
            status: false,
            message: response.message ?? 'Something went wrong',
            statusCode: response.statusCode);
      }
    } catch (e) {
      return ApiResponse(
        status: false,
        message: e.toString(),
      );
    }
  }

//========= LOGOUT ==========
  Future<ApiResponse<dynamic>> logout() async {
    final tokenfromhive = HiveHelper.getToken();
    final response = await _networkService.post(
      ApiEndpoints.logout,
      headers: {
        'Authorization': 'Bearer $tokenfromhive',
        'lang': HiveHelper.getLanguage() ?? 'ar',
      },
    );
    if (response.statusCode == 200 && response.status) {
      await HiveHelper.clearAllData();
      return ApiResponse(
        message: response.message,
        status: true,
        statusCode: response.statusCode,
      );
    } else {
      return ApiResponse(
        message: response.message,
        status: false,
        statusCode: response.statusCode,
      );
    }
  }

  //========= Delete Account ==========
  Future<ApiResponse<dynamic>> deleteAccount({
    required String password,
  }) async {
    try {
      final token = HiveHelper.getToken();
      final response = await _networkService.delete(
        ApiEndpoints.deleteAccount,
        data: {
          'password': password,
        },
        headers: {
          'Authorization': 'Bearer $token',
          'lang': HiveHelper.getLanguage() ?? 'ar',
        },
      );
      if (response.statusCode == 200) {
        // await HiveHelper.clearProfileData();
        await HiveHelper.clearToken();
        return ApiResponse(
          message: response.message,
          status: true,
          statusCode: response.statusCode,
        );
      }
      return ApiResponse(
        message: response.message,
        status: false,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      throw DioException(
        requestOptions: e.requestOptions,
        message: e.message,
        type: e.type,
      );
    } catch (e) {
      throw Exception(e.toString());
    }
  }
}
