import 'dart:io';

import 'package:delivery/features/auth_feature/basic_auth/logic/models/regester_data_model.dart';
import 'package:equatable/equatable.dart';

import '../models/common_model.dart';
import '../models/driver_status_model.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

 /// ─── Initial State ───────────────────
 
class AuthInitial extends AuthState {}

 /// ─── Login States ────────────────────
 
class LoginLoading extends AuthState {}

class LoginSuccess extends AuthState {
  final dynamic data;
  final String? message;

  const LoginSuccess({this.data, this.message});

  @override
  List<Object?> get props => [data, message];
}

class LoginFailure extends AuthState {
  final String errorMessage;
  final int? statusCode;
  final DriverStatus? driverStatus;

  const LoginFailure({
    required this.errorMessage,
    this.statusCode,
    this.driverStatus,
  });

  @override
  List<Object?> get props => [errorMessage, statusCode, driverStatus];
}


 /// ─── Register States ─────────────────
 
class RegisterLoading extends AuthState {}

class RegisterSuccess extends AuthState {
  final String? message;
  final RegisterDataModel data;

  const RegisterSuccess({required this.message,required this.data});

  @override
  List<Object?> get props => [message];
}

class RegisterFailure extends AuthState {
  final String errorMessage;

  const RegisterFailure({required this.errorMessage});

  @override
  List<Object?> get props => [errorMessage];
}


/// ─── Verify OTP (Register) States ───────────

class VerifyOtpLoading extends AuthState {}

class VerifyOtpSuccess extends AuthState {
  final dynamic data;
  final String? message;

  const VerifyOtpSuccess({this.data, this.message});

  @override
  List<Object?> get props => [data, message];
}

class VerifyOtpFailure extends AuthState {
  final String errorMessage;

  const VerifyOtpFailure({required this.errorMessage});

  @override
  List<Object?> get props => [errorMessage];
}

/// ─── Send ResetPass OTP States ───────────────

class ResetPassOtpLoading extends AuthState {}

class ResetPassOtpSuccess extends AuthState {
  final dynamic data;
  final String? message;

  const ResetPassOtpSuccess({this.data, this.message});

  @override
  List<Object?> get props => [data, message];
}

class ResetPassOtpFailure extends AuthState {
  final String errorMessage;

  const ResetPassOtpFailure({required this.errorMessage});

  @override
  List<Object?> get props => [errorMessage];
}



/// ─── Verify OTP (Reset Password) States ─────

class VerifyResetOtpLoading extends AuthState {}

class VerifyResetOtpSuccess extends AuthState {
  final dynamic data;
  final String? message;

  const VerifyResetOtpSuccess({this.data, this.message});

  @override
  List<Object?> get props => [data, message];
}

class VerifyResetOtpFailure extends AuthState {
  final String errorMessage;

  const VerifyResetOtpFailure({required this.errorMessage});

  @override
  List<Object?> get props => [errorMessage];
}


 /// ─── Resend OTP States ───────────────
 
class ResendOtpLoading extends AuthState {}

class ResendOtpSuccess extends AuthState {
  final dynamic data;
  final String? message;

  const ResendOtpSuccess({this.data, this.message});

  @override
  List<Object?> get props => [data, message];
}

class ResendOtpFailure extends AuthState {
  final String errorMessage;

  const ResendOtpFailure({required this.errorMessage});

  @override
  List<Object?> get props => [errorMessage];
}


 /// ─── Reset Password States ───────────
 
class ResetPasswordLoading extends AuthState {}

class ResetPasswordSuccess extends AuthState {
  final dynamic data;
  final String? message;

  const ResetPasswordSuccess({this.data, this.message});

  @override
  List<Object?> get props => [data, message];
}

class ResetPasswordFailure extends AuthState {
  final String errorMessage;

  const ResetPasswordFailure({required this.errorMessage});

  @override
  List<Object?> get props => [errorMessage];
}

// select image state
class SelectImage extends AuthState {
  final File? image;

  const SelectImage({required this.image});
}
// select country
class SelectCountry extends AuthState {
  final String country;

  const SelectCountry({required this.country});

}
// select state
class SelectState extends AuthState {
  final String state;
  const SelectState({required this.state});
}
// select city
class SelectCity extends AuthState {
  final String city;
  const SelectCity({required this.city});
}