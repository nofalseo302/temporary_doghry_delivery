import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:delivery/core/utils/assets.dart';
import 'package:delivery/core/utils/app_colors.dart';

import 'text_field_component.dart';
import '../../utils/app_styles.dart';
import '../../../l10n/app_localizations.dart';

class TextFieldBuilder extends StatefulWidget {
  final String title;
  final bool isPassword;
  final TextInputType keyboardType;
  final bool isPhone;
  final bool isDatePicker;
  final Function(String)? datePickerFunction;
  final TextEditingController? controller;
  final TextEditingController? countryController;
  final Color? bgColor;
  final int? maxLines;
  final bool? readOnly;
  final bool? isId;
  final String? Function(String?)? validator;
  final List<TextInputFormatter>? inputFormatters;
  final bool showTitle;

  const TextFieldBuilder({
    super.key,
    required this.title,
    this.isPassword = false,
    this.countryController,
    this.keyboardType = TextInputType.text,
    this.isPhone = false,
    this.isDatePicker = false,
    this.maxLines = 1,
    this.isId = false,
    this.controller,
    this.datePickerFunction,
    this.bgColor,
    this.readOnly,
    this.validator,
    this.inputFormatters,
    this.showTitle = true,
  });

  @override
  State<TextFieldBuilder> createState() => _TextFieldBuilderState();
}

class _TextFieldBuilderState extends State<TextFieldBuilder> {
  String? _errorText;
  bool _hasInteracted = false;

  @override
  void initState() {
    super.initState();
    widget.controller?.addListener(_validateField);
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_validateField);
    super.dispose();
  }

  void _validateField() {
    if (!_hasInteracted) {
      setState(() {
        _hasInteracted = true;
      });
    }

    if (_hasInteracted) {
      setState(() {
        _errorText = _getValidationError();
      });
    }
  }

  String? _getValidationError() {
    final locale = AppLocalizations.of(context);
    final value = widget.controller?.text;

    if (widget.isPhone) {
      if (value == null || value.isEmpty) {
        return locale.phoneNumberMustBeEntered;
      }

      if (value.length != 11) {
        return locale.must_be_11_digits;
      }

      if (!value.startsWith('010') &&
          !value.startsWith('011') &&
          !value.startsWith('012') &&
          !value.startsWith('015')) {
        return locale.phone_number_invalid;
      }
    } else if (widget.validator != null) {
      return widget.validator!(value);
    } else if (widget.isPassword) {
      return _validatePassword(value, locale);
    } else {
      if (value == null || value.isEmpty) {
        return locale.requiredField;
      }
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.showTitle) ...[
              Text(widget.title,
                  style:
                  AppStyles.font16w500.copyWith(color: AppColors.black500)),
              16.verticalSpace,
            ],
            widget.isPhone
                ? TextFieldComponent(
              hint: widget.title,
              controller: widget.controller,
              keyboardType: TextInputType.phone,
              maxLength: 11,
              validator: null, // Remove validator from component
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(11),
                _EgyptianPhoneFormatter(),
              ],
              onChange: (value) {
                widget.countryController?.text = '20';
              },
            )
                : TextFieldComponent(
              hint: widget.title,
              validator: null, // Remove validator from component
              inputFormatters: [
                ...widget.inputFormatters ?? [],
              ],
              fillColor: widget.bgColor,
              isReadOnly: widget.readOnly ?? false,
              keyboardType: widget.keyboardType,
              maxLines: widget.maxLines,
              maxLength: widget.isId == true ? 14 : null,
              hasShowPasswordIcon: widget.isPassword,
              controller: widget.controller,
              suffixIcon: widget.isDatePicker
                  ? Padding(
                padding: const EdgeInsets.all(12.0),
                child: SvgPicture.asset(
                  Assets.calender,
                  colorFilter: const ColorFilter.mode(
                    AppColors.primaryColor,
                    BlendMode.srcIn,
                  ),
                ),
              )
                  : null,
              onPress: !widget.isDatePicker
                  ? null
                  : () {
                showDatePicker(
                  context: context,
                  firstDate:
                  DateTime.now().add(const Duration(days: 1)),
                  lastDate: DateTime.now()
                      .add(const Duration(days: 365 * 15)),
                ).then(
                      (value) {
                    if (value != null) {
                      final formattedDate =
                      DateFormat('yyyy-MM-dd').format(value);
                      widget.datePickerFunction!(formattedDate);
                    }
                  },
                );
              },
            ),
            // Validation error below the text field
            if (_hasInteracted && _errorText != null) ...[
              8.verticalSpace,
              Padding(
                padding: const EdgeInsets.only(left: 4, right: 4),
                child: Text(
                  _errorText!,
                  style: AppStyles.font13w400.copyWith(
                    color: Colors.red.shade700,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Password validation method
  String? _validatePassword(String? value, AppLocalizations locale) {
    if (value == null || value.isEmpty) {
      return locale.passwordMustBeEntered;
    }

    if (value.length < 8) {
      return locale.passwordMustBeAtEightCharacters;
    }

    // Check for uppercase letter
    // if (!RegExp(r'[A-Z]').hasMatch(value)) {
    //   return locale.passwordUppercaseError;
    // }

    // Check for lowercase letter
    // if (!RegExp(r'[a-z]').hasMatch(value)) {
    //   return locale.passwordLowercaseError;
    // }

    // // Check for number
    // if (!RegExp(r'[0-9]').hasMatch(value)) {
    //   return locale.passwordNumberError;
    // }

    // // Check for special character
    // if (!RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(value)) {
    //   return locale.passwordSpecialCharError;
    // }

    return null;
  }
}

// Custom formatter for Egyptian phone numbers
class _EgyptianPhoneFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue,
      TextEditingValue newValue,
      ) {
    final text = newValue.text;

    // If the text is empty, return as is
    if (text.isEmpty) {
      return newValue;
    }

    // Only allow digits
    if (!RegExp(r'^[0-9]*$').hasMatch(text)) {
      return oldValue;
    }

    // If length exceeds 11, don't allow
    if (text.length > 11) {
      return oldValue;
    }

    // If the first digit is not 0, add 0 at the beginning
    String formattedText = text;
    if (text.isNotEmpty && !text.startsWith('0')) {
      formattedText = '0$text';
    }

    // If length exceeds 11 after adding 0, truncate
    if (formattedText.length > 11) {
      formattedText = formattedText.substring(0, 11);
    }

    // Check if starts with valid Egyptian mobile prefixes
    if (formattedText.length >= 3) {
      final prefix = formattedText.substring(0, 3);
      if (prefix != '010' &&
          prefix != '011' &&
          prefix != '012' &&
          prefix != '015') {
        // If invalid prefix, only allow if it's a partial valid prefix
        if (formattedText.length == 1 && formattedText == '0') {
          // Allow just '0'
        } else if (formattedText.length == 2 && formattedText == '01') {
          // Allow '01'
        } else if (formattedText.length == 3) {
          // If 3 digits but invalid prefix, revert to old value
          return oldValue;
        } else {
          // For longer invalid prefixes, revert
          return oldValue;
        }
      }
    }

    return TextEditingValue(
      text: formattedText,
      selection: TextSelection.collapsed(offset: formattedText.length),
    );
  }
}
