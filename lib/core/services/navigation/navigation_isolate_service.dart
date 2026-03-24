import 'dart:async';
import 'dart:isolate';
import 'dart:math' as math;
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// ============================================================================
/// NAVIGATION ISOLATE SERVICE
/// ============================================================================
/// Offloads heavy computation to a background isolate to prevent UI jank.
///
/// Features:
/// - Route distance calculations run off main thread
/// - Polyline point processing in isolate
/// - Route splitting without blocking UI
/// - Bearing calculations for large datasets
///
/// PERFORMANCE BEST PRACTICES:
/// - Avoid frequent isolate spawning (expensive) - use persistent isolate
/// - Batch operations when possible
/// - Use SendPort/ReceivePort for communication
/// - Keep message sizes reasonable (< 1MB)
/// ============================================================================

/// Message types for isolate communication
enum IsolateTaskType {
  calculateRouteDistance,
  splitRoute,
  simplifyPolyline,
  calculateBearing,
  batchProcess,
}

/// Task message sent to isolate
class IsolateTask {
  final IsolateTaskType type;
  final Map<String, dynamic> data;
  final SendPort responsePort;

  IsolateTask({
    required this.type,
    required this.data,
    required this.responsePort,
  });
}

/// Result from isolate computation
class IsolateResult {
  final bool success;
  final dynamic data;
  final String? error;

  IsolateResult({
    required this.success,
    this.data,
    this.error,
  });
}

/// Route split result from isolate
class RouteSplitData {
  final List<List<double>> drivenPath;
  final List<List<double>> remainingPath;
  final int furthestPointIndex;

  RouteSplitData({
    required this.drivenPath,
    required this.remainingPath,
    required this.furthestPointIndex,
  });
}

/// Service for running heavy navigation computations in a background isolate
///
/// USAGE:
/// ```dart
/// final isolateService = NavigationIsolateService();
/// await isolateService.initialize();
///
/// // Calculate distance off main thread
/// final distance = await isolateService.calculateRouteDistance(routePoints);
///
/// // Clean up when done
/// isolateService.dispose();
/// ```
class NavigationIsolateService {
  Isolate? _isolate;
  SendPort? _sendPort;
  ReceivePort? _receivePort;
  final _responseCompleters = <int, Completer<IsolateResult>>{};
  int _taskId = 0;
  bool _isInitialized = false;

  /// Check if isolate is ready
  bool get isInitialized => _isInitialized;

  /// Initialize the background isolate
  /// Call this once at app startup or when navigation begins
  Future<void> initialize() async {
    if (_isInitialized) return;

    _receivePort = ReceivePort();

    // Spawn isolate with entry point
    _isolate = await Isolate.spawn(
      _isolateEntryPoint,
      _receivePort!.sendPort,
    );

    // Wait for isolate to send its SendPort
    final completer = Completer<SendPort>();
    _receivePort!.listen((message) {
      if (message is SendPort) {
        completer.complete(message);
      } else if (message is Map<String, dynamic>) {
        // Handle task response
        final taskId = message['taskId'] as int;
        final result = IsolateResult(
          success: message['success'] as bool,
          data: message['data'],
          error: message['error'] as String?,
        );
        _responseCompleters[taskId]?.complete(result);
        _responseCompleters.remove(taskId);
      }
    });

    _sendPort = await completer.future;
    _isInitialized = true;
  }

  /// Calculate route distance in background isolate
  /// Returns distance in meters
  Future<double> calculateRouteDistance(List<LatLng> routePoints) async {
    if (!_isInitialized) {
      // Fallback to sync calculation if isolate not ready
      return _calculateRouteDistanceSync(routePoints);
    }

    // Convert LatLng to serializable format
    final pointsData = routePoints
        .map((p) => [p.latitude, p.longitude])
        .toList();

    final result = await _sendTask(
      IsolateTaskType.calculateRouteDistance,
      {'points': pointsData},
    );

    if (result.success) {
      return result.data as double;
    }

    // Fallback on error
    return _calculateRouteDistanceSync(routePoints);
  }

  /// Split route into driven/remaining portions in background
  /// Returns RouteSplitData with serializable coordinates
  Future<({List<LatLng> drivenPath, List<LatLng> remainingPath, int furthestIndex})>
      splitRoute({
    required List<LatLng> fullRoute,
    required LatLng currentLocation,
    required int previousFurthestIndex,
    double thresholdMeters = 20.0,
  }) async {
    if (!_isInitialized || fullRoute.length < 50) {
      // For small routes or uninitialized isolate, use sync version
      return _splitRouteSync(
        fullRoute: fullRoute,
        currentLocation: currentLocation,
        previousFurthestIndex: previousFurthestIndex,
        thresholdMeters: thresholdMeters,
      );
    }

    final routeData = fullRoute.map((p) => [p.latitude, p.longitude]).toList();

    final result = await _sendTask(
      IsolateTaskType.splitRoute,
      {
        'route': routeData,
        'currentLat': currentLocation.latitude,
        'currentLng': currentLocation.longitude,
        'previousIndex': previousFurthestIndex,
        'threshold': thresholdMeters,
      },
    );

    if (result.success && result.data != null) {
      final data = result.data as Map<String, dynamic>;
      return (
        drivenPath: (data['driven'] as List)
            .map((p) => LatLng(p[0] as double, p[1] as double))
            .toList(),
        remainingPath: (data['remaining'] as List)
            .map((p) => LatLng(p[0] as double, p[1] as double))
            .toList(),
        furthestIndex: data['furthestIndex'] as int,
      );
    }

    // Fallback
    return _splitRouteSync(
      fullRoute: fullRoute,
      currentLocation: currentLocation,
      previousFurthestIndex: previousFurthestIndex,
      thresholdMeters: thresholdMeters,
    );
  }

  /// Simplify polyline using Douglas-Peucker algorithm in background
  /// Reduces point count while maintaining shape
  ///
  /// BATTERY OPTIMIZATION: Fewer points = less rendering work
  Future<List<LatLng>> simplifyPolyline(
    List<LatLng> points, {
    double tolerance = 0.00001, // ~1 meter at equator
  }) async {
    if (!_isInitialized || points.length < 100) {
      return _simplifyPolylineSync(points, tolerance);
    }

    final pointsData = points.map((p) => [p.latitude, p.longitude]).toList();

    final result = await _sendTask(
      IsolateTaskType.simplifyPolyline,
      {
        'points': pointsData,
        'tolerance': tolerance,
      },
    );

    if (result.success && result.data != null) {
      return (result.data as List)
          .map((p) => LatLng(p[0] as double, p[1] as double))
          .toList();
    }

    return _simplifyPolylineSync(points, tolerance);
  }

  /// Send task to isolate and wait for response
  Future<IsolateResult> _sendTask(
    IsolateTaskType type,
    Map<String, dynamic> data,
  ) async {
    if (_sendPort == null) {
      return IsolateResult(success: false, error: 'Isolate not initialized');
    }

    final taskId = _taskId++;
    final completer = Completer<IsolateResult>();
    _responseCompleters[taskId] = completer;

    _sendPort!.send({
      'taskId': taskId,
      'type': type.index,
      'data': data,
    });

    // Timeout after 5 seconds
    return completer.future.timeout(
      const Duration(seconds: 5),
      onTimeout: () {
        _responseCompleters.remove(taskId);
        return IsolateResult(success: false, error: 'Task timeout');
      },
    );
  }

  /// Dispose isolate resources
  void dispose() {
    _isolate?.kill(priority: Isolate.immediate);
    _isolate = null;
    _receivePort?.close();
    _receivePort = null;
    _sendPort = null;
    _isInitialized = false;
    _responseCompleters.clear();
  }

  // ============================================================================
  // SYNCHRONOUS FALLBACK METHODS (used when isolate unavailable)
  // ============================================================================

  double _calculateRouteDistanceSync(List<LatLng> points) {
    if (points.length < 2) return 0.0;
    double total = 0.0;
    for (int i = 0; i < points.length - 1; i++) {
      total += _haversineDistance(points[i], points[i + 1]);
    }
    return total;
  }

  ({List<LatLng> drivenPath, List<LatLng> remainingPath, int furthestIndex})
      _splitRouteSync({
    required List<LatLng> fullRoute,
    required LatLng currentLocation,
    required int previousFurthestIndex,
    required double thresholdMeters,
  }) {
    if (fullRoute.isEmpty) {
      return (drivenPath: <LatLng>[], remainingPath: <LatLng>[], furthestIndex: 0);
    }

    // Find closest point
    int closestIndex = 0;
    double minDistance = double.infinity;
    for (int i = 0; i < fullRoute.length; i++) {
      final distance = _haversineDistance(currentLocation, fullRoute[i]);
      if (distance < minDistance) {
        minDistance = distance;
        closestIndex = i;
      }
    }

    // Determine furthest index (prevents backtracking)
    int newFurthestIndex = previousFurthestIndex;
    if (closestIndex > previousFurthestIndex) {
      newFurthestIndex = closestIndex;
    }

    // Split at furthest point
    final drivenPath = fullRoute.sublist(0, newFurthestIndex + 1);
    final remainingPath = fullRoute.sublist(newFurthestIndex);

    return (
      drivenPath: drivenPath,
      remainingPath: remainingPath,
      furthestIndex: newFurthestIndex,
    );
  }

  List<LatLng> _simplifyPolylineSync(List<LatLng> points, double tolerance) {
    if (points.length < 3) return points;
    return _douglasPeucker(points, tolerance);
  }

  List<LatLng> _douglasPeucker(List<LatLng> points, double tolerance) {
    if (points.length < 3) return points;

    double maxDistance = 0;
    int maxIndex = 0;

    final first = points.first;
    final last = points.last;

    for (int i = 1; i < points.length - 1; i++) {
      final distance = _perpendicularDistance(points[i], first, last);
      if (distance > maxDistance) {
        maxDistance = distance;
        maxIndex = i;
      }
    }

    if (maxDistance > tolerance) {
      final left = _douglasPeucker(points.sublist(0, maxIndex + 1), tolerance);
      final right = _douglasPeucker(points.sublist(maxIndex), tolerance);
      return [...left.sublist(0, left.length - 1), ...right];
    }

    return [first, last];
  }

  double _perpendicularDistance(LatLng point, LatLng lineStart, LatLng lineEnd) {
    final dx = lineEnd.longitude - lineStart.longitude;
    final dy = lineEnd.latitude - lineStart.latitude;

    if (dx == 0 && dy == 0) {
      return _haversineDistance(point, lineStart);
    }

    final t = ((point.longitude - lineStart.longitude) * dx +
            (point.latitude - lineStart.latitude) * dy) /
        (dx * dx + dy * dy);

    final clampedT = t.clamp(0.0, 1.0);
    final closestPoint = LatLng(
      lineStart.latitude + clampedT * dy,
      lineStart.longitude + clampedT * dx,
    );

    return _haversineDistance(point, closestPoint);
  }

  double _haversineDistance(LatLng p1, LatLng p2) {
    const earthRadius = 6371000.0;
    final lat1Rad = p1.latitude * math.pi / 180;
    final lat2Rad = p2.latitude * math.pi / 180;
    final deltaLat = (p2.latitude - p1.latitude) * math.pi / 180;
    final deltaLng = (p2.longitude - p1.longitude) * math.pi / 180;

    final a = math.sin(deltaLat / 2) * math.sin(deltaLat / 2) +
        math.cos(lat1Rad) * math.cos(lat2Rad) *
        math.sin(deltaLng / 2) * math.sin(deltaLng / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));

    return earthRadius * c;
  }
}

// ============================================================================
// ISOLATE ENTRY POINT (runs in separate thread)
// ============================================================================

/// Entry point for background isolate
/// This function runs entirely in the isolate thread
void _isolateEntryPoint(SendPort mainSendPort) {
  final receivePort = ReceivePort();

  // Send our SendPort to main isolate
  mainSendPort.send(receivePort.sendPort);

  // Listen for tasks
  receivePort.listen((message) {
    if (message is Map<String, dynamic>) {
      final taskId = message['taskId'] as int;
      final typeIndex = message['type'] as int;
      final data = message['data'] as Map<String, dynamic>;
      final type = IsolateTaskType.values[typeIndex];

      try {
        final result = _processTask(type, data);
        mainSendPort.send({
          'taskId': taskId,
          'success': true,
          'data': result,
        });
      } catch (e) {
        mainSendPort.send({
          'taskId': taskId,
          'success': false,
          'error': e.toString(),
        });
      }
    }
  });
}

/// Process task in isolate
dynamic _processTask(IsolateTaskType type, Map<String, dynamic> data) {
  switch (type) {
    case IsolateTaskType.calculateRouteDistance:
      return _isolateCalculateDistance(data);
    case IsolateTaskType.splitRoute:
      return _isolateSplitRoute(data);
    case IsolateTaskType.simplifyPolyline:
      return _isolateSimplifyPolyline(data);
    case IsolateTaskType.calculateBearing:
      return _isolateCalculateBearing(data);
    case IsolateTaskType.batchProcess:
      return _isolateBatchProcess(data);
  }
}

double _isolateCalculateDistance(Map<String, dynamic> data) {
  final points = data['points'] as List;
  if (points.length < 2) return 0.0;

  double total = 0.0;
  for (int i = 0; i < points.length - 1; i++) {
    final p1 = points[i] as List;
    final p2 = points[i + 1] as List;
    total += _isolateHaversine(
      p1[0] as double, p1[1] as double,
      p2[0] as double, p2[1] as double,
    );
  }
  return total;
}

Map<String, dynamic> _isolateSplitRoute(Map<String, dynamic> data) {
  final route = data['route'] as List;
  final currentLat = data['currentLat'] as double;
  final currentLng = data['currentLng'] as double;
  final previousIndex = data['previousIndex'] as int;

  if (route.isEmpty) {
    return {'driven': [], 'remaining': [], 'furthestIndex': 0};
  }

  // Find closest point
  int closestIndex = 0;
  double minDistance = double.infinity;
  for (int i = 0; i < route.length; i++) {
    final p = route[i] as List;
    final distance = _isolateHaversine(
      currentLat, currentLng,
      p[0] as double, p[1] as double,
    );
    if (distance < minDistance) {
      minDistance = distance;
      closestIndex = i;
    }
  }

  // Determine furthest index
  int furthestIndex = previousIndex;
  if (closestIndex > previousIndex) {
    furthestIndex = closestIndex;
  }

  // Split
  final driven = route.sublist(0, furthestIndex + 1);
  final remaining = route.sublist(furthestIndex);

  return {
    'driven': driven,
    'remaining': remaining,
    'furthestIndex': furthestIndex,
  };
}

List<List<double>> _isolateSimplifyPolyline(Map<String, dynamic> data) {
  final points = (data['points'] as List)
      .map((p) => [p[0] as double, p[1] as double])
      .toList();
  final tolerance = data['tolerance'] as double;

  if (points.length < 3) return points;

  return _isolateDouglasPeucker(points, tolerance);
}

List<List<double>> _isolateDouglasPeucker(
  List<List<double>> points,
  double tolerance,
) {
  if (points.length < 3) return points;

  double maxDistance = 0;
  int maxIndex = 0;

  final first = points.first;
  final last = points.last;

  for (int i = 1; i < points.length - 1; i++) {
    final distance = _isolatePerpendicularDistance(points[i], first, last);
    if (distance > maxDistance) {
      maxDistance = distance;
      maxIndex = i;
    }
  }

  if (maxDistance > tolerance) {
    final left = _isolateDouglasPeucker(
      points.sublist(0, maxIndex + 1),
      tolerance,
    );
    final right = _isolateDouglasPeucker(
      points.sublist(maxIndex),
      tolerance,
    );
    return [...left.sublist(0, left.length - 1), ...right];
  }

  return [first, last];
}

double _isolatePerpendicularDistance(
  List<double> point,
  List<double> lineStart,
  List<double> lineEnd,
) {
  final dx = lineEnd[1] - lineStart[1];
  final dy = lineEnd[0] - lineStart[0];

  if (dx == 0 && dy == 0) {
    return _isolateHaversine(point[0], point[1], lineStart[0], lineStart[1]);
  }

  final t = ((point[1] - lineStart[1]) * dx + (point[0] - lineStart[0]) * dy) /
      (dx * dx + dy * dy);

  final clampedT = t.clamp(0.0, 1.0);
  return _isolateHaversine(
    point[0],
    point[1],
    lineStart[0] + clampedT * dy,
    lineStart[1] + clampedT * dx,
  );
}

double _isolateCalculateBearing(Map<String, dynamic> data) {
  final fromLat = data['fromLat'] as double;
  final fromLng = data['fromLng'] as double;
  final toLat = data['toLat'] as double;
  final toLng = data['toLng'] as double;

  final lat1Rad = fromLat * math.pi / 180;
  final lat2Rad = toLat * math.pi / 180;
  final deltaLngRad = (toLng - fromLng) * math.pi / 180;

  final y = math.sin(deltaLngRad) * math.cos(lat2Rad);
  final x = math.cos(lat1Rad) * math.sin(lat2Rad) -
      math.sin(lat1Rad) * math.cos(lat2Rad) * math.cos(deltaLngRad);

  final bearingRad = math.atan2(y, x);
  final bearingDeg = bearingRad * 180 / math.pi;

  return (bearingDeg + 360) % 360;
}

dynamic _isolateBatchProcess(Map<String, dynamic> data) {
  // For batch processing multiple operations
  final operations = data['operations'] as List;
  final results = <dynamic>[];

  for (final op in operations) {
    final typeIndex = op['type'] as int;
    final opData = op['data'] as Map<String, dynamic>;
    results.add(_processTask(IsolateTaskType.values[typeIndex], opData));
  }

  return results;
}

double _isolateHaversine(
  double lat1, double lng1,
  double lat2, double lng2,
) {
  const earthRadius = 6371000.0;
  final lat1Rad = lat1 * math.pi / 180;
  final lat2Rad = lat2 * math.pi / 180;
  final deltaLat = (lat2 - lat1) * math.pi / 180;
  final deltaLng = (lng2 - lng1) * math.pi / 180;

  final a = math.sin(deltaLat / 2) * math.sin(deltaLat / 2) +
      math.cos(lat1Rad) * math.cos(lat2Rad) *
      math.sin(deltaLng / 2) * math.sin(deltaLng / 2);
  final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));

  return earthRadius * c;
}

