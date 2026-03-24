import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:delivery/features/drawer/my_account/logic/repo/my_account_repo.dart';
import 'package:flutter/material.dart';

import '../../../../../core/helpers/hive_helper.dart';

part 'my_account_state.dart';

class MyAccountCubit extends Cubit<MyAccountState> {
  final MyAccountRepo myaccountrepo;

  MyAccountCubit(this.myaccountrepo) : super(MyAccountInitial());
  File? personalImage;
  int? index = 0;
  // ─── GET PERSONAL INFO ──────────────────────────────────────
  Future<void> getPersonalInfo() async {
    emit(GetPersonalInfoLoading());
    try {
      final response = await myaccountrepo.getPersonalInfo();
      if (response.status && response.data != null) {
        emit(GetPersonalInfoSuccess(
          data: response.data as Map<String, dynamic>,
          message: response.message,
        ));
      } else {
        emit(GetPersonalInfoFailure(
          errorMessage: response.message!,
        ));
      }
    } catch (e) {
      emit(GetPersonalInfoFailure(
        errorMessage: 'خطأ في تحميل البيانات الشخصية: ${e.toString()}',
      ));
    }
  }

  // ─── UPDATE PERSONAL INFO ──────────────────────────────────────
  Future<void> updatePersonalInfo({
    File? avatar,
    String? name,
  }) async {
    emit(UpdatePersonalInfoLoading());
    try {
      final response = await myaccountrepo.updatePersonalInfo(
        avatar: avatar,
        name: name,
      );

      if (response.status) {
        emit(UpdatePersonalInfoSuccess(
          data: response.data as Map<String, dynamic>?,
          message: response.message!,
          statusCode: response.statusCode,
        ));
      } else {
        emit(UpdatePersonalInfoFailure(
          errorMessage: response.message!,
          statusCode: response.statusCode,
        ));
      }
    } catch (e) {
      emit(UpdatePersonalInfoFailure(
        errorMessage: 'خطأ في تحديث البيانات الشخصية: ${e.toString()}',
      ));
    }
  }

  // ─── change password ──────────────────────────────────────

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    emit(ChangePasswordLoading());
    try {
      final response = await myaccountrepo.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
        confirmNewPassword: confirmPassword,
      );
      if (response.status) {
        emit(ChangePasswordSuccess(
            message: response.message, statusCode: response.statusCode));
      } else {
        emit(ChangePasswordFailure(errorMessage: response.message!));
      }
    } catch (e) {
      emit(ChangePasswordFailure(
          errorMessage: 'خطأ في تغيير كلمة المرور: ${e.toString()}'));
    }
  }

  // ─── LOGOUT ──────────────────────────────────────

  Future<void> logout() async {
    emit(LogoutLoading());
    try {
      final response = await myaccountrepo.logout();
      if (response.status) {
        emit(LogoutSuccess(message: response.message));
      } else {
        emit(LogoutFailure(errorMessage: response.message!));
      }
    } catch (e) {
      emit(LogoutFailure(errorMessage: e.toString()));
    }
  }

  // ─── Delete Account ──────────────────────────────────────
  Future<void> deleteAccount({
    required String password,
  }) async {
    emit(LogoutLoading());
    try {
      final response = await myaccountrepo.deleteAccount(password: password);
      if (response.status) {
        emit(LogoutSuccess(message: response.message));
      } else {
        emit(LogoutFailure(errorMessage: response.message!));
      }
    } catch (e) {
      emit(LogoutFailure(errorMessage: e.toString()));
    }
  }

  /// Set personal image
  void setPersonalImage(File file) {
    personalImage = file;
    emit(SelectAvatar(file));
  }

// ─── PERSONAL INFO LOCAL HANDLING ──────────────────────────────
  final formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final nationalID = TextEditingController();
  final countryController = TextEditingController();
  final cityController = TextEditingController();

  String? currentName;
  String? avatar;
  bool _isProfileInitialized = false;

  Future<void> initProfileData() async {
    if (_isProfileInitialized) return;

    // Use sync methods where available for immediate data loading
    nameController.text = HiveHelper.getFullNameSync() ?? '';
    phoneController.text = HiveHelper.getPhone() ?? '';

    // Await async methods
    nationalID.text = (await HiveHelper.getNationalId()) ?? '';
    countryController.text = (await HiveHelper.getCountry()) ?? '';
    cityController.text = (await HiveHelper.getCity()) ?? '';
    avatar = await HiveHelper.getImage();
    currentName = nameController.text;

    _isProfileInitialized = true;
    // Emit state to trigger UI rebuild with loaded data
    emit(ProfileDataInitialized());
  }

  @override
  Future<void> close() {
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    nationalID.dispose();
    countryController.dispose();
    cityController.dispose();
    return super.close();
  }
}
