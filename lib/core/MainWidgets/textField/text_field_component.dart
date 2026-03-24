import 'package:delivery/core/utils/app_styles.dart';
import 'package:delivery/core/utils/assets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:delivery/core/utils/app_colors.dart';

class TextFieldComponent extends StatefulWidget {
  TextFieldComponent({
    super.key,
    this.controller,
    this.validator,
    this.borderColor,
    this.onChange,
    this.onSubmit,
    this.onPress,
    this.inputFormatters = const [],
    this.suffixIcon,
    this.keyboardType,
    this.textStyle,
    this.focusNode,
    this.onTapWhileTextFieldIsEnabled,
    this.hintTextStyle,
    this.prefixIcon,
    this.fillColor,
    this.maxLines,
    this.maxLength,
    this.isReadOnly = false,
    this.radius = 10.0,
    this.hasShowPasswordIcon = false,
    this.textAlign = TextAlign.start,
    this.label,
    required this.hint,
  }) {
    fillColor ?? const Color(0xfff10f10f10);
    textStyle ?? const TextStyle(color: AppColors.blackColor);
    hintTextStyle ?? const TextStyle(color: AppColors.textDarkGreyColor);
  }

  late String? label;
  late TextEditingController? controller;
  late String? Function(String? value)? validator;
  late Function(String? value)? onSubmit;
  late Function(String? value)? onChange;
  late Function? onTapWhileTextFieldIsEnabled;
  late Function? onPress;
  late Widget? suffixIcon, prefixIcon;
  late FocusNode? focusNode;
  late TextStyle? textStyle, hintTextStyle;
  late TextInputType? keyboardType;
  late Color? fillColor;
  final bool hasShowPasswordIcon;
  final bool isReadOnly;
  final String hint;
  final int? maxLines, maxLength;
  final double? radius;
  final TextAlign textAlign;
  Color? borderColor;
  final List<TextInputFormatter> inputFormatters;

  @override
  State<TextFieldComponent> createState() => _TextFieldComponentState();
}

class _TextFieldComponentState extends State<TextFieldComponent> {
  late bool changeObsecureStatus;

  @override
  void initState() {
    super.initState();
    if (widget.isReadOnly) {
      widget.fillColor = const Color(0xffF4F4F4);
      widget.borderColor = const Color(0xffF4F4F4);
    }
    changeObsecureStatus = widget.hasShowPasswordIcon;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (widget.onPress != null) {
          widget.onPress!();
        }
      },
      child: ClipRect(
        clipBehavior: Clip.none,
        child: Container(
          decoration: BoxDecoration(boxShadow: [
            BoxShadow(
              color: AppColors.black.withOpacity(0.15),
              blurRadius: 8,
            ),
          ]),
          child: TextField(
            readOnly: widget.isReadOnly,
            inputFormatters: widget.inputFormatters,
            focusNode: widget.focusNode,
            textAlign: widget.textAlign,
            keyboardType: widget.keyboardType,
            maxLines: widget.maxLines ?? 1,
            maxLength: widget.maxLength,
            controller: widget.controller,
            onTap: () {
              if (widget.onTapWhileTextFieldIsEnabled != null) {
                widget.onTapWhileTextFieldIsEnabled!();
              }
            },
            onSubmitted: (value) {
              if (widget.onSubmit != null) {
                widget.onSubmit!(value);
              }
            },
            onChanged: (value) {
              if (widget.onChange != null) {
                widget.onChange!(value);
              }
            },
            obscureText: changeObsecureStatus,
            obscuringCharacter: '*',
            style: widget.textStyle,
            decoration: InputDecoration(
              counterText: '',
              labelStyle: Theme.of(context).inputDecorationTheme.labelStyle,
              labelText: widget.label?.isNotEmpty == true ? widget.label : null,
              enabled: !(widget.onPress != null),
              suffixIcon: widget.suffixIcon ??
                  (widget.hasShowPasswordIcon
                      ? IconButton(
                          onPressed: () {
                            setState(() {
                              changeObsecureStatus = !changeObsecureStatus;
                            });
                          },
                          icon: SvgPicture.asset(
                            changeObsecureStatus ? Assets.eyeOff : Assets.eyeOn,
                            height: 20,
                            width: 20,
                            fit: BoxFit.cover,
                            colorFilter: const ColorFilter.mode(
                              AppColors.primaryColor2,
                              BlendMode.srcIn,
                            ),
                          ),
                        )
                      : null),
              contentPadding: const EdgeInsets.all(15),
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(widget.radius ?? 10),
                  borderSide: BorderSide.none),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none),
              focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none),
              disabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none),
              errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none),
              focusedErrorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none),
              prefixIcon: widget.prefixIcon,
              filled: true,
              fillColor: AppColors.backgroundColor,
              hintText: widget.hint,
              hintStyle: AppStyles.font13w400.copyWith(
                color: AppColors.iconGrey,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
