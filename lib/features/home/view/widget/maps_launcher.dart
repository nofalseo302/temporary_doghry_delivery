import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:delivery/core/MainWidgets/dialogs/toast_dialogs.dart';
import 'package:delivery/features/home/data/models/trip_assigned_model.dart';
import 'package:delivery/features/home/logic/cubit/trip_state_cubit.dart';
import 'package:delivery/l10n/app_localizations.dart';

/// Helper class for opening Google Maps with navigation
class MapsLauncher {
  /// Opens Google Maps with directions to a specific location
  ///
  /// [context] - BuildContext for showing error messages
  /// [lat] - Target latitude
  /// [lng] - Target longitude
  static Future<void> openGoogleMaps({
    required BuildContext context,
    required double lat,
    required double lng,
  }) async {
    final Uri googleUrl = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng&travelmode=driving',
    );

    try {
      if (await canLaunchUrl(googleUrl)) {
        await launchUrl(
          googleUrl,
          mode: LaunchMode.externalApplication,
        );
      } else {
        final locale = AppLocalizations.of(context);
        _showError(context, locale.failedToOpenGoogleMaps);
      }
    } catch (e) {
      final locale = AppLocalizations.of(context);
      _showError(context, locale.errorOpeningMap);
    }
  }

  /// Opens Google Maps based on current trip state
  /// Navigates to pickup location if delivery hasn't started trip yet
  /// Navigates to destination if trip is in progress
  ///
  /// [context] - BuildContext for showing messages
  /// [currentTrip] - Current active trip data
  /// [tripSheetState] - Current state of the trip
  static Future<void> openGoogleMapsForCurrentTrip({
    required BuildContext context,
    required TripAssignedModel? currentTrip,
    required TripSheetState tripSheetState,
  }) async {
    final locale = AppLocalizations.of(context);
    if (currentTrip == null) {
      _showError(context, locale.noActiveTrip);
      return;
    }

    double targetLat;
    double targetLng;
    String locationName;

    // Determine target location based on trip state
    if (tripSheetState == TripSheetState.arrivedAtPickup ||
        tripSheetState == TripSheetState.readyToStart) {
      targetLat = currentTrip.pickupLocation.lat;
      targetLng = currentTrip.pickupLocation.lng;
      locationName = locale.customerPickupLocation;
    } else if (tripSheetState == TripSheetState.tripInProgress ||
        tripSheetState == TripSheetState.atDestination) {
      targetLat = currentTrip.destination.lat;
      targetLng = currentTrip.destination.lng;
      locationName = locale.finalDestination;
    } else {
      _showError(context, locale.invalidTripState);
      return;
    }

    _showSuccess(context, locale.openingGoogleMapsToLocation(locationName));
    await openGoogleMaps(
      context: context,
      lat: targetLat,
      lng: targetLng,
    );
  }

  /// Opens Google Maps to pickup location
  static Future<void> openPickupLocation({
    required BuildContext context,
    required TripAssignedModel currentTrip,
  }) async {
    final locale = AppLocalizations.of(context);
    _showSuccess(context, locale.openingGoogleMapsToCustomerLocation);
    await openGoogleMaps(
      context: context,
      lat: currentTrip.pickupLocation.lat,
      lng: currentTrip.pickupLocation.lng,
    );
  }

  /// Opens Google Maps to destination location
  static Future<void> openDestinationLocation({
    required BuildContext context,
    required TripAssignedModel currentTrip,
  }) async {
    final locale = AppLocalizations.of(context);
    _showSuccess(context, locale.openingGoogleMapsToDestination);
    await openGoogleMaps(
      context: context,
      lat: currentTrip.destination.lat,
      lng: currentTrip.destination.lng,
    );
  }

  static void _showError(BuildContext context, String message) {
    if (!Navigator.of(context).mounted) return;
    Dialogs.showFailedToast(message: message);
  }

  static void _showSuccess(BuildContext context, String message) {
    if (!Navigator.of(context).mounted) return;
    Dialogs.showSuccessToast(message: message);
  }
}
