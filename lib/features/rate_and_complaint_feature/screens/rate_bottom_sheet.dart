import 'package:delivery/core/MainWidgets/MediaUploading/advanced_media_uploader.dart';
import 'package:delivery/core/MainWidgets/dialogs/toast_dialogs.dart';
import 'package:delivery/features/rate_and_complaint_feature/logic/cubit/rating_cubit.dart';
import 'package:delivery/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:delivery/core/utils/app_colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_rating/flutter_rating.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/MainWidgets/textField/text_field_component.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/MainWidgets/Button/app_button.dart';

class RateBottomSheetUI extends StatefulWidget {
  final String? tripId;
  final bool? isFromOrderDetails;

  const RateBottomSheetUI({
    super.key,
    required this.tripId,
    required this.isFromOrderDetails,
  });

  @override
  State<RateBottomSheetUI> createState() => _RateBottomSheetUIState();
}

class _RateBottomSheetUIState extends State<RateBottomSheetUI> {
  late final TextEditingController commentController;
  late final RatingCubit cubit;
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    cubit = context.read<RatingCubit>();
    commentController =
        TextEditingController(text: cubit.ratingComment);
  }

  @override
  void dispose() {
    commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    final storedComment = cubit.ratingComment;
    if (storedComment != commentController.text) {
      commentController.value = commentController.value.copyWith(
        text: storedComment,
        selection: TextSelection.collapsed(offset: storedComment.length),
        composing: TextRange.empty,
      );
    }

    return SingleChildScrollView(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          color: AppColors.whiteColor,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 30),
            _buildHeader(context),
            const SizedBox(height: 10),
            BlocBuilder<RatingCubit, RatingState>(
              builder: (context, state) {
                final ratingCubit = context.read<RatingCubit>();
                return StarRating(
                  size: 50.0,
                  rating: ratingCubit.averageRating,
                  color: AppColors.primaryColor,
                  borderColor: AppColors.white700,
                  allowHalfRating: true,
                  starCount: 5,
                  onRatingChanged: (rating) {
                    ratingCubit.setAverageRating(rating);
                  },
                );
              },
            ),
            const SizedBox(height: 20),

            TextFieldComponent(
              hint: locale.writeYourCommentHere,
              maxLines: 5,
              controller: commentController,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return locale.thisFieldIsRequired;
                }
                return null;
              },
              onChange: (value) {
                cubit.updateRatingComment(value ?? '');
              },
            ),

            const SizedBox(height: 20),
            AdvancedMediaUploader(
              isProfile: false,
              allowMultipleSelection: true,
              onMultipleFilesSelected: (value) {
                cubit.selectRattingImages(value);
              },
              maxImageCount: 4,
              maxFileSizeMB: 3.0,
              allowedExtensions: const ['jpg', 'jpeg', 'png'],
              existingImageUrls: const [],
            ),
            const SizedBox(height: 40),
            BlocConsumer<RatingCubit, RatingState>(
              listener: (context, state) {
                if (state is SubmitRattingSuccess) {
                  Dialogs.showSuccessToast(message: state.message);
                  commentController.clear();
                  cubit.updateRatingComment('');
                  cubit.clearRatingForm();
                  (widget.isFromOrderDetails ?? false)
                      ? context.pop()
                      : context.push(Routes.home);
                }
                if (state is SubmitRattingFailure) {
                  Dialogs.showFailedToast(message: state.error);
                }
              },
              builder: (context, state) {
                return Row(
                  children: [
                    Expanded(
                      child: state is SubmitRattingLoading
                          ? const Center(child: CircularProgressIndicator())
                          : AppButton.build(
                              type: AppButtonType.filled,
                              backgroundColor: AppColors.primaryColor,
                              textColor: AppColors.whiteColor,
                              text: locale.send,
                              onPressed: () {
                                final ratting = cubit.averageRating.toInt();
                                if (commentController.text.isNotEmpty) {
                                  context.read<RatingCubit>().submitRating(
                                        rating: ratting,
                                        comment: commentController.text,
                                        image: cubit.images,
                                        tripId: widget.tripId!,
                                      );
                                }
                              },
                            ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppButton.build(
                        type: AppButtonType.filled,
                        backgroundColor: AppColors.backgroundRed,
                        textColor: AppColors.black,
                        text: locale.later,
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                      ),
                    ),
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

  Widget _buildHeader(BuildContext context) {
    final locale = AppLocalizations.of(context);
    return Text(
      locale.rateTheJourney,
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.titleLarge,
    );
  }
}
