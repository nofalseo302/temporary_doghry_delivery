  import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:delivery/core/helpers/hive_helper.dart';
import 'package:flutter/widgets.dart';
import '../models/common_model.dart';
import '../models/driver_status_model.dart';
import '../repo/auth_repo.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepo authRepo;

  AuthCubit(this.authRepo) : super(AuthInitial());

  File? avatar;
  String? countryId;
  String? stateId;
  String? cityId;
  List<CommonItem> countries = [];
  List<CommonItem> states = [];
  List<CommonItem> cities = [];

  // ─── LOGIN ──────────────────────────────────────

  Future<void> login(
      {required String phone,
      required String password,
      BuildContext? context}) async {
    try {
      emit(LoginLoading());
      final result = await authRepo.login(phone: phone, password: password);

      if (result.status || result.statusCode == 200) {
        emit(LoginSuccess(data: result.data, message: result.message));
      } else {
        DriverStatus? driverStatus;
        if (result.data != null && result.data is Map<String, dynamic>) {
          try {
            driverStatus =
                DriverStatus.fromJson(result.data as Map<String, dynamic>);
          } catch (e) {
            driverStatus = null;
          }
        }

        emit(LoginFailure(
          errorMessage: result.message!,
          statusCode: result.statusCode,
          driverStatus: driverStatus,
        ));
      }
    } catch (error) {
      emit(const LoginFailure(
          errorMessage: 'حدث خطأ غير متوقع', statusCode: 500));
    }
  }


  // ─── VERIFY OTP FOR REGISTER ─────────────────────

  Future<void> verifyOtp({
    required String phone,
    required String otp,
  }) async {
    emit(VerifyOtpLoading());

    final result = await authRepo.verifyOtp(phone: phone, otp: otp);

    if (result.status) {
      emit(VerifyOtpSuccess(data: result.data, message: result.message));
    } else {
      emit(VerifyOtpFailure(errorMessage: result.message!));
    }
  }

  // ─── RESEND OTP ──────────────────────────────────

  Future<void> resendOtp({
    required String phone,
  }) async {
    emit(ResendOtpLoading());

    final result = await authRepo.resentOtp(phone: phone);

    if (result.status) {
      emit(ResendOtpSuccess(data: result.data, message: result.message));
    } else {
      emit(ResendOtpFailure(errorMessage: result.message!));
    }
  }

  // ─── RESET PASS OTP ──────────────────────────────────

  Future<void> sendResetPassOtp({
    required String phone,
  }) async {
    emit(ResetPassOtpLoading());

    final result = await authRepo.sendResetPassOtp(phone: phone);
    if (result.status) {
      emit(ResetPassOtpSuccess(data: result.data, message: result.message));
    } else {
      emit(ResetPassOtpFailure(errorMessage: result.message!));
    }
  }

  // ─── RESET PASSWORD ──────────────────────────────

  Future<void> resetPassword({
    required String phone,
    required String password,
    required String confirmPassword,
  }) async {
    emit(ResetPasswordLoading());

    final result = await authRepo.resetPassword(
      phone: phone,
      password: password,
      confirmPassword: confirmPassword,
    );
    if (result.status) {
      emit(ResetPasswordSuccess(data: result.data, message: result.message));
    } else {
      emit(ResetPasswordFailure(errorMessage: result.message!));
    }
  }

  //===== select avatar ======
  void selectAvatar(File selectedImage) {
    avatar = selectedImage;
    emit(SelectImage(image: selectedImage));
  }

//===== set country id ======
  void setCountryId(String selectedCountryId) {
    countryId = selectedCountryId;
    // reset dependent selections
    stateId = null;
    cityId = null;
    emit(SelectCountry(country: selectedCountryId));
  }

//===== set state id ======
  void setStateId(String selectedStateId) {
    stateId = selectedStateId;
    cityId = null;
    emit(SelectState(state: selectedStateId));
  }

//===== set city id ======
  void setCityId(String selectedCityId) {
    cityId = selectedCityId;
    emit(SelectCity(city: selectedCityId));
  }
}
