import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'dart:io' show Platform;

class LocationResult {
  LocationResult({required this.position, this.accuracy, this.heading, this.message, this.code});
  final LatLng position;
  final double? accuracy;
  final double? heading;
  final String? message;
  final String? code;
}

class DriverLocationService {
  static const LatLng _menouf = LatLng(30.4651, 30.9316);

  Future<LocationResult> getCurrentOrFallback() async {
    // 1) Services
    final hasService = await Geolocator.isLocationServiceEnabled();
    if (!hasService) {
      return LocationResult(position: _menouf, code: 'GPS_OFF');
    }
    // 2) Permission
    var perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
      if (perm == LocationPermission.denied) {
        return LocationResult(position: _menouf, code: 'PERM_DENIED');
      }
    }
    if (perm == LocationPermission.deniedForever) {
      return LocationResult(position: _menouf, code: 'PERM_DENIED_FOREVER');
    }
    // 3) iOS precise (optional)
    if (Platform.isIOS) {
      try {
        final status = await Geolocator.getLocationAccuracy();
        if (status == LocationAccuracyStatus.reduced) {
          await Geolocator.requestTemporaryFullAccuracy(purposeKey: 'Navigation');
        }
      } catch (_) {}
    }
    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.best),
        timeLimit: const Duration(seconds: 8),
      );
      return LocationResult(
        position: LatLng(pos.latitude, pos.longitude),
        accuracy: pos.accuracy,
        heading: pos.heading == 0 ? null : pos.heading,
      );
    } catch (_) {
      final last = await Geolocator.getLastKnownPosition();
      if (last != null) {
        return LocationResult(position: LatLng(last.latitude, last.longitude), accuracy: last.accuracy, heading: last.heading == 0 ? null : last.heading, message: 'Using last known location', code: 'FALLBACK_LAST');
      }
      return LocationResult(position: _menouf, message: 'Using default location', code: 'FALLBACK');
    }
  }

  Future<LatLng?> getLastKnownLatLng() async {
    try {
      final last = await Geolocator.getLastKnownPosition();
      if (last == null) return null;
      return LatLng(last.latitude, last.longitude);
    } catch (_) {
      return null;
    }
  }
}


