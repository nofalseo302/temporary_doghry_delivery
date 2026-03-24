import 'package:delivery/core/utils/app_colors.dart';
import 'package:delivery/core/utils/app_styles.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomDropDownFormField extends StatefulWidget {
  const CustomDropDownFormField({
    super.key,
    required this.items,
    required this.onChanged,
    this.value,
    this.icon,
    this.hintText,
    this.labelText,
    this.validator,
    this.fillColor,
    this.contentPadding,
  });

  final List<DropdownMenuItem>? items;
  final void Function(dynamic)? onChanged;
  final dynamic value;
  final Widget? icon;
  final String? hintText;
  final String? labelText;
  final String? Function(dynamic)? validator;
  final Color? fillColor;
  final EdgeInsets? contentPadding;

  @override
  State<CustomDropDownFormField> createState() => _CustomDropDownFormFieldState();
}

class _CustomDropDownFormFieldState extends State<CustomDropDownFormField> {
  String? _errorText;
  bool _hasInteracted = false;

  void _validateField(dynamic value) {
    if (!_hasInteracted) {
      setState(() {
        _hasInteracted = true;
      });
    }

    if (_hasInteracted && widget.validator != null) {
      setState(() {
        _errorText = widget.validator!(value);
      });
    }
  }

  @override
  void didUpdateWidget(CustomDropDownFormField oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Validate when value changes
    if (oldWidget.value != widget.value) {
      _validateField(widget.value);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(
              color: AppColors.black.withOpacity(0.15),
              blurRadius: 8,
            ),
            ],
          ),
          child: DropdownButtonFormField2(
            items: widget.items,
            value: widget.value,
            hint: Text(
              widget.hintText ?? 'select',
              style: AppStyles.font14w400.copyWith(color: AppColors.iconGrey),
            ),
            onChanged: (value) {
              _validateField(value);
              if (widget.onChanged != null) {
                widget.onChanged!(value);
              }
            },
            validator: null, // Remove validator from the field itself
            isExpanded: true,
            style: AppStyles.font14w600.copyWith(
              color: AppColors.blackColor,
            ),
            iconStyleData: IconStyleData(
              icon: widget.icon ??
                  const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 24,
                  ),
              openMenuIcon: const Icon(
                Icons.keyboard_arrow_up,
                color: AppColors.primaryColor,
              ),
            ),
            decoration: InputDecoration(
              isDense: true,
              contentPadding: EdgeInsets.all(15).r,
              filled: true,
              fillColor: widget.fillColor ?? AppColors.whiteColor,
              hintStyle: AppStyles.font14w600.copyWith(
                color: AppColors.blackColor,
              ),
              labelStyle: AppStyles.font14w600.copyWith(
                color: AppColors.blackColor,
              ),
              errorStyle: const TextStyle(height: 0, fontSize: 0), // Hide default error
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10).r,
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10).r,
                borderSide: BorderSide.none,
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10).r,
                borderSide: BorderSide.none,
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10).r,
                borderSide: BorderSide.none,
              ),
            ),
            dropdownStyleData: DropdownStyleData(
              elevation: 3,
              maxHeight: 250,
              padding: const EdgeInsets.symmetric(vertical: 8).r,
              decoration: BoxDecoration(
                color: AppColors.whiteColor,
                borderRadius: BorderRadius.circular(10).r,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.black.withOpacity(0.2),
                    blurRadius: 4,
                  ),
                ],
              ),
            ),
            menuItemStyleData: MenuItemStyleData(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12).r,
              height: 48.h,
            ),
          ),
        ),
        // Validation error below the dropdown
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
    );
  }
}