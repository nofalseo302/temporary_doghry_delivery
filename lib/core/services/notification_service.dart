import 'dart:convert';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:delivery/routes/app_routes.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();

  factory NotificationService() => _instance;

  NotificationService._internal();

  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  // Store the initial message that opened the app
  RemoteMessage? _initialMessage;

  // Callback for navigation - will be set from main.dart
  Function(String route, Map<String, dynamic>? extra)? onNotificationTap;

  /// Initialize the notification service
  /// Call this once during app startup
  Future<void> initialize() async {
    await _requestPermissions();

    await _initializeLocalNotifications();

    await _getFCMToken();

    _setupTokenRefreshListener();

    _setupForegroundMessageHandler();

    await _checkInitialMessage();

    _setupNotificationClickHandler();
  }

  /// Request notification permissions (iOS)
  Future<void> _requestPermissions() async {
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      await _firebaseMessaging.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );

      await _firebaseMessaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );
    } else {
      await _firebaseMessaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
    }
  }

  Future<void> _initializeLocalNotifications() async {
    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );
  }

  /// Get and store FCM token
  Future<String?> _getFCMToken() async {
    try {
      final token = await _firebaseMessaging.getToken();
      return token;
    } catch (e) {
      return null;
    }
  }

  /// Listen to token refresh events
  void _setupTokenRefreshListener() {
    _firebaseMessaging.onTokenRefresh.listen((newToken) {});
  }

  /// Handle foreground messages (when app is open)
  void _setupForegroundMessageHandler() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      _showLocalNotification(message);
    });
  }

  /// Check if app was opened from a terminated state via notification
  Future<void> _checkInitialMessage() async {
    _initialMessage = await _firebaseMessaging.getInitialMessage();
  }

  /// Setup handler for notification taps when app is in background
  void _setupNotificationClickHandler() {
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      // Just open the app, splash screen will handle navigation
      _handleNotificationNavigation(message.data);
    });
  }

  /// Show local notification (for foreground messages)
  Future<void> _showLocalNotification(RemoteMessage message) async {
    final notification = message.notification;
    final data = message.data;

    if (notification == null) {
      return;
    }

    const androidDetails = AndroidNotificationDetails(
      'high_importance_channel', // Channel ID
      'High Importance Notifications', // Channel name
      channelDescription: 'This channel is used for important notifications',
      importance: Importance.max,
      priority: Priority.high,
      showWhen: true,
      enableVibration: true,
      playSound: true,
      icon: '@mipmap/ic_launcher',
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      notification.hashCode,
      notification.title,
      notification.body,
      notificationDetails,
      payload: jsonEncode(data),
    );
  }

  /// Handle notification tap from local notification
  void _onNotificationTapped(NotificationResponse response) {
    if (response.payload != null) {
      final data = jsonDecode(response.payload!) as Map<String, dynamic>;
      _handleNotificationNavigation(data);
    }
  }

  /// Handle notification navigation - just open app to splash screen
  /// Splash screen will handle all navigation based on delivery status
  void _handleNotificationNavigation(Map<String, dynamic> data) {
    // Just navigate to splash screen, it will handle all navigation logic
    if (onNotificationTap != null) {
      onNotificationTap!(Routes.splash, null);
    }
  }

  /// Get the current FCM token
  Future<String?> getToken() async {
    return await _getFCMToken();
  }

  /// Delete FCM token (call this on logout)
  Future<void> deleteToken() async {
    await _firebaseMessaging.deleteToken();
  }

  /// Subscribe to a topic
  Future<void> subscribeToTopic(String topic) async {
    await _firebaseMessaging.subscribeToTopic(topic);
  }

  /// Unsubscribe from a topic
  Future<void> unsubscribeFromTopic(String topic) async {
    await _firebaseMessaging.unsubscribeFromTopic(topic);
  }
}
