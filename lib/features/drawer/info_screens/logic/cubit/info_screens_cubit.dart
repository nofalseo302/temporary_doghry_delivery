import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';

import '../models/about_seda_model.dart';
import '../models/notifications_model.dart';
import '../models/privacy_policy_model.dart';
import '../models/problems_type.dart';
import '../repo/info_screens_repo.dart';
import '../../../chat_feature/logic/models/pagination_metadata.dart';

part 'info_screens_state.dart';

class InfoScreensCubit extends Cubit<InfoScreensState> {
  final InfoScreensRepo infoScreensRepo;

  InfoScreensCubit(this.infoScreensRepo) : super(InfoScreensInitial());
  File? attachment;
  String? problemTypeId;
  String? problemName;
  List<ProblemType> problemTypes = []; // Store problem types for dropdown

  // Form and controllers for contact us screen
  final formKey = GlobalKey<FormState>();
  final otherProblemController = TextEditingController();
  final descriptionController = TextEditingController();

  // Notifications pagination variables
  List<NotificationsModel> _allNotifications = [];
  PaginationMetadata? _notificationsPagination;
  int _currentNotificationsPage = 1;
  bool _isLoadingMoreNotifications = false;

  void selectImage(File file) {
    attachment = file;
    emit(SelectImage(image: file));
  }
  void selectProblemType(String id, String name) {
    problemName = name;
    problemTypeId = id;
    emit(SelectProblemType(problemTypeId: id,problemTypeName: name));
  }
  // Get Privacy Policy or Terms and Conditions
  Future<void> getPrivacyOrTerms({
    required String type,
  }) async {
    emit(GetPoliciesAndTermsLoading());
    try {
      final response = await infoScreensRepo.getPrivacyAndTerms(type: type);
      if (response.status && response.data != null) {
        if (response.data['items'] != null) {
          final items = (response.data['items'] as List)
              .map((item) => PrivacyItem.fromJson(item as Map<String, dynamic>))
              .toList();

          emit(GetPoliciesAndTermsSuccess(
              message: response.message!, content: items));
        }
      } else {
        emit(GetPoliciesAndTermsFailure(message: response.message!));
      }
    } catch (e) {
      emit(GetPoliciesAndTermsFailure(message: 'Exception: $e'));
    }
  }

// Get About Seda
  Future<void> getAboutSeda() async {
    emit(GetAboutSedaLoading());
    try {
      final response = await infoScreensRepo.getAboutUs();
      if (response.status && response.data != null) {
        final aboutSedaModel = AboutSedaModel.fromJson(response.data);

        emit(GetAboutSedaSuccess(
            message: response.message!, content: aboutSedaModel));
      } else {
        emit(GetAboutSedaFailure(message: response.message!));
      }
    } catch (e) {
      emit(GetAboutSedaFailure(message: 'Exception: $e'));
    }
  }

  // Get Problem Types
  Future<void> getProblemTypes() async {
    emit(GetProblemsLoading());
    try {
      final response = await infoScreensRepo.getProblemTypes();
      if (response.status && response.data != null) {
        problemTypes = (response.data as List)
            .map((item) => ProblemType.fromJson(item as Map<String, dynamic>))
            .toList();

        emit(GetProblemsSuccess(
            message: response.message!, content: problemTypes));
      } else {
        emit(GetProblemsFailure(message: response.message!));
      }
    } catch (e) {
      emit(GetProblemsFailure(message: 'Exception: $e'));
    }
  }

  // Get Notifications (initial load or refresh)
  Future<void> getNotifications({bool refresh = false}) async {
    if (refresh || _allNotifications.isEmpty) {
      _currentNotificationsPage = 1;
      _allNotifications.clear();
    }

    emit(GetNotificationsLoading(isLoadingMore: _isLoadingMoreNotifications));
    try {
      final response = await infoScreensRepo.getNotifications(
        page: _currentNotificationsPage,
        limit: 20,
      );

      if (response.status && response.data != null) {
        final data = response.data as Map<String, dynamic>;
        final List<NotificationsModel> newNotifications = 
            data['notifications'] ?? [];
        final PaginationMetadata? pagination = data['pagination'] != null
            ? PaginationMetadata.fromJson(data['pagination'])
            : null;

        if (refresh || _currentNotificationsPage == 1) {
          _allNotifications = newNotifications;
        } else {
          _allNotifications.addAll(newNotifications);
        }

        _notificationsPagination = pagination;
        _isLoadingMoreNotifications = false;

        emit(GetNotificationsSuccess(
          message: response.message !,
          notifications: _allNotifications,
          pagination: _notificationsPagination,
          isLoadingMore: false,
        ));
      } else {
        _isLoadingMoreNotifications = false;
        emit(GetNotificationsFailure(
          message: response.message !,
          isLoadingMore: false,
        ));
      }
    } catch (e) {
      _isLoadingMoreNotifications = false;
      emit(GetNotificationsFailure(
        message: 'Exception: $e',
        isLoadingMore: false,
      ));
    }
  }

  // Load more notifications (pagination)
  Future<void> loadMoreNotifications() async {
    if (_isLoadingMoreNotifications ||
        _notificationsPagination == null ||
        !_notificationsPagination!.hasMorePages) {
      return;
    }

    _isLoadingMoreNotifications = true;
    _currentNotificationsPage++;

    // Emit current state with loading more flag
    if (state is GetNotificationsSuccess) {
      final currentState = state as GetNotificationsSuccess;
      emit(GetNotificationsSuccess(
        notifications: _allNotifications,
        message: currentState.message,
        pagination: _notificationsPagination,
        isLoadingMore: true,
      ));
    }

    try {
      final response = await infoScreensRepo.getNotifications(
        page: _currentNotificationsPage,
        limit: 20,
      );

      if (response.status && response.data != null) {
        final data = response.data as Map<String, dynamic>;
        final List<NotificationsModel> newNotifications = 
            data['notifications'] ?? [];
        final PaginationMetadata? pagination = data['pagination'] != null
            ? PaginationMetadata.fromJson(data['pagination'])
            : null;

        _allNotifications.addAll(newNotifications);
        _notificationsPagination = pagination;
        _isLoadingMoreNotifications = false;

        emit(GetNotificationsSuccess(
          notifications: _allNotifications,
          message: response.message ?? 'Success',
          pagination: _notificationsPagination,
          isLoadingMore: false,
        ));
      } else {
        _isLoadingMoreNotifications = false;
        _currentNotificationsPage--;
        emit(GetNotificationsFailure(
          message: response.message ?? 'Failed to load more notifications',
          isLoadingMore: false,
        ));
      }
    } catch (e) {
      _isLoadingMoreNotifications = false;
      _currentNotificationsPage--;
      emit(GetNotificationsFailure(
        message: 'Exception: $e',
        isLoadingMore: false,
      ));
    }
  }

  // contact us
  Future<void> contactUs({
    required String problemDescription,
    required String another,
    File? attachment,
    required String problemTypeId,
  }) async {
    emit(ContactUsLoading());
    try {
      final response = await infoScreensRepo.contactUs(
        description: problemDescription,
        title: another,
        attachment: attachment,
        problemTypeId: problemTypeId,
      );
      if (response.status) {
        emit(ContactUsSuccess(message: response.message!));
      } else {
        emit(ContactUsFailure(message: response.message!));
      }
    } catch (e) {
      emit(ContactUsFailure(message: 'Exception: $e'));
    }
  }

  @override
  Future<void> close() {
    otherProblemController.dispose();
    descriptionController.dispose();
    return super.close();
  }
}
