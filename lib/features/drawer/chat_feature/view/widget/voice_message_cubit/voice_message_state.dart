part of 'voice_message_cubit.dart';

sealed class VoiceMessageState extends Equatable {
  final Duration position;
  final Duration? duration;
  final bool isPlaying;

  const VoiceMessageState({
    this.position = const Duration(),
    this.duration,
    this.isPlaying = false,
  });

  int get durationInSeconds => duration?.inSeconds ?? 0;
  int get durationInMinutes => duration?.inMinutes ?? 0;
  int get positionInSeconds => position.inSeconds;
  int get positionInMinutes => position.inMinutes;

  String get positionProgress =>
      '${position.inMinutes}:${(position.inSeconds % 60).toString().padLeft(2, '0')}';

  String get durationProgress =>
      '$durationInMinutes:${(durationInSeconds % 60).toString().padLeft(2, '0')}';

  @override
  List<Object?> get props => [position, duration, isPlaying];
}

final class VoiceMessageInitial extends VoiceMessageState {
  const VoiceMessageInitial();
}

class VoiceMessagePlaying extends VoiceMessageState {
  const VoiceMessagePlaying({
    required super.position,
    required super.duration,
    required super.isPlaying,
  });

  @override
  List<Object?> get props => [position, duration, isPlaying];
}

class VoiceMessageError extends VoiceMessageState {
  final String error;

  const VoiceMessageError({
    required this.error,
    super.position = const Duration(),
    super.duration,
    super.isPlaying = false,
  });

  @override
  List<Object?> get props => [error, ...super.props];
}

