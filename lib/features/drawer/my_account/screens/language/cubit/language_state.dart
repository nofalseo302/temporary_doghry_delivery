import 'package:flutter/material.dart';

abstract class LanguageState {
  const LanguageState();
}

class LanguageInitial extends LanguageState {}

class LanguageChanged extends LanguageState {
  final Locale locale;

  const LanguageChanged(this.locale);
}
