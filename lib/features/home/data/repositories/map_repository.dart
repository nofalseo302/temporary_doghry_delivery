import 'dart:convert';
import 'dart:math' as math;
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import '../../../../core/config/google_maps_config.dart';

/// Repository responsible for handling map-related API calls
/// Handles Google Directions API integration
class MapRepository {
  // API key is now injected via GoogleMapsConfig (secure)
  String get _googleApiKey => GoogleMapsConfig.apiKey;
  
  final http.Client _httpClient;

  MapRepository({
    http.Client? httpClient,
  })  : _httpClient = httpClient ?? http.Client();

  /// Fetch route from Google Directions API
  /// Returns list of LatLng points representing the route
  Future<List<LatLng>> getRoute({
    required LatLng origin,
    required LatLng destination,
    String? travelMode = 'driving',
  }) async {
    try {

      final String url = _buildDirectionsUrl(
        origin: origin,
        destination: destination,
        travelMode: travelMode ?? 'driving',
      );

      final response = await _httpClient.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        if (data['status'] == 'OK' && data['routes'].isNotEmpty) {
          final route = data['routes'][0];
          final polylineString = route['overview_polyline']['points'] as String;
          
          // Decode polyline to list of coordinates
          final List<LatLng> routePoints = _decodePolyline(polylineString);
          
          return routePoints;
        } else {
          final status = data['status'];
          final errorMessage = data['error_message'] ?? 'Unknown error';
          throw Exception('Directions API error: $status - $errorMessage');
        }
      } else {
        throw Exception('HTTP ${response.statusCode}: ${response.reasonPhrase}');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Build Google Directions API URL
  String _buildDirectionsUrl({
    required LatLng origin,
    required LatLng destination,
    required String travelMode,
  }) {
    final originStr = '${origin.latitude},${origin.longitude}';
    final destinationStr = '${destination.latitude},${destination.longitude}';
    
    return 'https://maps.googleapis.com/maps/api/directions/json?'
        'origin=$originStr&'
        'destination=$destinationStr&'
        'mode=$travelMode&'
        'key=$_googleApiKey'; // Uses GoogleMapsConfig.apiKey (secure)
  }

  /// Decode Google polyline string to list of LatLng
  /// Implements Google's polyline encoding algorithm
  List<LatLng> _decodePolyline(String encoded) {
    List<LatLng> poly = [];
    int index = 0;
    int len = encoded.length;
    int lat = 0;
    int lng = 0;

    while (index < len) {
      int b;
      int shift = 0;
      int result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlat = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lat += dlat;

      shift = 0;
      result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlng = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lng += dlng;

      double latitude = lat / 1E5;
      double longitude = lng / 1E5;
      poly.add(LatLng(latitude, longitude));
    }

    return poly;
  }

  /// Calculate if delivery is off-route
  /// Returns true if delivery is more than [thresholdMeters] away from route
  bool isOffRoute({
    required LatLng currentLocation,
    required List<LatLng> routePoints,
    double thresholdMeters = 50.0,
  }) {
    if (routePoints.isEmpty) return false;

    // Find the closest point on route
    double minDistance = double.infinity;
    
    for (final point in routePoints) {
      final distance = _calculateDistance(currentLocation, point);
      if (distance < minDistance) {
        minDistance = distance;
      }
    }

    // If minimum distance is greater than threshold, delivery is off-route
    return minDistance > thresholdMeters;
  }

  /// Calculate distance between two points (Haversine formula)
  /// Returns distance in meters
  double _calculateDistance(LatLng point1, LatLng point2) {
    const double earthRadius = 6371000; // meters
    
    final double lat1Rad = _degreesToRadians(point1.latitude);
    final double lat2Rad = _degreesToRadians(point2.latitude);
    final double deltaLat = _degreesToRadians(point2.latitude - point1.latitude);
    final double deltaLng = _degreesToRadians(point2.longitude - point1.longitude);

    final double a = 
        math.sin(deltaLat / 2) * math.sin(deltaLat / 2) +
        math.cos(lat1Rad) * math.cos(lat2Rad) *
        math.sin(deltaLng / 2) * math.sin(deltaLng / 2);
    
    final double c = 2 * math.asin(math.sqrt(a));
    
    return earthRadius * c;
  }

  double _degreesToRadians(double degrees) {
    return degrees * (math.pi / 180.0);
  }

  /// Clean up resources
  void dispose() {
    _httpClient.close();
  }
}

