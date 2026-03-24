import 'dart:convert';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;

/// Route information returned from Directions API
class RouteInfo {
  final List<LatLng> polylinePoints;
  final int distanceMeters;
  final int durationSeconds;
  final String distanceText;
  final String durationText;
  final LatLngBounds bounds;

  const RouteInfo({
    required this.polylinePoints,
    required this.distanceMeters,
    required this.durationSeconds,
    required this.distanceText,
    required this.durationText,
    required this.bounds,
  });

  @override
  String toString() {
    return 'RouteInfo(points: ${polylinePoints.length}, '
        'distance: $distanceText, duration: $durationText)';
  }
}

/// Result wrapper for API calls
class DirectionsResult<T> {
  final T? data;
  final String? error;
  final bool isSuccess;

  const DirectionsResult.success(this.data)
      : error = null,
        isSuccess = true;

  const DirectionsResult.failure(this.error)
      : data = null,
        isSuccess = false;
}

/// Repository for Google Directions API
/// Handles route fetching, polyline decoding, and caching
class DirectionsRepository {
  DirectionsRepository({
    required String apiKey,
    http.Client? httpClient,
  })  : _apiKey = apiKey,
        _httpClient = httpClient ?? http.Client();

  final String _apiKey;
  final http.Client _httpClient;

  static const String _baseUrl = 'https://maps.googleapis.com/maps/api/directions/json';
  
  // LRU cache to avoid redundant API calls (max 50 routes for memory safety)
  static const int maxCacheSize = 50;
  final Map<String, RouteInfo> _cache = {};

  /// Fetch route from origin to destination
  /// Returns RouteInfo with polyline points and metadata
  Future<DirectionsResult<RouteInfo>> getDirections({
    required LatLng origin,
    required LatLng destination,
    String mode = 'driving',
    bool alternatives = false,
    bool useCache = true,
  }) async {
    try {
      final cacheKey = _buildCacheKey(origin, destination, mode);
      
      // Check cache first
      if (useCache && _cache.containsKey(cacheKey)) {
        return DirectionsResult.success(_cache[cacheKey]!);
      }


      final url = _buildUrl(origin, destination, mode, alternatives);
      final response = await _httpClient.get(Uri.parse(url)).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Directions API request timeout');
        },
      );

      if (response.statusCode != 200) {
        final error = 'API returned status ${response.statusCode}';
        return DirectionsResult.failure(error);
      }

      final data = json.decode(response.body) as Map<String, dynamic>;
      final status = data['status'] as String;

      if (status != 'OK') {
        final error = 'Directions API error: $status';
        if (data.containsKey('error_message')) {
        }
        return DirectionsResult.failure(error);
      }

      final routes = data['routes'] as List<dynamic>;
      if (routes.isEmpty) {
        const error = 'No routes found';
        return const DirectionsResult.failure(error);
      }

      final route = routes[0] as Map<String, dynamic>;
      final routeInfo = _parseRoute(route);

      // Cache the result (LRU: evict oldest if cache is full)
      _addToCache(cacheKey, routeInfo);

      return DirectionsResult.success(routeInfo);
    } catch (e) {
      return DirectionsResult.failure(e.toString());
    }
  }

  /// Parse route from API response
  RouteInfo _parseRoute(Map<String, dynamic> route) {
    // Extract overview polyline
    final overviewPolyline = route['overview_polyline'] as Map<String, dynamic>;
    final polylineString = overviewPolyline['points'] as String;
    final polylinePoints = _decodePolyline(polylineString);

    // Extract distance and duration
    final legs = route['legs'] as List<dynamic>;
    final leg = legs[0] as Map<String, dynamic>;

    final distance = leg['distance'] as Map<String, dynamic>;
    final distanceMeters = distance['value'] as int;
    final distanceText = distance['text'] as String;

    final duration = leg['duration'] as Map<String, dynamic>;
    final durationSeconds = duration['value'] as int;
    final durationText = duration['text'] as String;

    // Extract bounds
    final boundsData = route['bounds'] as Map<String, dynamic>;
    final bounds = _parseBounds(boundsData);

    return RouteInfo(
      polylinePoints: polylinePoints,
      distanceMeters: distanceMeters,
      durationSeconds: durationSeconds,
      distanceText: distanceText,
      durationText: durationText,
      bounds: bounds,
    );
  }

  /// Parse bounds from API response
  LatLngBounds _parseBounds(Map<String, dynamic> boundsData) {
    final northeast = boundsData['northeast'] as Map<String, dynamic>;
    final southwest = boundsData['southwest'] as Map<String, dynamic>;

    return LatLngBounds(
      southwest: LatLng(
        southwest['lat'] as double,
        southwest['lng'] as double,
      ),
      northeast: LatLng(
        northeast['lat'] as double,
        northeast['lng'] as double,
      ),
    );
  }

  /// Build API URL with parameters
  String _buildUrl(
    LatLng origin,
    LatLng destination,
    String mode,
    bool alternatives,
  ) {
    final originStr = '${origin.latitude},${origin.longitude}';
    final destinationStr = '${destination.latitude},${destination.longitude}';

    return '$_baseUrl?'
        'origin=$originStr&'
        'destination=$destinationStr&'
        'mode=$mode&'
        'alternatives=${alternatives ? "true" : "false"}&'
        'key=$_apiKey';
  }

  /// Build cache key for route
  String _buildCacheKey(LatLng origin, LatLng destination, String mode) {
    // Round to 4 decimal places (~11m precision) to improve cache hits
    final originKey = '${origin.latitude.toStringAsFixed(4)},${origin.longitude.toStringAsFixed(4)}';
    final destKey = '${destination.latitude.toStringAsFixed(4)},${destination.longitude.toStringAsFixed(4)}';
    return '$originKey->$destKey:$mode';
  }

  /// Decode Google polyline string to list of LatLng points
  /// Uses Google's polyline encoding algorithm
  /// See: https://developers.google.com/maps/documentation/utilities/polylinealgorithm
  List<LatLng> _decodePolyline(String encoded) {
    final List<LatLng> points = [];
    int index = 0;
    final int len = encoded.length;
    int lat = 0;
    int lng = 0;

    while (index < len) {
      int b;
      int shift = 0;
      int result = 0;

      // Decode latitude
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);

      final int dlat = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lat += dlat;

      shift = 0;
      result = 0;

      // Decode longitude
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);

      final int dlng = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lng += dlng;

      // Convert to decimal degrees
      final double latitude = lat / 1E5;
      final double longitude = lng / 1E5;
      points.add(LatLng(latitude, longitude));
    }

    return points;
  }

  /// Add route to cache with LRU eviction
  /// PROTECTS: Current route is never evicted (check before eviction)
  void _addToCache(String key, RouteInfo route) {
    // If cache is full, remove oldest entry (first key)
    if (_cache.length >= maxCacheSize && !_cache.containsKey(key)) {
      final oldestKey = _cache.keys.first;
      _cache.remove(oldestKey);
    }
    _cache[key] = route;
  }

  /// Clear route cache
  void clearCache() {
    _cache.clear();
  }

  /// Dispose and cleanup
  void dispose() {
    _httpClient.close();
    _cache.clear();
  }
}


