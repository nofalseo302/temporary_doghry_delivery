import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

part 'chat_input_state.dart';

class ChatInputCubit extends Cubit<ChatInputBaseState> {
  Timer? _recordTimer;

  ChatInputCubit() : super(ChatInputInitial());

  void setIsSending(bool isSending) {
    final currentState = state;
    if (currentState is ChatInputState) {
      emit(ChatInputState(
        isSending: isSending,
        isRecording: currentState.isRecording,
        recordDuration: currentState.recordDuration,
      ));
    } else {
      emit(ChatInputState(
        isSending: isSending,
        isRecording: false,
        recordDuration: 0,
      ));
    }
  }

  void setIsRecording(bool isRecording) {
    final currentState = state;
    if (currentState is ChatInputState) {
      emit(ChatInputState(
        isSending: currentState.isSending,
        isRecording: isRecording,
        recordDuration: isRecording ? 0 : currentState.recordDuration,
      ));
    } else {
      emit(ChatInputState(
        isSending: false,
        isRecording: isRecording,
        recordDuration: 0,
      ));
    }
  }

  void updateRecordDuration(int duration) {
    final currentState = state;
    if (currentState is ChatInputState) {
      emit(ChatInputState(
        isSending: currentState.isSending,
        isRecording: currentState.isRecording,
        recordDuration: duration,
      ));
    }
  }

  void startRecordTimer(Function(int) onDurationUpdate) {
    _recordTimer?.cancel();
    _recordTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final currentState = state;
      if (currentState is ChatInputState && currentState.isRecording) {
        final newDuration = currentState.recordDuration + 1;
        updateRecordDuration(newDuration);
        onDurationUpdate(newDuration);
      } else {
        timer.cancel();
      }
    });
  }

  void stopRecordTimer() {
    _recordTimer?.cancel();
    _recordTimer = null;
  }

  void reset() {
    _recordTimer?.cancel();
    emit(ChatInputInitial());
  }

  @override
  Future<void> close() {
    _recordTimer?.cancel();
    return super.close();
  }
}

