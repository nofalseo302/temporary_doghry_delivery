import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:delivery/features/drawer/chat_feature/logic/models/chat_list_model.dart';
import 'package:delivery/features/drawer/chat_feature/logic/models/messages_model.dart';
import 'package:delivery/features/drawer/chat_feature/logic/models/pagination_metadata.dart';
import 'package:delivery/features/drawer/chat_feature/logic/repo/chat_repo.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:delivery/routes/app_routes.dart';

part 'chat_state.dart';

class ChatCubit extends Cubit<ChatState> {
  final ChatRepo chatRepo;

  ChatCubit(this.chatRepo) : super(ChatInitial());

  // ─── Chat List Variables ─────────────
  List<ChatList> _allChats = [];
  PaginationMetadata? _chatsPagination;
  int _currentChatPage = 1;
  bool _isLoadingMoreChats = false;

  // ─── Messages Variables ─────────────
  List<ChatMessage> _allMessages = [];
  PaginationMetadata? _messagesPagination;
  int _currentMessagesPage = 1;
  bool _isLoadingMoreMessages = false;
  String? _currentTripId;
  DateTime? _lastMessagesCall;
  static const Duration _messagesCallCooldown = Duration(seconds: 2);

  /// Fetch chat list (initial load or refresh)
  Future<void> getChatList({bool refresh = false}) async {
    if (refresh || _allChats.isEmpty) {
      _currentChatPage = 1;
      _allChats.clear();
    }

    emit(GetChatsLoading(isLoadingMore: _isLoadingMoreChats));
    try {
      final response = await chatRepo.getChats(
        page: _currentChatPage,
        limit: 15,
      );

      if (response.status == true && response.data != null) {
        final data = response.data as Map<String, dynamic>;
        final List<ChatList> newChats = data['chats'] ?? [];
        final PaginationMetadata? pagination = data['pagination'];

        if (refresh || _currentChatPage == 1) {
          _allChats = newChats;
        } else {
          final existingIds = _allChats.map((chat) => chat.chatRoomId).toSet();
          final uniqueNewChats = newChats
              .where((chat) => !existingIds.contains(chat.chatRoomId))
              .toList();
          _allChats.addAll(uniqueNewChats);
        }

        _chatsPagination = pagination;
        _isLoadingMoreChats = false;

        emit(GetChatsSuccess(
          chats: _allChats,
          message: response.message,
          pagination: _chatsPagination,
          isLoadingMore: false,
        ));
      } else {
        _isLoadingMoreChats = false;
        emit(GetChatsFailure(
          errorMessage: response.message!,
          isLoadingMore: false,
        ));
      }
    } catch (e) {
      _isLoadingMoreChats = false;
      emit(GetChatsFailure(
        errorMessage: 'خطأ في جلب المحادثات: ${e.toString()}',
        isLoadingMore: false,
      ));
    }
  }

  /// Load more chats (pagination)
  Future<void> loadMoreChats() async {
    // Check if we can load more
    if (_isLoadingMoreChats ||
        _chatsPagination == null ||
        !_chatsPagination!.hasMorePages) {
      return;
    }

    _isLoadingMoreChats = true;
    _currentChatPage++;

    // Emit current state with loading more flag
    if (state is GetChatsSuccess) {
      emit(GetChatsSuccess(
        chats: _allChats,
        message: (state as GetChatsSuccess).message,
        pagination: _chatsPagination,
        isLoadingMore: true,
      ));
    }

    try {
      final response = await chatRepo.getChats(
        page: _currentChatPage,
        limit: 15,
      );

      if (response.status == true && response.data != null) {
        final data = response.data as Map<String, dynamic>;
        final List<ChatList> newChats = data['chats'] ?? [];
        final PaginationMetadata? pagination = data['pagination'];

        _allChats.addAll(newChats);
        _chatsPagination = pagination;
        _isLoadingMoreChats = false;

        emit(GetChatsSuccess(
          chats: _allChats,
          pagination: _chatsPagination,
          isLoadingMore: false,
        ));
      } else {
        _isLoadingMoreChats = false;
        _currentChatPage--;
        emit(GetChatsFailure(
          errorMessage: response.message!,
          isLoadingMore: false,
        ));
      }
    } catch (e) {
      _isLoadingMoreChats = false;
      _currentChatPage--;
      emit(GetChatsFailure(
        errorMessage: 'خطأ في تحميل المزيد: ${e.toString()}',
        isLoadingMore: false,
      ));
    }
  }

  // ─── MESSAGES METHODS ──────────────────────────────────────

  /// Fetch messages for a specific trip (initial load or refresh)
  Future<void> getMessages({
    required String tripId,
    bool refresh = false,
  }) async {
    if (!refresh && _currentTripId == tripId && _allMessages.isNotEmpty) {
      emit(GetMessagesSuccess(
        messages: _allMessages,
        message: 'Messages already loaded',
        pagination: _messagesPagination,
        isLoadingMore: false,
      ));
      return;
    }

    // Rate limiting check
    final now = DateTime.now();
    if (_lastMessagesCall != null &&
        now.difference(_lastMessagesCall!) < _messagesCallCooldown) {
      return;
    }
    _lastMessagesCall = now;

    if (refresh || _currentTripId != tripId) {
      _currentMessagesPage = 1;
      _allMessages.clear();
      _currentTripId = tripId;
    }

    emit(GetMessagesLoading(isLoadingMore: _isLoadingMoreMessages));
    try {
      final response = await chatRepo.getMessages(
        tripId: tripId,
        page: _currentMessagesPage,
        limit: 15,
      );

      if (response.status == true && response.data != null) {
        final data = response.data as Map<String, dynamic>;
        final List<ChatMessage> newMessages = data['messages'] ?? [];
        final PaginationMetadata? pagination = data['pagination'];

        if (refresh || _currentTripId != tripId) {
          _allMessages = newMessages;
        } else {
          _allMessages.addAll(newMessages);
        }

        _messagesPagination = pagination;
        _isLoadingMoreMessages = false;

        emit(GetMessagesSuccess(
          messages: _allMessages,
          message: response.message,
          pagination: _messagesPagination,
          isLoadingMore: false,
        ));
      } else {
        _isLoadingMoreMessages = false;
        emit(GetMessagesFailure(
          errorMessage: response.message!,
          isLoadingMore: false,
        ));
      }
    } catch (e) {
      _isLoadingMoreMessages = false;
      emit(GetMessagesFailure(
        errorMessage: 'خطأ في جلب الرسائل: ${e.toString()}',
        isLoadingMore: false,
      ));
    }
  }

  /// Load more messages (pagination)
  Future<void> loadMoreMessages({required String tripId}) async {
    _isLoadingMoreMessages = true;
    _currentMessagesPage++;

    // Emit current state with loading more flag
    if (state is GetMessagesSuccess) {
      emit(GetMessagesSuccess(
        messages: _allMessages,
        message: (state as GetMessagesSuccess).message,
        pagination: _messagesPagination,
        isLoadingMore: true,
      ));
    }

    try {
      final response = await chatRepo.getMessages(
        tripId: tripId,
        page: _currentMessagesPage,
        limit: 15,
      );

      if (response.status == true && response.data != null) {
        final data = response.data as Map<String, dynamic>;
        final List<ChatMessage> newMessages = data['messages'] ?? [];
        final PaginationMetadata? pagination = data['pagination'];

        _allMessages.addAll(newMessages);
        _messagesPagination = pagination;
        _isLoadingMoreMessages = false;

        emit(GetMessagesSuccess(
          messages: _allMessages,
          pagination: _messagesPagination,
          isLoadingMore: false,
        ));
      } else {
        _isLoadingMoreMessages = false;
        _currentMessagesPage--;
        emit(GetMessagesFailure(
          errorMessage: response.message!,
          isLoadingMore: false,
        ));
      }
    } catch (e) {
      _isLoadingMoreMessages = false;
      _currentMessagesPage--;
      emit(GetMessagesFailure(
        errorMessage: 'خطأ في تحميل المزيد: ${e.toString()}',
        isLoadingMore: false,
      ));
    }
  }

  /// Reset pagination data
  void resetPagination() {
    _allChats.clear();
    _allMessages.clear();
    _currentChatPage = 1;
    _currentMessagesPage = 1;
    _chatsPagination = null;
    _messagesPagination = null;
    _currentTripId = null;
    _isLoadingMoreChats = false;
    _isLoadingMoreMessages = false;
  }

  /// Clear chat list (useful when navigating away)
  void clearChatList() {
    _allChats.clear();
    _currentChatPage = 1;
    _chatsPagination = null;
    _isLoadingMoreChats = false;
    emit(ChatInitial());
  }

  /// Clear messages (useful when navigating away from chat)
  void clearMessages() {
    _allMessages.clear();
    _currentMessagesPage = 1;
    _messagesPagination = null;
    _currentTripId = null;
    _isLoadingMoreMessages = false;
  }

  /// Refresh chat list when returning from messages
  Future<void> refreshChatListOnReturn() async {
    // Only refresh if we have chats loaded
    if (_allChats.isNotEmpty) {
      await getChatList(refresh: true);
    }
  }

  /// Check if messages are loaded for a specific trip
  bool hasMessagesForTrip(String tripId) {
    return _currentTripId == tripId && _allMessages.isNotEmpty;
  }

  /// Navigate to chat if messages are already loaded, otherwise load them first
  Future<void> navigateToChatIfReady({
    required String tripId,
    required String customerName,
    required String customerImage,
    required BuildContext context,
  }) async {
    if (hasMessagesForTrip(tripId)) {
      context.push(Routes.chat, extra: {
        'tripId': tripId,
        'chatRoomId': '',
        'customerName': customerName,
        'customerImage': customerImage,
      });
    } else {
      await getMessages(tripId: tripId);
    }
  }

  Future<bool> sendFile({
    required String tripId,
    required File selectedFile,
    required bool isImage,
  }) async {
    try {
      final response = await chatRepo.sendFile(
          selectedFile: selectedFile, tripId: tripId, isImage: isImage);
      if (response.status == true && response.data != null) {
        return true;
      } else {
        return false;
      }
    } catch (e) {
      return false;
    }
  }

  /// Add a new message received from socket
  /// This will replace any pending message with the same type and sender
  void addNewMessage(ChatMessage message) {
    if (state is GetMessagesSuccess) {
      final currentState = state as GetMessagesSuccess;
      bool foundPending = false;

      // For outgoing messages, try to replace first matching pending message
      if (message.isMe) {
        List<ChatMessage> updatedMessages = [];

        for (var msg in currentState.messages) {
          // If we found a pending message of the same type and sender, replace it
          if (!foundPending && msg.isPending && msg.isMe) {
            // Check if message types match (voice and record are the same)
            final isSameType = msg.messageType == message.messageType ||
                ((msg.messageType == 'voice' || msg.messageType == 'record') &&
                    (message.messageType == 'voice' ||
                        message.messageType == 'record'));

            if (isSameType) {
              // For text messages, match by content
              if (message.messageType == 'text') {
                if (msg.message == message.message) {
                  updatedMessages.add(message);
                  foundPending = true;
                  continue;
                }
              } else {
                // For images and voice, replace first pending of same type
                updatedMessages.add(message);
                foundPending = true;
                continue;
              }
            }
          }
          updatedMessages.add(msg);
        }

        // If no pending was found, add as new message
        if (!foundPending) {
          updatedMessages = [message, ...updatedMessages];
        }

        emit(GetMessagesSuccess(
          messages: updatedMessages,
          message: currentState.message,
          pagination: currentState.pagination,
          isLoadingMore: false,
        ));
        _allMessages = updatedMessages;
      } else {
        // For incoming messages, just add them
        final updatedMessages = [message, ...currentState.messages];
        emit(GetMessagesSuccess(
          messages: updatedMessages,
          message: currentState.message,
          pagination: currentState.pagination,
          isLoadingMore: false,
        ));
        _allMessages = updatedMessages;
      }
    }
  }

  /// Optimistically add outgoing text message so it appears instantly (with pending status)
  void addOutgoingMessage(String messageText) {
    final now = DateTime.now();
    final tempId = 'pending_${now.millisecondsSinceEpoch}';
    final msg = ChatMessage(
      id: tempId,
      message: messageText,
      messageType: 'text',
      timestamp: '',
      // Empty timestamp for pending
      isMe: true,
      location: const {},
      canSend: true,
      isPending: true,
    );
    if (state is GetMessagesSuccess) {
      final currentState = state as GetMessagesSuccess;
      final updated = [msg, ...currentState.messages];
      emit(GetMessagesSuccess(
        messages: updated,
        message: currentState.message,
        pagination: currentState.pagination,
        isLoadingMore: false,
      ));
      _allMessages = updated;
    } else {
      _allMessages = [msg, ..._allMessages];
      emit(GetMessagesSuccess(messages: _allMessages, isLoadingMore: false));
    }
  }

  /// Optimistically add outgoing image message (with pending status)
  void addOutgoingImageMessage(String imageUrl) {
    final now = DateTime.now();
    final tempId = 'pending_${now.millisecondsSinceEpoch}';
    final msg = ChatMessage(
      id: tempId,
      message: imageUrl,
      messageType: 'image',
      timestamp: '',
      // Empty timestamp for pending
      isMe: true,
      location: const {},
      canSend: true,
      isPending: true,
    );
    if (state is GetMessagesSuccess) {
      final currentState = state as GetMessagesSuccess;
      final updated = [msg, ...currentState.messages];
      emit(GetMessagesSuccess(
        messages: updated,
        message: currentState.message,
        pagination: currentState.pagination,
        isLoadingMore: false,
      ));
      _allMessages = updated;
    } else {
      _allMessages = [msg, ..._allMessages];
      emit(GetMessagesSuccess(messages: _allMessages, isLoadingMore: false));
    }
  }

  /// Optimistically add outgoing voice message (with pending status)
  void addOutgoingVoiceMessage(String voiceUrl) {
    final now = DateTime.now();
    final tempId = 'pending_${now.millisecondsSinceEpoch}';
    final msg = ChatMessage(
      id: tempId,
      message: voiceUrl,
      messageType: 'record',
      // Use 'record' to match server response
      timestamp: '',
      // Empty timestamp for pending
      isMe: true,
      location: const {},
      canSend: true,
      isPending: true,
    );
    if (state is GetMessagesSuccess) {
      final currentState = state as GetMessagesSuccess;
      final updated = [msg, ...currentState.messages];
      emit(GetMessagesSuccess(
        messages: updated,
        message: currentState.message,
        pagination: currentState.pagination,
        isLoadingMore: false,
      ));
      _allMessages = updated;
    } else {
      _allMessages = [msg, ..._allMessages];
      emit(GetMessagesSuccess(messages: _allMessages, isLoadingMore: false));
    }
  }
}
