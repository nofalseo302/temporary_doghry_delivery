part of 'rating_cubit.dart';

@immutable
sealed class RatingState {}

final class ReteandcomplaintInitial extends RatingState {}

// submitting state
final class SubmitRattingLoading extends RatingState {}
final class SubmitRattingSuccess extends RatingState {
  final String message;
  SubmitRattingSuccess({required this.message});
}
final class SubmitRattingFailure extends RatingState {
  final String error;
  SubmitRattingFailure({required this.error});
}
//submitting complaint state
final class SubmitComplaintLoading extends RatingState {}
final class SubmitComplaintSuccess extends RatingState {
  final String message;
  SubmitComplaintSuccess({required this.message});
}
final class SubmitComplaintFailure extends RatingState {
  final String error;
  SubmitComplaintFailure({required this.error});
}
// select files
final class SelectFilesSuccess extends RatingState {
  final List<File>? files;
  SelectFilesSuccess(this.files);
}
// select rate
final class SelectRateSuccess extends RatingState {
  final double rate;
  SelectRateSuccess(this.rate);
}