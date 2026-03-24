import 'package:flutter/services.dart';
import 'package:vibration/vibration.dart';

/// Vibration Helper for providing haptic feedback
/// Handles all vibration feedback in the delivery app
class VibrationHelper {
  static final VibrationHelper _instance = VibrationHelper._internal();

  factory VibrationHelper() => _instance;

  VibrationHelper._internal();

  bool _isVibrationEnabled = true;
  bool? _hasVibrator;

  /// Check if device has vibrator
  Future<bool> _checkVibrator() async {
    if (_hasVibrator != null) return _hasVibrator!;

    try {
      final hasVib = await Vibration.hasVibrator();
      _hasVibrator = hasVib == true;
      return _hasVibrator!;
    } catch (e) {
      _hasVibrator = false;
      return false;
    }
  }

  /// Light vibration for UI interactions (100ms)
  Future<void> light() async {
    if (!_isVibrationEnabled) return;
    if (!await _checkVibrator()) return;

    await Vibration.vibrate(duration: 100);
    await HapticFeedback.lightImpact();
  }

  /// Medium vibration for important events (200ms)
  Future<void> medium() async {
    if (!_isVibrationEnabled) return;
    if (!await _checkVibrator()) return;

    await Vibration.vibrate(duration: 200);
    await HapticFeedback.mediumImpact();
  }

  /// Heavy vibration for critical events (400ms)
  Future<void> heavy() async {
    if (!_isVibrationEnabled) return;
    if (!await _checkVibrator()) return;

    await Vibration.vibrate(duration: 400);
    await HapticFeedback.heavyImpact();
  }

  /// Selection vibration for button taps (50ms)
  Future<void> selection() async {
    if (!_isVibrationEnabled) return;
    if (!await _checkVibrator()) return;

    await Vibration.vibrate(duration: 50);
    await HapticFeedback.selectionClick();
  }

  Future<void> tripEvent() async {
    if (!_isVibrationEnabled) return;
    if (!await _checkVibrator()) return;
    await Vibration.vibrate(
      pattern: [0, 200, 100, 300, 100, 200],
    );
  }

  Future<void> driverStatusChange() async {
    if (!_isVibrationEnabled) return;
    if (!await _checkVibrator()) return;

    await Vibration.vibrate(
      pattern: [0, 150, 100, 400],
    );
  }

  Future<void> notification() async {
    if (!_isVibrationEnabled) return;
    if (!await _checkVibrator()) return;

    await Vibration.vibrate(
      pattern: [0, 100, 80, 100, 80, 200],
    );
  }

  /// Enable vibration
  void enable() {
    _isVibrationEnabled = true;
  }

  /// Disable vibration
  void disable() {
    _isVibrationEnabled = false;
  }

  /// Toggle vibration
  void toggle() {
    _isVibrationEnabled = !_isVibrationEnabled;
  }

  /// Get vibration status
  bool get isEnabled => _isVibrationEnabled;
}
