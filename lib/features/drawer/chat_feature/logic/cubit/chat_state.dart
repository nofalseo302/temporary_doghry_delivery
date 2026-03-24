part of 'chat_cubit.dart';

@immutable
sealed class ChatState {}

final class ChatInitial extends ChatState {}

// ─── Get Chats States ─────────────
final class GetChatsLoading extends ChatState {
  final bool isLoadingMore; // For pagination loading indicator
  GetChatsLoading({this.isLoadingMore = false});
}

final class GetChatsSuccess extends ChatState {
  final List<ChatList> chats;
  final String? message;
  final PaginationMetadata? pagination;
  final bool isLoadingMore;

  GetChatsSuccess({
    required this.chats,
    this.message,
    this.pagination,
    this.isLoadingMore = false,
  });
}

final class GetChatsFailure extends ChatState {
  final String errorMessage;
  final bool isLoadingMore;

  GetChatsFailure({
    required this.errorMessage,
    this.isLoadingMore = false,
  });
}

// ─── Get Messages States ─────────────
final class GetMessagesLoading extends ChatState {
  final bool isLoadingMore;

  GetMessagesLoading({this.isLoadingMore = false});
}

final class GetMessagesSuccess extends ChatState {
  final List<ChatMessage> messages;
  final String? message;
  final PaginationMetadata? pagination;
  final bool isLoadingMore;

  GetMessagesSuccess({
    required this.messages,
    this.message,
    this.pagination,
    this.isLoadingMore = false,
  });
}

final class GetMessagesFailure extends ChatState {
  final String errorMessage;
  final bool isLoadingMore;

  GetMessagesFailure({
    required this.errorMessage,
    this.isLoadingMore = false,
  });
}

// ─── Send Files States ─────────────
final class SendFilesLoading extends ChatState {}

final class SendFilesSuccess extends ChatState {
  final String message;
  final dynamic data;

  SendFilesSuccess({required this.message, required this.data});
}

final class SendFilesFailure extends ChatState {
  final String errorMessage;
  final int? statusCode;

  SendFilesFailure({required this.errorMessage, this.statusCode});
}
