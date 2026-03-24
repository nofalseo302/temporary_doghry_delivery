import 'dart:math' as math;
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../helpers/debugging_helper.dart';

/// Route splitting result
class RouteSplitResult {
  final List<LatLng> drivenPath;
  final List<LatLng> remainingPath;
  final int furthestPointIndex; // Index of furthest point reached (never goes backward)

  const RouteSplitResult({
    required this.drivenPath,
    required this.remainingPath,
    required this.furthestPointIndex,
  });
}

/// Service for managing navigation routes and polyline splitting
/// Fixes: Backtracking bug, large threshold, inefficient polyline rebuilding
class NavigationRouteService {
  /// Split route into driven and remaining portions based on current location
  /// 
  /// FIX: Tracks "furthest point reached" instead of "closest point" to prevent backtracking
  /// 
  /// Algorithm:
  /// 1. Find the closest point on the route to current location
  /// 2. Compare with furthest point reached so far (tracked externally)
  /// 3. Only advance if new closest point is ahead of furthest point
  /// 4. Split route at furthest point (not closest)
  static RouteSplitResult splitRoute({
    required List<LatLng> fullRoute,
    required LatLng currentLocation,
    required int previousFurthestIndex, // Track furthest point externally
    double thresholdMeters = 20.0, // Reduced from 50m for urban navigation
  }) {
    if (fullRoute.isEmpty) {
      return const RouteSplitResult(
        drivenPath: [],
        remainingPath: [],
        furthestPointIndex: 0,
      );
    }

    // Find the closest point on the route
    int closestIndex = 0;
    double minDistance = double.infinity;

    for (int i = 0; i < fullRoute.length; i++) {
      final distance = _calculateDistance(currentLocation, fullRoute[i]);
      if (distance < minDistance) {
        minDistance = distance;
        closestIndex = i;
      }
    }

    // If we're too far from the route, return original route as remaining
    if (minDistance > thresholdMeters) {
      DebugHelper.logWarning(
        'Driver is ${minDistance.toStringAsFixed(1)}m away from route (threshold: ${thresholdMeters}m)',
      );
      // Don't change furthest point if we're off route
      return RouteSplitResult(
        drivenPath: fullRoute.sublist(0, math.max(0, previousFurthestIndex + 1)),
        remainingPath: fullRoute.sublist(math.max(0, previousFurthestIndex)),
        furthestPointIndex: previousFurthestIndex,
      );
    }

    // FIX: Only advance furthest point if closest point is ahead of it
    // This prevents backtracking - delivery can never "un-drive" a segment
    int newFurthestIndex = previousFurthestIndex;
    if (closestIndex > previousFurthestIndex) {
      newFurthestIndex = closestIndex;
    } else if (closestIndex == previousFurthestIndex) {
      // Same point - check if we're actually past it
      // (delivery might be slightly ahead but closest point hasn't advanced yet)
      if (newFurthestIndex < fullRoute.length - 1) {
        final distanceToNext = _calculateDistance(
          currentLocation,
          fullRoute[newFurthestIndex + 1],
        );
        final distanceToCurrent = _calculateDistance(
          currentLocation,
          fullRoute[newFurthestIndex],
        );
        // If we're closer to next point, advance
        if (distanceToNext < distanceToCurrent) {
          newFurthestIndex++;
        }
      }
    }
    // If closestIndex < previousFurthestIndex: delivery backtracked, don't advance

    // Split route at furthest point (everything up to and including = driven)
    final drivenPath = fullRoute.sublist(0, newFurthestIndex + 1);
    final remainingPath = fullRoute.sublist(newFurthestIndex);

    return RouteSplitResult(
      drivenPath: drivenPath,
      remainingPath: remainingPath,
      furthestPointIndex: newFurthestIndex,
    );
  }

  /// Trim passed points from route (optimization for long routes)
  /// Removes points that are far behind the delivery to reduce polyline size
  static List<LatLng> trimPassedPoints({
    required List<LatLng> fullRoute,
    required int furthestPointIndex,
    int keepPointsBehind = 5, // Keep last N points before furthest for smooth rendering
  }) {
    if (fullRoute.isEmpty) return [];
    
    // Keep some points before furthest point for smooth polyline rendering
    final trimStartIndex = math.max(0, furthestPointIndex - keepPointsBehind);
    
    return fullRoute.sublist(trimStartIndex);
  }

  /// Calculate distance between two LatLng points using Haversine formula
  /// Returns distance in meters
  static double _calculateDistance(LatLng point1, LatLng point2) {
    const double earthRadius = 6371000; // Earth radius in meters

    final lat1Rad = point1.latitude * (math.pi / 180);
    final lat2Rad = point2.latitude * (math.pi / 180);
    final deltaLatRad = (point2.latitude - point1.latitude) * (math.pi / 180);
    final deltaLngRad = (point2.longitude - point1.longitude) * (math.pi / 180);

    final a = math.sin(deltaLatRad / 2) * math.sin(deltaLatRad / 2) +
        math.cos(lat1Rad) *
            math.cos(lat2Rad) *
            math.sin(deltaLngRad / 2) *
            math.sin(deltaLngRad / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));

    return earthRadius * c;
  }

  /// Calculate total distance of a route
  /// Returns distance in meters
  static double calculateRouteDistance(List<LatLng> routePoints) {
    if (routePoints.length < 2) return 0.0;

    double totalDistance = 0.0;
    for (int i = 0; i < routePoints.length - 1; i++) {
      totalDistance += _calculateDistance(routePoints[i], routePoints[i + 1]);
    }
    return totalDistance;
  }

  /// Calculate bearing between two points
  /// Returns bearing in degrees (0-360), where 0 is North
  static double calculateBearing(LatLng from, LatLng to) {
    final lat1Rad = from.latitude * (math.pi / 180);
    final lat2Rad = to.latitude * (math.pi / 180);
    final deltaLngRad = (to.longitude - from.longitude) * (math.pi / 180);

    final y = math.sin(deltaLngRad) * math.cos(lat2Rad);
    final x = math.cos(lat1Rad) * math.sin(lat2Rad) -
        math.sin(lat1Rad) * math.cos(lat2Rad) * math.cos(deltaLngRad);

    final bearingRad = math.atan2(y, x);
    final bearingDeg = bearingRad * (180 / math.pi);

    // Normalize to 0-360
    return (bearingDeg + 360) % 360;
  }

  /// Calculate distance along route from start to a specific point index
  /// Useful for progress tracking
  static double calculateDistanceToPoint(
    List<LatLng> routePoints,
    int pointIndex,
  ) {
    if (pointIndex < 0 || pointIndex >= routePoints.length) return 0.0;
    if (pointIndex == 0) return 0.0;

    return calculateRouteDistance(routePoints.sublist(0, pointIndex + 1));
  }
}
