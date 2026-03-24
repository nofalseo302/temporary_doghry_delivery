part of 'chat_input_cubit.dart';

@immutable
sealed class ChatInputBaseState extends Equatable {
  @override
  List<Object> get props => [];
}

final class ChatInputInitial extends ChatInputBaseState {}

class ChatInputState extends ChatInputBaseState {
  final bool isSending;
  final bool isRecording;
  final int recordDuration;

   ChatInputState({
    this.isSending = false,
    this.isRecording = false,
    this.recordDuration = 0,
  });

  @override
  List<Object> get props => [isSending, isRecording, recordDuration];

  ChatInputState copyWith({
    bool? isSending,
    bool? isRecording,
    int? recordDuration,
  }) {
    return ChatInputState(
      isSending: isSending ?? this.isSending,
      isRecording: isRecording ?? this.isRecording,
      recordDuration: recordDuration ?? this.recordDuration,
    );
  }
}

