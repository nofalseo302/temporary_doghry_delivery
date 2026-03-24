import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:delivery/features/rate_and_complaint_feature/logic/repo/rating_repo.dart';
import 'package:meta/meta.dart';

part 'rating_state.dart';

class RatingCubit extends Cubit<RatingState> {
  RatingRepo rateAndComplaintRepo;

  RatingCubit(this.rateAndComplaintRepo) : super(ReteandcomplaintInitial());
  List<File> images = [];
  double averageRating = 0.0;
  String ratingComment = '';

  // submit rating
  Future<void> submitRating({
    required int rating,
    required String comment,
    List<File>? image,
    required String tripId,
  }) async {
    emit(SubmitRattingLoading());
    try {
      final result = await rateAndComplaintRepo.submitRating(
        tripId: tripId,
        rating: rating,
        comment: comment,
        image: image,
      );
      if (result.status) {
        clearRatingForm();
        emit(SubmitRattingSuccess(
            message: result.message!));
      } else {
        emit(SubmitRattingFailure(
            error: result.message!));
      }
    } catch (e) {
      emit(SubmitRattingFailure(error: e.toString()));
    }
  }

  // submit complaint
  Future<void> submitComplaint({
    required String tripId,
    required String description,
    List<File>? image,
    String? successMessage,
    String? failureMessage,
  }) async {
    emit(SubmitComplaintLoading());
    try {
      final result = await rateAndComplaintRepo.submitComplaint(
        tripId: tripId,
        description: description,
        image: image,
      );
      if (result.status) {
        emit(SubmitComplaintSuccess(
            message: result.message!));
      } else {
        emit(SubmitComplaintFailure(
            error: result.message!));
      }
    } catch (e) {
      emit(SubmitComplaintFailure(error: e.toString()));
    }
  }

  void selectComplaintImages(List<File> files) {
    images = files;
    emit(SelectFilesSuccess(images));
  }
  void selectRattingImages(List<File> files) {
    images = files;
    emit(SelectFilesSuccess(images));
  }

  void setAverageRating(double rating) {
    averageRating = rating;
    emit(SelectRateSuccess(averageRating));
  }

  void updateRatingComment(String comment) {
    ratingComment = comment;
  }

  void clearRatingForm() {
    images = [];
    averageRating = 0.0;
    ratingComment = '';
  }
}
