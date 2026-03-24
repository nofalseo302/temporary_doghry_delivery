import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:just_audio/just_audio.dart';
import 'dart:async';

part 'voice_message_state.dart';

class VoiceMessageCubit extends Cubit<VoiceMessageState> {
  final AudioPlayer _player = AudioPlayer();
  final String url;
  StreamSubscription<Duration>? _positionSubscription;
  StreamSubscription<Duration?>? _durationSubscription;
  Duration _currentDuration = const Duration();
  bool _currentIsPlaying = false;

  VoiceMessageCubit({required this.url}) : super(const VoiceMessageInitial()) {
    _initPlayer();
  }

  Future<void> _initPlayer() async {
    try {
      await _player.setUrl(url);

      _positionSubscription = _player.positionStream.listen((event) {
        emit(VoiceMessagePlaying(
          position: event,
          duration: _currentDuration,
          isPlaying: _currentIsPlaying,
        ));

        // Auto-reset when finished
        if (_currentDuration.inSeconds > 0 &&
            event.inSeconds >= _currentDuration.inSeconds) {
          Future.microtask(() => resetPlayer());
        }
      });

      _durationSubscription = _player.durationStream.listen((event) {
        if (event != null) {
          _currentDuration = event;
          final currentState = state;
          emit(VoiceMessagePlaying(
            position: currentState.position,
            duration: event,
            isPlaying: _currentIsPlaying,
          ));
        }
      });

      // Initial state after loading
      final duration = _player.duration;
      _currentDuration = duration ?? const Duration();
      emit(VoiceMessagePlaying(
        position: const Duration(),
        duration: _currentDuration,
        isPlaying: false,
      ));
    } catch (e) {
      emit(VoiceMessageError(error: e.toString()));
    }
  }

  Future<void> play() async {
    try {
      await _player.play();
      _currentIsPlaying = true;
      final currentState = state;
      emit(VoiceMessagePlaying(
        position: currentState.position,
        duration: currentState.duration,
        isPlaying: true,
      ));
    } catch (e) {
      emit(VoiceMessageError(error: e.toString()));
    }
  }

  Future<void> pause() async {
    try {
      await _player.pause();
      _currentIsPlaying = false;
      final currentState = state;
      emit(VoiceMessagePlaying(
        position: currentState.position,
        duration: currentState.duration,
        isPlaying: false,
      ));
    } catch (e) {
      emit(VoiceMessageError(error: e.toString()));
    }
  }

  Future<void> seekTo(Duration value) async {
    try {
      await _player.seek(value);
      final currentState = state;
      emit(VoiceMessagePlaying(
        position: value,
        duration: currentState.duration,
        isPlaying: _currentIsPlaying,
      ));
    } catch (e) {
      emit(VoiceMessageError(error: e.toString()));
    }
  }

  void togglePlayer() {
    if (state.isPlaying) {
      pause();
    } else {
      play();
    }
  }

  Future<void> resetPlayer() async {
    try {
      await _player.seek(Duration.zero);
      await _player.pause();
      _currentIsPlaying = false;
      final currentState = state;
      emit(VoiceMessagePlaying(
        position: Duration.zero,
        duration: currentState.duration,
        isPlaying: false,
      ));
    } catch (e) {
      emit(VoiceMessageError(error: e.toString()));
    }
  }

  @override
  Future<void> close() {
    _positionSubscription?.cancel();
    _durationSubscription?.cancel();
    _player.dispose();
    return super.close();
  }
}

