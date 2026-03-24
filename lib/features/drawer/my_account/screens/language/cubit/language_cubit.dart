import 'package:bloc/bloc.dart';
import 'package:delivery/core/helpers/hive_helper.dart';
import 'package:flutter/material.dart';

import 'language_state.dart';

class LanguageCubit extends Cubit<LanguageState> {
  LanguageCubit() : super(LanguageInitial());

  Future<void> loadSavedLanguage() async {
    final langCode = HiveHelper.getLanguage() ?? 'ar';
    emit(LanguageChanged(Locale(langCode)));
  }

  Future<void> changeLanguage(String langCode) async {
    await HiveHelper.setLanguage(langCode);
    emit(LanguageChanged(Locale(langCode)));
  }

  String getCurrentLanguage() {
    return HiveHelper.getLanguage() ?? 'ar';
  }
}
