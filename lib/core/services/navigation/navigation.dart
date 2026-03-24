/// ============================================================================
/// NAVIGATION SYSTEM - BARREL EXPORT
/// ============================================================================
/// Production-ready navigation system for Flutter delivery apps.
///
/// COMPONENTS:
/// - BackgroundLocationManager: GPS tracking in foreground/background
/// - EnhancedNavigationCameraController: Smooth camera following with tilt/rotation
/// - EfficientPolylineManager: Optimized route polyline rendering
/// - NavigationIsolateService: Off-thread route calculations
/// - NavigationManager: High-level coordinator for all components
///
/// QUICK START:
/// ```dart
/// import 'package:delivery/core/services/navigation/navigation.dart';
///
/// // Initialize once at app startup
/// final navManager = NavigationManager();
/// await navManager.initialize();
///
/// // In your map widget
/// GoogleMap(
///   onMapCreated: (controller) => navManager.attachMap(controller),
///   polylines: navManager.polylines,
///   markers: navManager.markers,
///   onCameraMoveStarted: navManager.onUserGesture,
///   onCameraIdle: navManager.onCameraIdle,
/// )
///
/// // Start navigation
/// await navManager.startNavigation(
///   routePoints: routeFromAPI,
///   destination: destinationLatLng,
/// );
/// ```
/// ============================================================================

library navigation;

// Core services
export 'background_location_manager.dart';
export 'enhanced_camera_controller.dart';
export 'efficient_polyline_manager.dart';
export 'navigation_isolate_service.dart';

// High-level manager
export 'navigation_manager.dart';

// Example widget
export 'navigation_map_widget.dart';
