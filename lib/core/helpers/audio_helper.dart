import 'package:just_audio/just_audio.dart';

/// Audio Helper for playing app sounds
/// Handles all audio feedback in the delivery app
class AudioHelper {
  static final AudioHelper _instance = AudioHelper._internal();

  factory AudioHelper() => _instance;

  AudioHelper._internal();

  final AudioPlayer _player = AudioPlayer();
  bool _isMuted = false;

  /// Play delivery online sound
  Future<void> playDriverOnline() async {
    await _playSound('assets/audio/delivery-online.mp3');
  }

  /// Play delivery offline sound
  Future<void> playDriverOffline() async {
    await _playSound('assets/audio/delivery-offline.mp3');
  }
  /// Play delivery offline sound
  Future<void> playHorn() async {
    await _playSound('assets/audio/car-honk.mp3');
  }

  /// Play trip request sound
  Future<void> playTripRequest() async {
    await _playSound('assets/audio/ride-alloc.mp3');
  }

  /// Play accept ride sound
  Future<void> playAcceptRide() async {
    await _playSound('assets/audio/accept-ride.mp3');
  }

  /// Play notification sound
  Future<void> playNotify() async {
    await _playSound('assets/audio/notify.mp3');
  }

  /// Play ride cancel sound
  Future<void> playRideCancel() async {
    await _playSound('assets/audio/ride-cancel.mp3');
  }

  /// Play UI button sound
  Future<void> playUIButton() async {
    await _playSound('assets/audio/ride-ui-btn.mp3');
  }

  /// Generic play sound method
  Future<void> _playSound(String assetPath) async {
    if (_isMuted) return;

    await _player.stop();
    await _player.setAsset(assetPath);
    await _player.setVolume(1.0);
    await _player.play();
  }

  /// Mute all sounds
  void mute() {
    _isMuted = true;
  }

  /// Unmute all sounds
  void unmute() {
    _isMuted = false;
  }

  /// Toggle mute
  void toggleMute() {
    _isMuted = !_isMuted;
  }

  /// Get mute status
  bool get isMuted => _isMuted;

  /// Dispose audio player
  void dispose() {
    _player.dispose();
  }
}
