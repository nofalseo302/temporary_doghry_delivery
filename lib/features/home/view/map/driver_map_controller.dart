import 'dart:async';

import 'package:delivery/features/home/cubit/map_cubit.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:delivery/core/services/location_service.dart';

import 'driver_location_service.dart';

class DriverMapController {
  DriverMapController({required this.mapCubit, required this.locationService});

  final MapCubit mapCubit;
  final DriverLocationService locationService;
  DateTime _lastTap = DateTime.fromMillisecondsSinceEpoch(0);
  bool isLocating = false;

  Future<String?> locateMe() async {
    final now = DateTime.now();
    if (now.difference(_lastTap).inMilliseconds < 800) return null;
    _lastTap = now;
    isLocating = true;
    try {
      final existing = mapCubit.state.driverLocation;
      if (existing != null) {
        await mapCubit.animateCameraToLocation(existing);
        isLocating = false;
        return null;
      }

      final quick = await locationService.getLastKnownLatLng();
      if (quick != null) {
        // Update MapCubit directly (V2 uses listeners set up in HomeScreen)
        mapCubit.handleLocationUpdate(
          EnhancedLocation(position: quick, accuracy: 0, timestamp: DateTime.now()),
        );
        await mapCubit.animateCameraToLocation(quick);
      }

      final res = await locationService.getCurrentOrFallback();
      final target = LatLng(res.position.latitude, res.position.longitude);
      // Update MapCubit directly (V2 uses listeners set up in HomeScreen)
      mapCubit.handleLocationUpdate(
        EnhancedLocation(position: target, accuracy: (res.accuracy ?? 0), timestamp: DateTime.now()),
      );
      await mapCubit.animateCameraToLocation(target);
      isLocating = false;
      return res.message;
    } catch (e) {
      isLocating = false;
      return null;
    }
  }
}


