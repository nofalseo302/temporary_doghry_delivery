import 'package:delivery/core/MainWidgets/AppBar/custom_app_bar.dart';
import 'package:delivery/core/MainWidgets/Button/app_button.dart';
import 'package:delivery/core/MainWidgets/MediaUploading/advanced_media_uploader.dart';
import 'package:delivery/core/MainWidgets/dialogs/toast_dialogs.dart';
import 'package:delivery/core/MainWidgets/textField/text_field_component.dart';
import 'package:delivery/core/utils/app_styles.dart';
import 'package:delivery/features/drawer/my_account/logic/cubit/my_account_cubit.dart';
import 'package:delivery/l10n/app_localizations.dart';
import 'package:delivery/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:delivery/core/utils/app_colors.dart';
import 'package:go_router/go_router.dart';
import '../widget/update_confirmation_dialog.dart';

class EditProfileScreenUI extends StatelessWidget {
  const EditProfileScreenUI({super.key});

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context);
    final cubit = context.read<MyAccountCubit>();

    // Initialize profile data once
    WidgetsBinding.instance.addPostFrameCallback((_) {
      cubit.initProfileData();
    });

    return BlocConsumer<MyAccountCubit, MyAccountState>(
      listener: (context, state) {
        if (state is UpdatePersonalInfoLoading) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (_) => const Center(
              child: CircularProgressIndicator(
                color: AppColors.primaryColor,
              ),
            ),
          );
        } else if (state is UpdatePersonalInfoSuccess) {
          Navigator.of(context, rootNavigator: true).pop();
          Dialogs.showSuccessToast(message: state.message!);
        } else if (state is UpdatePersonalInfoFailure) {
          Navigator.of(context, rootNavigator: true).pop();
          Dialogs.showFailedToast(message: state.errorMessage);
        }
      },
      buildWhen: (previous, current) {
        return current is UpdatePersonalInfoLoading ||
            current is UpdatePersonalInfoSuccess ||
            current is UpdatePersonalInfoFailure ||
            current is SelectAvatar ||
            current is ProfileDataInitialized;
      },
      builder: (context, state) {
        return Scaffold(
          appBar: PreferredSize(
            preferredSize: Size.fromHeight(70.h),
            child: CustomAppBar(title: locale.personalData),
          ),
          body: Form(
            key: cubit.formKey,
            child: Column(
              children: [
                Container(
                  height: 8.h,
                  color: AppColors.lightGray,
                ),

                SingleChildScrollView(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 16).r,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: SizedBox(
                          width: 120.w,
                          height: 120.w,
                          child: AdvancedMediaUploader(
                            isProfile: true,
                            allowMultipleSelection: false,
                            onFileSelected: (value) {
                              if (value != null) cubit.setPersonalImage(value);
                            },
                            existingImageUrl: cubit.avatar,
                          ),
                        ),
                      ),
                      30.verticalSpace,
                      _buildLabel(locale.fullName),
                      TextFieldComponent(
                        hint: locale.enterName,
                        controller: cubit.nameController,
                        validator: (value) => value == null || value.isEmpty
                            ? locale.nameMustBeEntered
                            : null,
                      ),
                      20.verticalSpace,
                      _buildLabel(locale.phoneNumber),
                      TextFieldComponent(
                        hint: locale.phoneNumber,
                        controller: cubit.phoneController,
                        isReadOnly: true,
                      ),
                      20.verticalSpace,
                    ],
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: Padding(
            padding: const EdgeInsets.all(20).r,
            child: AppButton.build(
              type: AppButtonType.filled,
              textColor: AppColors.white500,
              backgroundColor: AppColors.primaryColor,
              text: locale.saveUpdate,
              onPressed: () {
                final newName = cubit.nameController.text.trim();
                final hasNameChanged = cubit.currentName?.trim() != newName;
                final hasImageChanged = cubit.personalImage != null;

                if (hasNameChanged || hasImageChanged) {
                  if (!cubit.formKey.currentState!.validate()) return;

                  UpdateConfirmationDialog.show(
                    context,
                    onConfirmed: () {
                      cubit.updatePersonalInfo(
                        name: newName,
                        avatar: cubit.personalImage,
                      );
                    },
                  );
                } else {
                  Dialogs.showFailedToast(message: locale.noChangesMadeToSave);
                }
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.r),
      child: Text(
        text,
        style: AppStyles.font16w600.copyWith(
          color: AppColors.black500,
        ),
      ),
    );
  }
}
