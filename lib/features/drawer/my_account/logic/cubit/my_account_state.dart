part of 'my_account_cubit.dart';

@immutable
sealed class MyAccountState {}

final class MyAccountInitial extends MyAccountState {}
/// -── change password status ─────────────
class ChangePasswordLoading extends MyAccountState {}

class ChangePasswordSuccess extends MyAccountState {
  final String? message;
  final int? statusCode;
  ChangePasswordSuccess({required this.message, required this.statusCode});
}

class ChangePasswordFailure extends MyAccountState {
  final String errorMessage;
  ChangePasswordFailure({required this.errorMessage});
}

/// -── get personal info status ─────────────
class GetPersonalInfoLoading extends MyAccountState {}

class GetPersonalInfoSuccess extends MyAccountState {
  final Map<String, dynamic> data;
  final String? message;

  GetPersonalInfoSuccess({required this.data, this.message});
}

class GetPersonalInfoFailure extends MyAccountState {
  final String errorMessage;

  GetPersonalInfoFailure({required this.errorMessage});
}

/// -── update personal info status ─────────────
class UpdatePersonalInfoLoading extends MyAccountState {}

class UpdatePersonalInfoSuccess extends MyAccountState {
  final Map<String, dynamic>? data;
  final String? message;
  final int? statusCode;

  UpdatePersonalInfoSuccess({this.data, this.message, this.statusCode});
}

class UpdatePersonalInfoFailure extends MyAccountState {
  final String errorMessage;
  final int? statusCode;

  UpdatePersonalInfoFailure({required this.errorMessage, this.statusCode});
}

/// -── logout ─────────────
class LogoutLoading extends MyAccountState {}

class LogoutSuccess extends MyAccountState {
  final String? message;
  LogoutSuccess({this.message});
}

class LogoutFailure extends MyAccountState {
  final String errorMessage;
  LogoutFailure({required this.errorMessage});
}

class SelectAvatar extends MyAccountState {
  final File avatar;
  SelectAvatar(this.avatar);
}

class ProfileDataInitialized extends MyAccountState {
  ProfileDataInitialized();
}
