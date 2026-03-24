import 'package:flutter/material.dart';

/// Global Navigator Key
class GlobalNavigator {
  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  /// Get the current context
  static BuildContext? get currentContext => navigatorKey.currentContext;

  /// Navigate to a route
  static Future<T?>? navigateTo<T>(String route, {Object? extra}) {
    if (currentContext != null) {
      // Using GoRouter
      return null; // Will be handled by router.go()
    }
    return null;
  }

  /// Pop the current route
  static void pop<T>([T? result]) {
    if (currentContext != null) {
      Navigator.of(currentContext!).pop(result);
    }
  }

  /// Show a dialog
  static Future<T?> showCustomDialog<T>(Widget dialog) {
    if (currentContext != null) {
      return showDialog<T>(
        context: currentContext!,
        builder: (_) => dialog,
      );
    }
    return Future.value(null);
  }

  /// Show a snackbar
  static void showSnackBar(String message, {Color? backgroundColor}) {
    if (currentContext != null) {
      ScaffoldMessenger.of(currentContext!).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: backgroundColor,
        ),
      );
    }
  }
}

