// import 'dart:math';
// import 'package:google_maps_flutter/google_maps_flutter.dart';
//
// class TripDistanceCalculator {
//   final List<LatLng> _locationPoints = [];
//
//   bool _isTripActive = false;
//
//   double _totalDistance = 0.0;
//
//   DateTime? _startTime;
//
//   DateTime? _endTime;
//
//   void startTracking() {
//     _isTripActive = true;
//     _locationPoints.clear();
//     _totalDistance = 0.0;
//     _startTime = DateTime.now();
//     _endTime = null;
//   }
//
//   void addLocationPoint(LatLng location) {
//     if (!_isTripActive) return;
//
//     _locationPoints.add(location);
//
//     if (_locationPoints.length >= 2) {
//       final previousPoint = _locationPoints[_locationPoints.length - 2];
//       final currentPoint = _locationPoints[_locationPoints.length - 1];
//
//       final distance = _calculateDistanceBetweenPoints(
//         previousPoint.latitude,
//         previousPoint.longitude,
//         currentPoint.latitude,
//         currentPoint.longitude,
//       );
//
//       _totalDistance += distance;
//     }
//   }
//
//   double stopTrackingAndGetDistance() {
//     _isTripActive = false;
//     _endTime = DateTime.now();
//     return _totalDistance;
//   }
//
//   int getTripDurationInMinutes() {
//     if (_startTime == null) return 0;
//
//     final endTime = _endTime ?? DateTime.now();
//     final duration = endTime.difference(_startTime!);
//
//     return duration.inMinutes;
//   }
//
//   int getTripDurationInSeconds() {
//     if (_startTime == null) return 0;
//
//     final endTime = _endTime ?? DateTime.now();
//     final duration = endTime.difference(_startTime!);
//
//     return duration.inSeconds;
//   }
//
//   Duration getTripDuration() {
//     if (_startTime == null) return Duration.zero;
//
//     final endTime = _endTime ?? DateTime.now();
//     return endTime.difference(_startTime!);
//   }
//
//   String getTripDurationFormatted() {
//     final duration = getTripDuration();
//
//     if (duration.inHours > 0) {
//       final hours = duration.inHours;
//       final minutes = duration.inMinutes.remainder(60);
//       if (minutes > 0) {
//         return '$hours ساعة و $minutes دقيقة';
//       }
//       return '$hours ساعة';
//     } else if (duration.inMinutes > 0) {
//       return '${duration.inMinutes} دقيقة';
//     } else {
//       return '${duration.inSeconds} ثانية';
//     }
//   }
//
//   double getCurrentDistance() {
//     return _totalDistance;
//   }
//
//   int getPointsCount() {
//     return _locationPoints.length;
//   }
//
//   bool get isTracking => _isTripActive;
//
//   void reset() {
//     _locationPoints.clear();
//     _totalDistance = 0.0;
//     _isTripActive = false;
//     _startTime = null;
//     _endTime = null;
//   }
//
//   double _calculateDistanceBetweenPoints(
//     double lat1,
//     double lon1,
//     double lat2,
//     double lon2,
//   ) {
//     const double earthRadius = 6371.0;
//
//     final double dLat = _degreesToRadians(lat2 - lat1);
//     final double dLon = _degreesToRadians(lon2 - lon1);
//
//     final double lat1Rad = _degreesToRadians(lat1);
//     final double lat2Rad = _degreesToRadians(lat2);
//
//     // Haversine formula
//     final double a = sin(dLat / 2) * sin(dLat / 2) +
//         sin(dLon / 2) * sin(dLon / 2) * cos(lat1Rad) * cos(lat2Rad);
//
//     final double c = 2 * atan2(sqrt(a), sqrt(1 - a));
//
//     final double distance = earthRadius * c;
//
//     return distance;
//   }
//
//   double _degreesToRadians(double degrees) {
//     return degrees * pi / 180.0;
//   }
//
//   List<LatLng> getAllPoints() {
//     return List.unmodifiable(_locationPoints);
//   }
//
//   double recalculateTotalDistance() {
//     if (_locationPoints.length < 2) {
//       return 0.0;
//     }
//
//     double total = 0.0;
//     for (int i = 1; i < _locationPoints.length; i++) {
//       final prev = _locationPoints[i - 1];
//       final current = _locationPoints[i];
//
//       total += _calculateDistanceBetweenPoints(
//         prev.latitude,
//         prev.longitude,
//         current.latitude,
//         current.longitude,
//       );
//     }
//
//     return total;
//   }
//
//   Map<String, dynamic> getTripInfo() {
//     return {
//       'isTracking': _isTripActive,
//       'totalDistance': _totalDistance,
//       'totalDistanceInMeters': (_totalDistance * 1000).round(),
//       'pointsCount': _locationPoints.length,
//       'durationMinutes': getTripDurationInMinutes(),
//       'durationSeconds': getTripDurationInSeconds(),
//       'durationFormatted': getTripDurationFormatted(),
//       'startTime': _startTime?.toIso8601String(),
//       'endTime': _endTime?.toIso8601String(),
//       'startPoint': _locationPoints.isNotEmpty
//           ? {
//               'lat': _locationPoints.first.latitude,
//               'lng': _locationPoints.first.longitude,
//             }
//           : null,
//       'endPoint': _locationPoints.isNotEmpty
//           ? {
//               'lat': _locationPoints.last.latitude,
//               'lng': _locationPoints.last.longitude,
//             }
//           : null,
//     };
//   }
// }
//
