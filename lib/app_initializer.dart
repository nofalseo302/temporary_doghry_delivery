import 'package:hive_flutter/hive_flutter.dart';
import 'package:permission_handler/permission_handler.dart';

import 'core/Network/Network_connection/cubit/network_cubit.dart';
import 'core/Network/network_client.dart';
import 'core/Network/network_interceptor.dart';
import 'core/helpers/hive_helper.dart';
import 'core/services/notification_service.dart';
import 'core/socket/socket_manager.dart';

/// Initialize Network Interceptor
void initializeNetworkInterceptor(NetworkCubit networkCubit) {
  try {
    final networkClient = NetworkClient.instance;
    final networkInterceptor = NetworkInterceptor(networkCubit);
    
    networkClient.dio.interceptors.insert(0, networkInterceptor);
  } catch (e) {
    // Error initializing Network Interceptor
  }
}

/// Initialize Firebase Cloud Messaging and Notifications
Future<void> initializeNotifications() async {
  try {
    await NotificationService().initialize();
  } catch (e) {
    // Failed to initialize NotificationService
  }
}

/// Initialize Socket Manager if token exists
void initializeSocket() {
  final token = HiveHelper.getToken();
  
  if (token != null && token.isNotEmpty) {
    SocketManager().initialize(token);
  }
}

/// Initialize Hive boxes
Future<void> initializeHiveBoxes() async {
  await Future.wait([
    Hive.openBox('auth_box'),
    Hive.openBox('phone_box'),
    Hive.openBox('driverId_box'),
    Hive.openBox('profile_box'),
    Hive.openBox('language_box'),
    Hive.openBox('onboarding_box'),
    Hive.openBox('socket_box'),
    Hive.openBox('availability_box'),
    Hive.openBox('trip_box'),
    Hive.openBox('country_box'),
  ]);
}

/// Prompt location permission early (foreground only)
Future<void> promptLocationPermission() async {
  try {
    final status = await Permission.location.status;
    if (status.isDenied || status.isRestricted) {
      await Permission.location.request();
    }
  } catch (e) {
    // ignore errors silently
  }
}

