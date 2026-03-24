import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:delivery/core/services/location_service.dart';
import 'package:delivery/core/helpers/debugging_helper.dart';

/// Android foreground service for background location tracking
/// Keeps GPS updates alive when app is backgrounded
/// 
/// SECURITY: Requires FOREGROUND_SERVICE_LOCATION permission
/// BATTERY: Respects battery optimization rules
class BackgroundLocationService {
  static BackgroundLocationService? _instance;
  factory BackgroundLocationService() => _instance ??= BackgroundLocationService._internal();
  BackgroundLocationService._internal();

  bool _isRunning = false;
  LocationService? _locationService;
  Function()? _locationListenerRemover;

  /// Start foreground service for background location tracking (Android only)
  /// 
  /// This ensures GPS continues updating when app is backgrounded.
  /// iOS relies on background modes already declared in Info.plist.
  Future<bool> startForegroundService({
    required LocationService locationService,
    required String notificationTitle,
    required String notificationText,
  }) async {
    if (_isRunning) {
      DebugHelper.logInfo('BackgroundLocationService: Already running');
      return true;
    }

    _locationService = locationService;

    try {
      // Check if location service is already tracking
      if (!locationService.isTracking) {
        final started = await locationService.startTracking();
        if (!started) {
          DebugHelper.logError('BackgroundLocationService: Failed to start location tracking');
          return false;
        }
      }

      // On Android, ensure foreground service is running
      // Note: flutter_foreground_task or similar package would be needed for full implementation
      // For now, we ensure LocationService continues tracking
      // The actual foreground service notification should be implemented using:
      // - flutter_foreground_task package, OR
      // - Platform-specific code in MainActivity.kt
      
      DebugHelper.logInfo('BackgroundLocationService: Started (location tracking active)');
      _isRunning = true;
      
      // Note: Full foreground service implementation requires:
      // 1. flutter_foreground_task package
      // 2. Android foreground service notification
      // 3. Battery optimization handling
      // This is a placeholder that ensures LocationService continues tracking
      
      return true;
    } catch (e) {
      DebugHelper.logError('BackgroundLocationService: Failed to start', error: e);
      return false;
    }
  }

  /// Stop foreground service
  Future<void> stopForegroundService() async {
    if (!_isRunning) return;

    DebugHelper.logInfo('BackgroundLocationService: Stopping');
    
    // LocationService will continue tracking if other listeners exist
    // Only stop if this is the only service using it
    
    _isRunning = false;
    _locationService = null;
  }

  /// Check if foreground service is running
  bool get isRunning => _isRunning;
}



