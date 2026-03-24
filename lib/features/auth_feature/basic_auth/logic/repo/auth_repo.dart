import 'dart:io';

import 'package:dio/dio.dart';
import 'package:delivery/core/Network/response_handler.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import '../../../../../core/Network/api_endpoints.dart';
import '../../../../../core/Network/api_response.dart';
import '../../../../../core/Network/network_service.dart';
import '../../../../../core/helpers/hive_helper.dart';
import '../models/api_request_model.dart';
import '../models/common_model.dart';
import '../models/driver_status_model.dart';
import '../models/login_data.dart';
import '../models/regester_data_model.dart';

class AuthRepo {
  final NetworkService _networkService = NetworkService.instance;

  //========= LOGIN ==========
  Future<ApiResponse<dynamic>> login({
    required String phone,
    required String password,
  }) async {
    try {
      String getDeviceType() {
        if (Platform.isAndroid) return "android";
        if (Platform.isIOS) return "ios";
        return "unknown";
      }

      if (Platform.isIOS) {
        await FirebaseMessaging.instance.requestPermission(
          alert: true,
          badge: true,
          sound: true,
        );
      }
      final fcmToken = await FirebaseMessaging.instance.getToken();

      final loginRequest = ApiRequestModel(
          phone: phone,
          password: password,
          fcmToken: fcmToken,
          deviceType: getDeviceType(),
          userType: 'driver');
      final response = await _networkService
          .post(ApiEndpoints.login, data: loginRequest, headers: {
        'lang': HiveHelper.getLanguage() ?? 'ar',
      });

      if (response.statusCode == 200) {
        final loginModel = LoginData.fromJson(response.data);

        // Save token
        final token = loginModel.token;
        if (token.isNotEmpty) await HiveHelper.saveToken(token);

        // Save phone number
        if (loginModel.phone.isNotEmpty) {
          await HiveHelper.savePhone(loginModel.phone);
        }

        // Save delivery ID
        if (loginModel.id.isNotEmpty) {
          await HiveHelper.saveDriverID(loginModel.id);
        }

        // Save language preference
        if (loginModel.language.isNotEmpty) {
          await HiveHelper.setLanguage(loginModel.language);
        }

        // Save complete profile data
        await HiveHelper.saveProfileData(loginModel);

        return ApiResponse(
          data: loginModel,
          message: response.message,
          status: true,
          statusCode: response.statusCode,
        );
      }

      return ApiResponse(
        message: response.message!,
        statusCode: response.statusCode,
        payload: response.payload,
        status: response.status,
        data: response.data,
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

  //========= VERIFY OTP ==========
  Future<ApiResponse<dynamic>> verifyOtp({
    required String phone,
    required String otp,
  }) async {
    try {
      final request =
          ApiRequestModel(phone: phone, otp: otp, userType: 'driver');
      final response = await _networkService
          .post(ApiEndpoints.verifyOtp, data: request, headers: {
        'lang': HiveHelper.getLanguage() ?? 'ar',
      });

      return ResponseHandler.handleSimpleResponse(response);
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  //========= RESEND OTP ==========
  Future<ApiResponse<dynamic>> resentOtp({
    required String phone,
  }) async {
    try {
      final request = ApiRequestModel(phone: phone, userType: 'driver');
      final response = await _networkService
          .post(ApiEndpoints.resendOtp, data: request, headers: {
        'lang': HiveHelper.getLanguage() ?? 'ar',
      });

      return ResponseHandler.handleSimpleResponse(response);
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  //========= SEND RESET PASSWORD OTP ==========
  Future<ApiResponse<dynamic>> sendResetPassOtp({
    required String phone,
  }) async {
    try {
      final request = ApiRequestModel(phone: phone, userType: 'driver');
      final response = await _networkService
          .post(ApiEndpoints.sendResetPassOtp, data: request, headers: {
        'lang': HiveHelper.getLanguage() ?? 'ar',
      });

     return ResponseHandler.handleSimpleResponse(response);
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  //========= RESET PASSWORD ==========
  Future<ApiResponse<dynamic>> resetPassword({
    required String phone,
    required String password,
    required String confirmPassword,
  }) async {
    try {
      final request = ApiRequestModel(
        phone: phone,
        userType: 'driver',
        password: password,
        confirmPassword: confirmPassword,
      );

      final response = await _networkService
          .post(ApiEndpoints.resetPassword, data: request, headers: {
        'lang': HiveHelper.getLanguage() ?? 'ar',
      });

      return ResponseHandler.handleSimpleResponse(response);
    } catch (e) {
      throw Exception(e.toString());
    }
  }

}
