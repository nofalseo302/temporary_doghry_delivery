part of 'info_screens_cubit.dart';

@immutable
sealed class InfoScreensState {}

final class InfoScreensInitial extends InfoScreensState {}

// get Privacy Policy
final class GetPoliciesAndTermsLoading extends InfoScreensState {}
final class GetPoliciesAndTermsSuccess extends InfoScreensState {
  final String message;
  final List<PrivacyItem> content;

  GetPoliciesAndTermsSuccess({required this.message, required this.content});
}
final class GetPoliciesAndTermsFailure extends InfoScreensState {
  final String message;

  GetPoliciesAndTermsFailure({required this.message});
}

// get About Seda
final class GetAboutSedaLoading extends InfoScreensState {}
final class GetAboutSedaSuccess extends InfoScreensState {
  final String message;
  final AboutSedaModel content;
  GetAboutSedaSuccess({required this.message, required this.content});
}
final class GetAboutSedaFailure extends InfoScreensState {
  final String message;
  GetAboutSedaFailure({required this.message});
}

// get Notifications
final class GetNotificationsLoading extends InfoScreensState {
  final bool isLoadingMore;
  GetNotificationsLoading({this.isLoadingMore = false});
}
final class GetNotificationsSuccess extends InfoScreensState {
  final String message;
  final List<NotificationsModel> notifications;
  final PaginationMetadata? pagination;
  final bool isLoadingMore;
  GetNotificationsSuccess({
    required this.message,
    required this.notifications,
    this.pagination,
    this.isLoadingMore = false,
  });
}
final class GetNotificationsFailure extends InfoScreensState {
  final String message;
  final bool isLoadingMore;
  GetNotificationsFailure({required this.message, this.isLoadingMore = false});
}

// get Problem Types
final class GetProblemsLoading extends InfoScreensState {}
final class GetProblemsSuccess extends InfoScreensState {
  final String message;
  final List<ProblemType> content;
  GetProblemsSuccess({required this.message, required this.content});
}
final class GetProblemsFailure extends InfoScreensState {
  final String message;
  GetProblemsFailure({required this.message});
}

// contact us
final class ContactUsLoading extends InfoScreensState {}
final class ContactUsSuccess extends InfoScreensState {
  final String message;
  ContactUsSuccess({required this.message});
}
final class ContactUsFailure extends InfoScreensState {
  final String message;
  ContactUsFailure({required this.message});
}

// select image state
final class SelectImage extends InfoScreensState {
  final File image;
  SelectImage({required this.image});
}
// select problem type
final class SelectProblemType extends InfoScreensState {
  final String problemTypeId;
  final String problemTypeName;
  SelectProblemType({required this.problemTypeId, required this.problemTypeName});
}
