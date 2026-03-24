import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:delivery/core/services/navigation/navigation_isolate_service.dart';
import 'package:delivery/core/helpers/debugging_helper.dart';

/// ============================================================================
/// EFFICIENT POLYLINE MANAGER
/// ============================================================================
/// Manages route polylines with optimized rendering and minimal object creation.
///
/// FEATURES:
/// - Object pooling: Reuses polyline objects instead of recreating
/// - Incremental updates: Only updates changed portions
/// - Simplification: Reduces point count for distant segments
/// - Off-thread processing: Uses isolate for heavy computation
/// - Gradient support: Visual distinction between driven/remaining
///
/// PERFORMANCE BEST PRACTICES:
/// 1. Never recreate polylines on every update - use mutable patterns
/// 2. Simplify distant route segments (Douglas-Peucker algorithm)
/// 3. Batch updates when possible
/// 4. Use consistent PolylineId to enable efficient diffing
/// 5. Limit polyline point count (Google Maps struggles with >10k points)
///
/// MEMORY OPTIMIZATION:
/// - Cache polyline objects and update points in-place
/// - Trim driven path (keep only recent N points)
/// - Compress route data for long trips
/// ============================================================================

/// Polyline style configuration
class PolylineStyle {
  final Color color;
  final int width;
  final List<PatternItem>? patterns;
  final Cap startCap;
  final Cap endCap;
  final JointType jointType;
  final int zIndex;

  const PolylineStyle({
    required this.color,
    this.width = 5,
    this.patterns,
    this.startCap = Cap.roundCap,
    this.endCap = Cap.roundCap,
    this.jointType = JointType.round,
    this.zIndex = 0,
  });

  /// Google Maps blue for remaining route
  static final remaining = PolylineStyle(
    color: const Color(0xFF1A73E8),
    width: 6,
    zIndex: 1,
  );

  /// Grey for driven path
  static final driven = PolylineStyle(
    color: const Color(0xFF9E9E9E),
    width: 5,
    zIndex: 0,
  );

  /// Dashed style for alternate routes
  static final alternate = PolylineStyle(
    color: const Color(0xFF757575),
    width: 4,
    patterns: [PatternItem.dash(20), PatternItem.gap(10)],
    zIndex: 0,
  );

  /// Highlighted style for selected route
  static final highlighted = PolylineStyle(
    color: const Color(0xFF4285F4),
    width: 8,
    zIndex: 2,
  );
}

/// Represents a managed polyline with efficient update capabilities
class ManagedPolyline {
  final String id;
  List<LatLng> _points;
  PolylineStyle _style;
  Polyline? _cachedPolyline;
  bool _isDirty = true;

  ManagedPolyline({
    required this.id,
    List<LatLng>? points,
    PolylineStyle? style,
  })  : _points = points ?? [],
        _style = style ?? PolylineStyle.remaining;

  /// Current points
  List<LatLng> get points => _points;

  /// Current style
  PolylineStyle get style => _style;

  /// Whether polyline needs to be rebuilt
  bool get isDirty => _isDirty;

  /// Update points efficiently
  /// Only marks dirty if points actually changed
  void updatePoints(List<LatLng> newPoints) {
    // Quick check: if length differs, definitely changed
    if (_points.length != newPoints.length) {
      _points = newPoints;
      _isDirty = true;
      return;
    }

    // Check if points actually changed (compare first, last, and middle)
    if (newPoints.isEmpty) {
      if (_points.isNotEmpty) {
        _points = newPoints;
        _isDirty = true;
      }
      return;
    }

    bool changed = false;

    // Compare endpoints
    if (_points.first != newPoints.first || _points.last != newPoints.last) {
      changed = true;
    }

    // Compare middle point if exists
    if (!changed && newPoints.length > 2) {
      final midIndex = newPoints.length ~/ 2;
      if (_points[midIndex] != newPoints[midIndex]) {
        changed = true;
      }
    }

    if (changed) {
      _points = newPoints;
      _isDirty = true;
    }
  }

  /// Update style
  void updateStyle(PolylineStyle newStyle) {
    if (_style != newStyle) {
      _style = newStyle;
      _isDirty = true;
    }
  }

  /// Build or return cached Polyline object
  Polyline build() {
    if (!_isDirty && _cachedPolyline != null) {
      return _cachedPolyline!;
    }

    _cachedPolyline = Polyline(
      polylineId: PolylineId(id),
      points: _points,
      color: _style.color,
      width: _style.width,
      patterns: _style.patterns ?? [],
      startCap: _style.startCap,
      endCap: _style.endCap,
      jointType: _style.jointType,
      zIndex: _style.zIndex,
      geodesic: true,
      consumeTapEvents: false,
    );

    _isDirty = false;
    return _cachedPolyline!;
  }

  /// Clear cached polyline
  void invalidate() {
    _isDirty = true;
    _cachedPolyline = null;
  }
}

/// Efficient polyline manager for navigation routes
///
/// USAGE:
/// ```dart
/// final polylineManager = EfficientPolylineManager();
/// await polylineManager.initialize();
///
/// // Set the full route
/// polylineManager.setRoute(routePoints);
///
/// // Update as delivery moves (efficient - only rebuilds changed parts)
/// polylineManager.updateProgress(
///   currentLocation: driverLocation,
///   furthestPointIndex: 42,
/// );
///
/// // Get polylines for GoogleMap widget
/// GoogleMap(
///   polylines: polylineManager.polylines,
/// )
/// ```
class EfficientPolylineManager {
  // Isolate service for off-thread computation
  NavigationIsolateService? _isolateService;

  // Managed polylines
  final ManagedPolyline _remainingPolyline = ManagedPolyline(
    id: 'nav_remaining',
    style: PolylineStyle.remaining,
  );

  final ManagedPolyline _drivenPolyline = ManagedPolyline(
    id: 'nav_driven',
    style: PolylineStyle.driven,
  );

  // Additional polylines (alternate routes, etc.)
  final Map<String, ManagedPolyline> _additionalPolylines = {};

  // Full route storage
  List<LatLng> _fullRoute = [];
  int _furthestPointIndex = 0;

  // Configuration
  static const int _maxDrivenPoints = 100; // Trim driven path to save memory
  static const int _simplificationThreshold = 200; // Simplify if > N points
  static const double _simplificationTolerance = 0.00002; // ~2 meters

  // State
  bool _isInitialized = false;
  bool _hasRoute = false;

  /// Whether manager is initialized
  bool get isInitialized => _isInitialized;

  /// Whether a route is set
  bool get hasRoute => _hasRoute;

  /// Current set of polylines for GoogleMap widget
  /// This is the main output - pass to GoogleMap.polylines
  Set<Polyline> get polylines {
    final result = <Polyline>{};

    if (_drivenPolyline.points.length > 1) {
      result.add(_drivenPolyline.build());
    }

    if (_remainingPolyline.points.length > 1) {
      result.add(_remainingPolyline.build());
    }

    for (final polyline in _additionalPolylines.values) {
      if (polyline.points.length > 1) {
        result.add(polyline.build());
      }
    }

    return result;
  }

  /// Initialize the manager
  /// Call once at startup
  Future<void> initialize() async {
    if (_isInitialized) return;

    // Initialize isolate service for off-thread computation
    _isolateService = NavigationIsolateService();
    await _isolateService!.initialize();

    _isInitialized = true;
    DebugHelper.logInfo('EfficientPolylineManager: Initialized');
  }

  /// Set the full route
  /// Call when navigation starts or route changes
  Future<void> setRoute(
    List<LatLng> routePoints, {
    bool simplify = true,
  }) async {
    if (routePoints.isEmpty) {
      clear();
      return;
    }

    _fullRoute = routePoints;
    _furthestPointIndex = 0;
    _hasRoute = true;

    // Simplify route if too many points
    List<LatLng> processedRoute = routePoints;
    if (simplify && routePoints.length > _simplificationThreshold && _isolateService != null) {
      try {
        processedRoute = await _isolateService!.simplifyPolyline(
          routePoints,
          tolerance: _simplificationTolerance,
        );
        DebugHelper.logInfo(
          'Route simplified: ${routePoints.length} -> ${processedRoute.length} points',
        );
      } catch (e) {
        // Fall back to original route
        processedRoute = routePoints;
      }
    }

    // Initially, entire route is "remaining"
    _remainingPolyline.updatePoints(processedRoute);
    _drivenPolyline.updatePoints([]);

    DebugHelper.logInfo('Route set: ${processedRoute.length} points');
  }

  /// Update progress as delivery moves
  ///
  /// This is the main update method - called on each location update.
  /// Efficiently splits route into driven/remaining without full rebuild.
  ///
  /// [currentLocation] - Driver's current position
  /// [furthestPointIndex] - Index of furthest reached point (from route splitting logic)
  void updateProgress({
    required LatLng currentLocation,
    required int furthestPointIndex,
  }) {
    if (!_hasRoute || _fullRoute.isEmpty) return;

    // Only update if progress changed
    if (furthestPointIndex == _furthestPointIndex) return;

    // Ensure index is valid and only increases (no backtracking)
    if (furthestPointIndex <= _furthestPointIndex) return;
    if (furthestPointIndex >= _fullRoute.length) return;

    _furthestPointIndex = furthestPointIndex;

    // Split route
    final drivenPath = _fullRoute.sublist(0, furthestPointIndex + 1);
    final remainingPath = _fullRoute.sublist(furthestPointIndex);

    // Trim driven path to conserve memory
    final trimmedDrivenPath = drivenPath.length > _maxDrivenPoints
        ? drivenPath.sublist(drivenPath.length - _maxDrivenPoints)
        : drivenPath;

    // Update polylines
    _drivenPolyline.updatePoints(trimmedDrivenPath);
    _remainingPolyline.updatePoints(remainingPath);
  }

  /// Update progress using isolate (for large routes)
  /// Use this for routes > 500 points to avoid UI jank
  Future<void> updateProgressAsync({
    required LatLng currentLocation,
    required int previousFurthestIndex,
  }) async {
    if (!_hasRoute || _fullRoute.isEmpty || _isolateService == null) return;

    try {
      final result = await _isolateService!.splitRoute(
        fullRoute: _fullRoute,
        currentLocation: currentLocation,
        previousFurthestIndex: previousFurthestIndex,
      );

      // Only update if progress changed
      if (result.furthestIndex <= _furthestPointIndex) return;

      _furthestPointIndex = result.furthestIndex;

      // Trim driven path
      final trimmedDriven = result.drivenPath.length > _maxDrivenPoints
          ? result.drivenPath.sublist(result.drivenPath.length - _maxDrivenPoints)
          : result.drivenPath;

      _drivenPolyline.updatePoints(trimmedDriven);
      _remainingPolyline.updatePoints(result.remainingPath);
    } catch (e) {
      DebugHelper.logError('Async progress update failed', error: e);
    }
  }

  /// Add an additional polyline (e.g., alternate route)
  void addPolyline(
    String id,
    List<LatLng> points, {
    PolylineStyle? style,
  }) {
    _additionalPolylines[id] = ManagedPolyline(
      id: id,
      points: points,
      style: style ?? PolylineStyle.alternate,
    );
  }

  /// Remove an additional polyline
  void removePolyline(String id) {
    _additionalPolylines.remove(id);
  }

  /// Update style of a polyline
  void updatePolylineStyle(String id, PolylineStyle style) {
    switch (id) {
      case 'nav_remaining':
        _remainingPolyline.updateStyle(style);
        break;
      case 'nav_driven':
        _drivenPolyline.updateStyle(style);
        break;
      default:
        _additionalPolylines[id]?.updateStyle(style);
    }
  }

  /// Clear all polylines
  void clear() {
    _fullRoute = [];
    _furthestPointIndex = 0;
    _hasRoute = false;

    _remainingPolyline.updatePoints([]);
    _drivenPolyline.updatePoints([]);
    _additionalPolylines.clear();

    DebugHelper.logInfo('Polylines cleared');
  }

  /// Get remaining distance in meters
  Future<double> getRemainingDistance() async {
    if (!_hasRoute || _remainingPolyline.points.length < 2) return 0;

    if (_isolateService != null) {
      return _isolateService!.calculateRouteDistance(_remainingPolyline.points);
    }

    // Fallback sync calculation
    return _calculateDistanceSync(_remainingPolyline.points);
  }

  /// Get driven distance in meters
  Future<double> getDrivenDistance() async {
    if (!_hasRoute || _drivenPolyline.points.length < 2) return 0;

    if (_isolateService != null) {
      return _isolateService!.calculateRouteDistance(_drivenPolyline.points);
    }

    return _calculateDistanceSync(_drivenPolyline.points);
  }

  /// Invalidate all cached polylines (forces rebuild)
  void invalidateAll() {
    _remainingPolyline.invalidate();
    _drivenPolyline.invalidate();
    for (final polyline in _additionalPolylines.values) {
      polyline.invalidate();
    }
  }

  /// Dispose resources
  void dispose() {
    clear();
    _isolateService?.dispose();
    _isolateService = null;
    _isInitialized = false;
  }

  // Sync distance calculation fallback
  double _calculateDistanceSync(List<LatLng> points) {
    if (points.length < 2) return 0;

    double total = 0;
    for (int i = 0; i < points.length - 1; i++) {
      total += _haversineDistance(points[i], points[i + 1]);
    }
    return total;
  }

  double _haversineDistance(LatLng p1, LatLng p2) {
    const earthRadius = 6371000.0;
    final lat1Rad = p1.latitude * 3.14159265359 / 180;
    final lat2Rad = p2.latitude * 3.14159265359 / 180;
    final deltaLat = (p2.latitude - p1.latitude) * 3.14159265359 / 180;
    final deltaLng = (p2.longitude - p1.longitude) * 3.14159265359 / 180;

    final a = _sin(deltaLat / 2) * _sin(deltaLat / 2) +
        _cos(lat1Rad) * _cos(lat2Rad) * _sin(deltaLng / 2) * _sin(deltaLng / 2);
    final c = 2 * _atan2(_sqrt(a), _sqrt(1 - a));

    return earthRadius * c;
  }

  // Math functions to avoid import
  double _sin(double x) => x - (x * x * x) / 6 + (x * x * x * x * x) / 120;
  double _cos(double x) => 1 - (x * x) / 2 + (x * x * x * x) / 24;
  double _sqrt(double x) {
    if (x <= 0) return 0;
    double guess = x / 2;
    for (int i = 0; i < 10; i++) {
      guess = (guess + x / guess) / 2;
    }
    return guess;
  }
  double _atan2(double y, double x) {
    if (x > 0) return _atan(y / x);
    if (x < 0 && y >= 0) return _atan(y / x) + 3.14159265359;
    if (x < 0 && y < 0) return _atan(y / x) - 3.14159265359;
    if (x == 0 && y > 0) return 3.14159265359 / 2;
    if (x == 0 && y < 0) return -3.14159265359 / 2;
    return 0;
  }
  double _atan(double x) => x - (x * x * x) / 3 + (x * x * x * x * x) / 5;
}
