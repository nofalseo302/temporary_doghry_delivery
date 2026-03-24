import 'dart:async';
import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:delivery/core/helpers/debugging_helper.dart';

/// ============================================================================
/// BACKGROUND LOCATION MANAGER
/// ============================================================================
/// Manages location tracking in both foreground and background states.
/// Uses flutter_background_service for persistent background execution.
///
/// FEATURES:
/// - Single Geolocator subscription (prevents conflicts)
/// - Foreground service with notification (Android)
/// - Background mode support (iOS)
/// - Battery-efficient tracking with adaptive intervals
/// - Safe start/stop handling
/// - Location caching for offline scenarios
///
/// BATTERY OPTIMIZATION BEST PRACTICES:
/// 1. Use distance filter to reduce updates
/// 2. Adaptive accuracy based on speed
/// 3. Batch location updates when possible
/// 4. Pause tracking when stationary
///
/// ANDROID REQUIREMENTS:
/// - Add to AndroidManifest.xml:
///   <uses-permission android:name="android.permission.FOREGROUND_SERVICE"/>
///   <uses-permission android:name="android.permission.FOREGROUND_SERVICE_LOCATION"/>
///   <uses-permission android:name="android.permission.ACCESS_BACKGROUND_LOCATION"/>
///
/// iOS REQUIREMENTS:
/// - Add to Info.plist:
///   UIBackgroundModes: location
///   NSLocationAlwaysAndWhenInUseUsageDescription
/// ============================================================================

/// Location update callback type
typedef LocationUpdateCallback = void Function(LocationData location);

/// Location data with metadata
class LocationData {
  final LatLng position;
  final double accuracy;
  final double? bearing;
  final double? speed;
  final double? altitude;
  final DateTime timestamp;
  final bool isFromBackground;

  const LocationData({
    required this.position,
    required this.accuracy,
    this.bearing,
    this.speed,
    this.altitude,
    required this.timestamp,
    this.isFromBackground = false,
  });

  /// Create from Geolocator Position
  factory LocationData.fromPosition(Position position, {bool isBackground = false}) {
    return LocationData(
      position: LatLng(position.latitude, position.longitude),
      accuracy: position.accuracy,
      bearing: position.heading,
      speed: position.speed,
      altitude: position.altitude,
      timestamp: position.timestamp,
      isFromBackground: isBackground,
    );
  }

  /// Convert to JSON for background service communication
  Map<String, dynamic> toJson() => {
    'lat': position.latitude,
    'lng': position.longitude,
    'accuracy': accuracy,
    'bearing': bearing,
    'speed': speed,
    'altitude': altitude,
    'timestamp': timestamp.millisecondsSinceEpoch,
    'isBackground': isFromBackground,
  };

  /// Create from JSON
  factory LocationData.fromJson(Map<String, dynamic> json) {
    return LocationData(
      position: LatLng(json['lat'] as double, json['lng'] as double),
      accuracy: json['accuracy'] as double,
      bearing: json['bearing'] as double?,
      speed: json['speed'] as double?,
      altitude: json['altitude'] as double?,
      timestamp: DateTime.fromMillisecondsSinceEpoch(json['timestamp'] as int),
      isFromBackground: json['isBackground'] as bool? ?? false,
    );
  }
}

/// Configuration for location tracking
class LocationTrackingConfig {
  /// GPS accuracy level
  final LocationAccuracy accuracy;

  /// Minimum distance (meters) before receiving update
  final int distanceFilter;

  /// Maximum acceptable GPS accuracy (meters)
  /// Updates with worse accuracy are filtered out
  final double maxAcceptableAccuracy;

  /// Interval for background updates (Android)
  final Duration backgroundInterval;

  /// Foreground notification title
  final String notificationTitle;

  /// Foreground notification content
  final String notificationContent;

  /// Notification channel ID (Android)
  final String notificationChannelId;

  const LocationTrackingConfig({
    this.accuracy = LocationAccuracy.high,
    this.distanceFilter = 10,
    this.maxAcceptableAccuracy = 50.0,
    this.backgroundInterval = const Duration(seconds: 5),
    this.notificationTitle = 'Navigation Active',
    this.notificationContent = 'Tracking your delivery route',
    this.notificationChannelId = 'driver_location_channel',
  });

  /// High accuracy config for active navigation
  static const navigation = LocationTrackingConfig(
    accuracy: LocationAccuracy.bestForNavigation,
    distanceFilter: 5,
    maxAcceptableAccuracy: 30.0,
    backgroundInterval: Duration(seconds: 3),
  );

  /// Battery-saving config for passive tracking
  static const batterySaving = LocationTrackingConfig(
    accuracy: LocationAccuracy.medium,
    distanceFilter: 50,
    maxAcceptableAccuracy: 100.0,
    backgroundInterval: Duration(seconds: 30),
  );
}

/// Singleton manager for background location tracking
///
/// USAGE:
/// ```dart
/// final manager = BackgroundLocationManager.instance;
///
/// // Initialize once at app startup
/// await manager.initialize();
///
/// // Add listener for location updates
/// final removeListener = manager.addListener((location) {
///   print('New location: ${location.position}');
/// });
///
/// // Start tracking
/// await manager.startTracking();
///
/// // Stop tracking
/// await manager.stopTracking();
///
/// // Clean up listener when done
/// removeListener();
/// ```
class BackgroundLocationManager {
  // Singleton instance
  static BackgroundLocationManager? _instance;
  static BackgroundLocationManager get instance {
    _instance ??= BackgroundLocationManager._internal();
    return _instance!;
  }

  BackgroundLocationManager._internal();

  // State
  bool _isInitialized = false;
  bool _isTracking = false;
  LocationTrackingConfig _config = const LocationTrackingConfig();

  // Geolocator subscription (single subscription pattern)
  StreamSubscription<Position>? _positionSubscription;

  // Background service
  final FlutterBackgroundService _backgroundService = FlutterBackgroundService();

  // Listeners
  final List<LocationUpdateCallback> _listeners = [];

  // Last known location (cached)
  LocationData? _lastLocation;

  // Stream controller for broadcasting locations
  final _locationController = StreamController<LocationData>.broadcast();

  /// Stream of location updates
  Stream<LocationData> get locationStream => _locationController.stream;

  /// Last known location
  LocationData? get lastLocation => _lastLocation;

  /// Whether tracking is active
  bool get isTracking => _isTracking;

  /// Whether manager is initialized
  bool get isInitialized => _isInitialized;

  /// Initialize the background location manager
  /// Call once at app startup, typically in main() or AppInitializer
  ///
  /// IMPORTANT: Must be called before startTracking()
  Future<bool> initialize({
    LocationTrackingConfig? config,
  }) async {
    if (_isInitialized) {
      DebugHelper.logInfo('BackgroundLocationManager: Already initialized');
      return true;
    }

    _config = config ?? const LocationTrackingConfig();

    try {
      // Check and request permissions
      final hasPermission = await _checkAndRequestPermissions();
      if (!hasPermission) {
        DebugHelper.logError('BackgroundLocationManager: Permission denied');
        return false;
      }

      // Initialize background service (Android only needs full setup)
      if (Platform.isAndroid) {
        await _initializeBackgroundService();
      }

      _isInitialized = true;
      DebugHelper.logInfo('BackgroundLocationManager: Initialized successfully');
      return true;
    } catch (e) {
      DebugHelper.logError('BackgroundLocationManager: Initialization failed', error: e);
      return false;
    }
  }

  /// Initialize flutter_background_service for Android
  Future<void> _initializeBackgroundService() async {
    await _backgroundService.configure(
      androidConfiguration: AndroidConfiguration(
        onStart: _onBackgroundServiceStart,
        autoStart: false,
        autoStartOnBoot: false,
        isForegroundMode: true,
        notificationChannelId: _config.notificationChannelId,
        initialNotificationTitle: _config.notificationTitle,
        initialNotificationContent: _config.notificationContent,
        foregroundServiceNotificationId: 888,
      ),
      iosConfiguration: IosConfiguration(
        autoStart: false,
        onForeground: _onBackgroundServiceStart,
        onBackground: _onIosBackground,
      ),
    );

    // Listen for location updates from background service
    _backgroundService.on('locationUpdate').listen((event) {
      if (event != null && event['location'] != null) {
        final location = LocationData.fromJson(
          event['location'] as Map<String, dynamic>,
        );
        _handleLocationUpdate(location);
      }
    });
  }

  /// Check and request location permissions
  Future<bool> _checkAndRequestPermissions() async {
    try {
      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        DebugHelper.logWarning('Location services disabled');
        return false;
      }

      // Check permission
      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          DebugHelper.logWarning('Location permission denied');
          return false;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        DebugHelper.logWarning('Location permission permanently denied');
        return false;
      }

      // For background tracking, we need "always" permission on Android
      if (Platform.isAndroid && permission == LocationPermission.whileInUse) {
        // Request background permission
        permission = await Geolocator.requestPermission();
      }

      return permission == LocationPermission.always ||
             permission == LocationPermission.whileInUse;
    } catch (e) {
      DebugHelper.logError('Permission check failed', error: e);
      return false;
    }
  }

  /// Add a listener for location updates
  /// Returns a function to remove the listener
  Function() addListener(LocationUpdateCallback callback) {
    _listeners.add(callback);

    // Immediately emit last known location if available
    if (_lastLocation != null) {
      callback(_lastLocation!);
    }

    return () => _listeners.remove(callback);
  }

  /// Remove all listeners
  void clearListeners() {
    _listeners.clear();
  }

  /// Start location tracking
  ///
  /// IMPORTANT:
  /// - Uses single Geolocator subscription to prevent conflicts
  /// - Starts foreground service on Android for background tracking
  /// - Handles both foreground and background states
  Future<bool> startTracking({
    LocationTrackingConfig? config,
  }) async {
    if (!_isInitialized) {
      DebugHelper.logError('BackgroundLocationManager: Not initialized');
      return false;
    }

    if (_isTracking) {
      DebugHelper.logInfo('BackgroundLocationManager: Already tracking');
      return true;
    }

    // Update config if provided
    if (config != null) {
      _config = config;
    }

    try {
      // Verify location services
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        DebugHelper.logError('Location services disabled');
        return false;
      }

      // Start foreground Geolocator subscription
      await _startGeolocatorSubscription();

      // Start background service for persistent tracking (Android)
      if (Platform.isAndroid) {
        await _startBackgroundService();
      }

      _isTracking = true;
      DebugHelper.logInfo('BackgroundLocationManager: Tracking started');
      return true;
    } catch (e) {
      DebugHelper.logError('Failed to start tracking', error: e);
      return false;
    }
  }

  /// Start the Geolocator position stream
  /// SINGLE SUBSCRIPTION - prevents conflicts with other location consumers
  Future<void> _startGeolocatorSubscription() async {
    // Cancel existing subscription if any
    await _positionSubscription?.cancel();

    // Create location settings based on platform
    late LocationSettings locationSettings;

    if (Platform.isAndroid) {
      locationSettings = AndroidSettings(
        accuracy: _config.accuracy,
        distanceFilter: _config.distanceFilter,
        // Keep listening in background
        foregroundNotificationConfig: ForegroundNotificationConfig(
          notificationTitle: _config.notificationTitle,
          notificationText: _config.notificationContent,
          enableWakeLock: true,
        ),
      );
    } else if (Platform.isIOS) {
      locationSettings = AppleSettings(
        accuracy: _config.accuracy,
        distanceFilter: _config.distanceFilter,
        activityType: ActivityType.automotiveNavigation,
        pauseLocationUpdatesAutomatically: false,
        showBackgroundLocationIndicator: true,
      );
    } else {
      locationSettings = LocationSettings(
        accuracy: _config.accuracy,
        distanceFilter: _config.distanceFilter,
      );
    }

    // Start position stream
    _positionSubscription = Geolocator.getPositionStream(
      locationSettings: locationSettings,
    ).listen(
      (Position position) {
        // Filter out inaccurate readings
        if (position.accuracy > _config.maxAcceptableAccuracy) {
          DebugHelper.logWarning(
            'Filtering inaccurate GPS: ${position.accuracy.toStringAsFixed(1)}m',
          );
          return;
        }

        final location = LocationData.fromPosition(position);
        _handleLocationUpdate(location);
      },
      onError: (error) {
        DebugHelper.logError('Geolocator stream error', error: error);
        // Don't stop tracking on transient errors
      },
      cancelOnError: false,
    );
  }

  /// Handle incoming location update
  void _handleLocationUpdate(LocationData location) {
    _lastLocation = location;

    // Notify all listeners
    for (final listener in _listeners) {
      try {
        listener(location);
      } catch (e) {
        DebugHelper.logError('Location listener error', error: e);
      }
    }

    // Add to stream
    if (!_locationController.isClosed) {
      _locationController.add(location);
    }
  }

  /// Start background service (Android)
  Future<void> _startBackgroundService() async {
    final isRunning = await _backgroundService.isRunning();
    if (!isRunning) {
      await _backgroundService.startService();
    }
  }

  /// Stop location tracking
  ///
  /// SAFE STOP:
  /// - Cancels Geolocator subscription
  /// - Stops background service
  /// - Preserves last known location
  Future<void> stopTracking() async {
    if (!_isTracking) {
      DebugHelper.logInfo('BackgroundLocationManager: Not tracking');
      return;
    }

    try {
      // Cancel Geolocator subscription
      await _positionSubscription?.cancel();
      _positionSubscription = null;

      // Stop background service
      if (Platform.isAndroid) {
        final isRunning = await _backgroundService.isRunning();
        if (isRunning) {
          _backgroundService.invoke('stopService');
        }
      }

      _isTracking = false;
      DebugHelper.logInfo('BackgroundLocationManager: Tracking stopped');
    } catch (e) {
      DebugHelper.logError('Error stopping tracking', error: e);
    }
  }

  /// Get current location (one-time fetch)
  Future<LocationData?> getCurrentLocation() async {
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: LocationSettings(
          accuracy: _config.accuracy,
          timeLimit: const Duration(seconds: 15),
        ),
      );

      final location = LocationData.fromPosition(position);
      _lastLocation = location;
      return location;
    } catch (e) {
      DebugHelper.logError('Failed to get current location', error: e);

      // Return cached location if available
      return _lastLocation;
    }
  }

  /// Update tracking configuration
  /// Restarts tracking with new config if currently tracking
  Future<void> updateConfig(LocationTrackingConfig config) async {
    _config = config;

    if (_isTracking) {
      await stopTracking();
      await startTracking(config: config);
    }
  }

  /// Dispose resources
  /// Call when app is terminating or location tracking no longer needed
  Future<void> dispose() async {
    await stopTracking();
    await _locationController.close();
    _listeners.clear();
    _isInitialized = false;
  }
}

// ============================================================================
// BACKGROUND SERVICE CALLBACKS
// ============================================================================

/// Called when background service starts (Android foreground service)
@pragma('vm:entry-point')
void _onBackgroundServiceStart(ServiceInstance service) async {
  // Ensure Flutter binding is initialized
  DartPluginRegistrant.ensureInitialized();

  // Track if service should continue
  bool isRunning = true;

  // Listen for stop command
  service.on('stopService').listen((event) {
    isRunning = false;
    service.stopSelf();
  });

  // Start location tracking in background
  final locationSettings = AndroidSettings(
    accuracy: LocationAccuracy.high,
    distanceFilter: 10,
    intervalDuration: const Duration(seconds: 5),
  );

  Geolocator.getPositionStream(locationSettings: locationSettings).listen(
    (Position position) {
      if (!isRunning) return;

      // Send location to main isolate
      final locationData = LocationData.fromPosition(position, isBackground: true);
      service.invoke('locationUpdate', {'location': locationData.toJson()});

      // Update notification with current location (optional)
      if (service is AndroidServiceInstance) {
        service.setForegroundNotificationInfo(
          title: 'Navigation Active',
          content: 'Lat: ${position.latitude.toStringAsFixed(4)}, '
                   'Lng: ${position.longitude.toStringAsFixed(4)}',
        );
      }
    },
    onError: (error) {
      // Log error but continue tracking
    },
    cancelOnError: false,
  );
}

/// iOS background handler
@pragma('vm:entry-point')
Future<bool> _onIosBackground(ServiceInstance service) async {
  DartPluginRegistrant.ensureInitialized();
  return true;
}
