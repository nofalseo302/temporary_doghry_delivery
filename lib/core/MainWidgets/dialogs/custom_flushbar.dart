import 'package:another_flushbar/flushbar.dart';
import 'package:flutter/material.dart';

enum FlushbarType { success, error, loading, info }

class AppFlushbar {
  static Flushbar<dynamic>? _currentFlushbar;

  static void dismiss() {
    _currentFlushbar?.dismiss();
    _currentFlushbar = null;
  }

  static void show(
      BuildContext context, {
        required String message,
        required FlushbarType type,
        Duration? duration,
      }) {
    dismiss();

    late Color bgColor;
    late Widget messageWidget;
    final defaultDuration = Duration(seconds: type == FlushbarType.loading ? 60 : 3);

    switch (type) {
      case FlushbarType.success:
        bgColor = Colors.green;
        messageWidget = Text(message, style: const TextStyle(color: Colors.white));
        break;
      case FlushbarType.error:
        bgColor = Colors.red;
        messageWidget = Text(message, style: const TextStyle(color: Colors.white));
        break;
      case FlushbarType.loading:
        bgColor = Colors.blue;
        messageWidget = Row(
          children: [
            const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Text(message, style: const TextStyle(color: Colors.white)),
          ],
        );
        break;
      case FlushbarType.info:
        bgColor = Colors.orange;
        messageWidget = Text(message, style: const TextStyle(color: Colors.white));
        break;
    }

    _currentFlushbar = Flushbar(
      messageText: messageWidget,
      backgroundColor: bgColor,
      flushbarPosition: FlushbarPosition.TOP,
      margin: const EdgeInsets.all(12),
      borderRadius: BorderRadius.circular(8),
      duration: duration ?? defaultDuration,
    )..show(context);
  }
}
