import 'package:flutter/foundation.dart';

/// Debug Helper - Centralized debug logging utility
///
/// This helper provides debug print functionality that only works in debug mode.
/// It automatically checks `kDebugMode` before printing, ensuring no logs appear
/// in release builds for better performance and security.
///
/// Usage:
/// ```dart
/// DebugHelper.log('This will only print in debug mode');
/// DebugHelper.logSocket('Socket connected', event: 'connect');
/// DebugHelper.logError('Error occurred', error: exception);
/// ```
class DebugHelper {
  /// Default tag for socket-related logs
  static const String _socketTag = '🔌 [SOCKET]';

  /// Print a debug message (only in debug mode)
  ///
  /// [message] - The message to print
  /// [tag] - Optional tag to prefix the message (default: empty)
  static void log(String message, {String tag = ''}) {
    if (kDebugMode) {
      final prefix = tag.isNotEmpty ? '$tag ' : '';
      debugPrint('$prefix$message');
    }
  }

  /// Print a socket-related debug message (only in debug mode)
  ///
  /// [message] - The message to print
  /// [event] - Optional socket event name
  /// [data] - Optional data to include in the log
  static void logSocket(
    String message, {
    String? event,
    dynamic data,
  }) {
    if (kDebugMode) {
      final eventInfo = event != null ? ' | Event: $event' : '';
      final dataInfo = data != null ? ' | Data: $data' : '';
      debugPrint('$_socketTag $message$eventInfo$dataInfo');
    }
  }

  /// Print a socket connection event
  ///
  /// [status] - Connection status (connecting, connected, disconnected, etc.)
  /// [details] - Optional additional details
  static void logSocketConnection(String status, {String? details}) {
    if (kDebugMode) {
      final detailsInfo = details != null ? ' | $details' : '';
      debugPrint('$_socketTag Connection: $status$detailsInfo');
    }
  }

  /// Print a socket emit event
  ///
  /// [event] - The event name being emitted
  /// [payload] - Optional payload data
  static void logSocketEmit(String event, {dynamic payload}) {
    if (kDebugMode) {
      final payloadInfo = payload != null ? ' | Payload: $payload' : '';
      debugPrint('$_socketTag Emit: $event$payloadInfo');
    }
  }

  /// Print a socket receive event
  ///
  /// [event] - The event name received
  /// [data] - Optional data received
  static void logSocketReceive(String event, {dynamic data}) {
    if (kDebugMode) {
      final dataInfo = data != null ? ' | Data: $data' : '';
      debugPrint('$_socketTag Receive: $event$dataInfo');
    }
  }

  /// Print an error message (only in debug mode)
  ///
  /// [message] - The error message
  /// [error] - Optional error object
  /// [stackTrace] - Optional stack trace
  static void logError(
    String message, {
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (kDebugMode) {
      debugPrint('❌ [ERROR] $message');
      if (error != null) {
        debugPrint('   Error: $error');
      }
      if (stackTrace != null) {
        debugPrint('   StackTrace: $stackTrace');
      }
    }
  }

  /// Print a warning message (only in debug mode)
  ///
  /// [message] - The warning message
  static void logWarning(String message) {
    if (kDebugMode) {
      debugPrint('⚠️ [WARNING] $message');
    }
  }

  /// Print an info message (only in debug mode)
  ///
  /// [message] - The info message
  /// [tag] - Optional tag to prefix the message
  static void logInfo(String message, {String tag = 'ℹ️ [INFO]'}) {
    if (kDebugMode) {
      debugPrint('$tag $message');
    }
  }

  /// Print a success message (only in debug mode)
  ///
  /// [message] - The success message
  static void logSuccess(String message) {
    if (kDebugMode) {
      debugPrint('✅ [SUCCESS] $message');
    }
  }
}




