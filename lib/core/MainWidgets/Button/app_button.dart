import 'package:delivery/core/MainWidgets/Button/rounded_button.dart';
import 'package:flutter/material.dart';

import 'filled_button_widget.dart';
import 'outline_button_widget.dart';

enum AppButtonType {
  filled,
  rounded,
  outline,
}

class AppButton {
  static Widget build({
    required AppButtonType type,
    required String text,
    required VoidCallback onPressed,
    required Color backgroundColor,
    required Color textColor,
    Color? outlineColor,
  }) {
    switch (type) {
      case AppButtonType.filled:
        return FilledButtonWidget(
          text: text,
          backgroundColor: backgroundColor,
          textColor: textColor,
          onPressed: onPressed,
        );
      case AppButtonType.rounded:
        return RoundedButtonWidget(
          text: text,
          backgroundColor: backgroundColor,
          textColor: textColor,
          onPressed: onPressed,
        );
      case AppButtonType.outline:
        return OutlineButtonWidget(
          text: text,
          color: outlineColor ?? textColor,
          onPressed: onPressed,
        );
    }
  }
}
