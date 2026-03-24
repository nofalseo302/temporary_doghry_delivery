
import 'package:delivery/core/MainWidgets/Button/app_button.dart';
import 'package:delivery/core/MainWidgets/dialogs/toast_dialogs.dart';
import 'package:delivery/features/rate_and_complaint_feature/logic/cubit/rating_cubit.dart';
import 'package:flutter/material.dart';
import 'package:delivery/core/utils/app_colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/MainWidgets/MediaUploading/advanced_media_uploader.dart';
import '../../../../core/MainWidgets/textField/text_field_component.dart';
import '../../../../core/utils/app_styles.dart';
import '../../../../l10n/app_localizations.dart';

class ComplaintBottomSheet extends StatelessWidget {
  const ComplaintBottomSheet({super.key, required this.tripId});

  final String tripId;

  @override
  Widget build(BuildContext context) {
    final TextEditingController complaintCtrl = TextEditingController();
    final locale = AppLocalizations.of(context);
    final cubit = context.read<RatingCubit>();
    return SingleChildScrollView(
      child: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          color: AppColors.whiteColor,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        padding: const EdgeInsets.only(top: 0, left: 20, right: 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            const SizedBox(height: 30),
            Text(
              locale.submitAComplaint,
              textAlign: TextAlign.center,
              style: AppStyles.font16w600,
            ),
            const SizedBox(height: 20),
            TextFieldComponent(
              hint: locale.writeYourCommentHere,
              maxLines: 5,
              controller: complaintCtrl,
              validator: (_) => null,
            ),
            const SizedBox(height: 20),
            AdvancedMediaUploader(
              isProfile: false,
              allowMultipleSelection: true,
              onMultipleFilesSelected: (value) {
                cubit.selectComplaintImages(value);
              },
              maxImageCount: 4,
              maxFileSizeMB: 3.0,
              allowedExtensions: const ['jpg', 'jpeg', 'png'],
              existingImageUrls: const [],
            ),
            const SizedBox(height: 40),
            BlocConsumer<RatingCubit, RatingState>(
              listener: (context, state) {
                if (state is SubmitComplaintSuccess) {
                  Dialogs.showSuccessToast(message: state.message);
                  context.pop();
                }
                if (state is SubmitComplaintFailure) {
                  Dialogs.showFailedToast(message: state.error);
                }
              },
              builder: (context, state) {
                return Row(
                  children: [
                    Expanded(
                      child: state is SubmitComplaintLoading
                          ? const Center(child: CircularProgressIndicator())
                          : AppButton.build(
                        type: AppButtonType.filled,
                              backgroundColor: AppColors.primaryColor,
                              textColor: AppColors.white700,
                              text: locale.send,
                              onPressed: () {
                                context.read<RatingCubit>().submitComplaint(
                                      tripId: tripId,
                                      description: complaintCtrl.text,
                                      image: cubit.images,
                                      successMessage:
                                          locale.complaintSubmittedSuccessfully,
                                      failureMessage:
                                          locale.failedToSubmitComplaint,
                                    );
                              },
                            ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppButton.build(
                          type: AppButtonType.filled,
                          backgroundColor: AppColors.backgroundRed,
                          textColor: AppColors.primaryColor,
                          text: locale.later,
                          onPressed: () {
                            context.pop();
                          }),
                    )
                  ],
                );
              },
            ),
            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }
}
