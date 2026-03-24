import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../utils/app_colors.dart';
import '../Button/app_button.dart';

enum AppDialogExtendedType {
  info,
  warning,
  rating,
  complaint,
  changePassword,
  deleteAccount,
  success,
  payment,
}

class PaymentOption {
  final String label;
  final String assetPath;
  final String value;
  final VoidCallback? onTap; // <-- Add this field

  PaymentOption({
    required this.label,
    required this.assetPath,
    required this.value,
    this.onTap,
  });
}

class AppBottomExtendedDialog {
  static void show({
    required BuildContext context,
    required AppDialogExtendedType type,
    required String title,
    String? description,
    String? imagePath,
    String? textFieldHint,
    Function(String? input, int? rating)? onConfirm,
    required String confirmButtonText,
    required String cancelButtonText,
    List<PaymentOption>? paymentOptions,
  }) {
    final Color primaryColor = {
      AppDialogExtendedType.warning: AppColors.redAlertColor,
      AppDialogExtendedType.deleteAccount: AppColors.redAlertColor,
    }[type] ?? AppColors.primaryColor;

    final TextEditingController controller = TextEditingController();
    int selectedRating = 0;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) {
        return Padding(
          padding: MediaQuery.of(context).viewInsets,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
            child: StatefulBuilder(
              builder: (context, setState) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Align(
                      alignment: Alignment.topRight,
                      child: _buildCloseButton(context),
                    ),
                    if (imagePath != null)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Image.asset(imagePath, height: 80, fit: BoxFit.contain),
                      ),
                    Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    if (type == AppDialogExtendedType.rating)
                      _buildRatingStars(
                        selectedRating: selectedRating,
                        onChanged: (rating) => setState(() => selectedRating = rating),
                      ),
                    if (description != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Text(description, textAlign: TextAlign.center),
                      ),
                    if (_hasInputField(type))
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: _buildInputField(
                          controller: controller,
                          hint: textFieldHint,
                          type: type,
                        ),
                      ),
                    if (type == AppDialogExtendedType.payment)
                      Padding(
                        padding: const EdgeInsets.only(top: 16),
                        child: _buildPaymentOptions(
                          context: context,
                          paymentOptions: paymentOptions ?? [],
                          onConfirm: onConfirm,
                        ),
                      ),
                    if (type != AppDialogExtendedType.payment)
                      const SizedBox(height: 24),
                    if (type != AppDialogExtendedType.payment)
                      _buildDialogButtons(
                        type: type,
                        confirmButtonText: confirmButtonText,
                        cancelButtonText: cancelButtonText,
                        primaryColor: primaryColor,
                        controller: controller,
                        selectedRating: selectedRating,
                        onConfirm: onConfirm,
                        context: context,
                      ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  static bool _hasInputField(AppDialogExtendedType type) {
    return type == AppDialogExtendedType.rating ||
        type == AppDialogExtendedType.complaint ||
        type == AppDialogExtendedType.deleteAccount;
  }

  static Widget _buildCloseButton(BuildContext context) {
    return Container(
      width: 40.w,
      height: 40.h,
      decoration: const BoxDecoration(
        color: AppColors.yellowColor,
        shape: BoxShape.circle,
      ),
      child: IconButton(
        icon: const Icon(Icons.close, color: AppColors.blackColor),
        onPressed: () => Navigator.pop(context),
      ),
    );
  }

  static Widget _buildRatingStars({
    required int selectedRating,
    required ValueChanged<int> onChanged,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        5,
            (index) => IconButton(
          padding: const EdgeInsets.all(4),
          icon: Icon(
            Icons.star_rounded,
            color: index < selectedRating
                ? AppColors.primaryColor
                : AppColors.whiteColor,
            size: 40,
          ),
          onPressed: () => onChanged(index + 1),
        ),
      ),
    );
  }

  static Widget _buildInputField({
    required TextEditingController controller,
    required String? hint,
    required AppDialogExtendedType type,

  }) {
    return TextField(
      controller: controller,
      minLines: type == AppDialogExtendedType.complaint ? 4 : 1,
      maxLines: type == AppDialogExtendedType.complaint ? 6 : 1,
      decoration: InputDecoration(
        hintText: hint ?? (type == AppDialogExtendedType.complaint
            ? "اكتب شكواك هنا..."
            : "اكتب هنا..."),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
      textInputAction: TextInputAction.done,
    );
  }

  static Widget _buildDialogButtons({
    required AppDialogExtendedType type,
    required String confirmButtonText,
    required String cancelButtonText,
    required Color primaryColor,
    required TextEditingController controller,
    required int selectedRating,
    Function(String? input, int? rating)? onConfirm,
    required BuildContext context,
  }) {
    if (type == AppDialogExtendedType.success) {
      return Row(
        children: [
          Expanded(
            child: AppButton.build(
              type: AppButtonType.filled,
              text: confirmButtonText,
              backgroundColor: AppColors.primaryColor,
              textColor: AppColors.blackColor,
              onPressed: () {
                onConfirm?.call(null, null);
                Navigator.pop(context);
              },
            ),
          ),
        ],
      );
    } else {
      return Row(
        children: [
          Expanded(
            child: AppButton.build(
              type: AppButtonType.filled,
              text: confirmButtonText,
              backgroundColor: AppColors.primaryColor,
              textColor: AppColors.blackColor,
              onPressed: () {
                onConfirm?.call(null, null);
                Navigator.pop(context);
              },
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: AppButton.build(
              type: AppButtonType.filled,
              text: confirmButtonText,
              backgroundColor: AppColors.primaryColor,
              textColor:AppColors.blackColor ,
              onPressed:() {
                onConfirm?.call(
                  controller.text.trim(),
                  type == AppDialogExtendedType.rating ? selectedRating : null,
                );
                Navigator.pop(context);
              },
            ),
          ),
        ],
      );
    }
  }

  static Widget _buildPaymentOptions({
    required BuildContext context,
    required List<PaymentOption> paymentOptions,
    Function(String? input, int? rating)? onConfirm,
  }) {
    return Column(
      children: paymentOptions.map((option) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: InkWell(
            onTap: () {
              if (option.onTap != null) {
                option.onTap!(); // Custom navigation action
              }
              onConfirm?.call(option.value, null);
              Navigator.pop(context);
            },
            borderRadius: BorderRadius.circular(12),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: Colors.grey[100],
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Row(
                children: [
                  Image.asset(option.assetPath, height: 32, width: 32),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(option.label, style: const TextStyle(fontSize: 16)),
                  ),
                  const Icon(Icons.chevron_left, color: Colors.grey),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}