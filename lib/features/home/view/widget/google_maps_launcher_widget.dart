// import 'package:flutter/material.dart';
// import 'package:url_launcher/url_launcher.dart';
// import 'package:delivery/core/MainWidgets/dialogs/toast_dialogs.dart';
// import 'package:delivery/l10n/app_localizations.dart';
//
// class GoogleMapsLauncher {
//   static Future<void> openGoogleMaps({
//     required BuildContext context,
//     required double latitude,
//     required double longitude,
//     String? locationName,
//   }) async {
//     final Uri googleUrl = Uri.parse(
//       'https://www.google.com/maps/dir/?api=1&destination=$latitude,$longitude&travelmode=driving',
//     );
//
//     if (await canLaunchUrl(googleUrl)) {
//       await launchUrl(
//         googleUrl,
//         mode: LaunchMode.externalApplication,
//       );
//     } else {
//       final locale = AppLocalizations.of(context);
//       Dialogs.showSuccessToast(message: locale.failedToOpenGoogleMaps);
//     }
//   }
//
//   static Future<void> openForTrip({
//     required double pickupLat,
//     required double pickupLng,
//     required double destinationLat,
//     required double destinationLng,
//     required bool isGoingToPickup,
//     required BuildContext context,
//   }) async {
//     double targetLat;
//     double targetLng;
//     String locationName;
//
//     final locale = AppLocalizations.of(context);
//     if (isGoingToPickup) {
//       targetLat = pickupLat;
//       targetLng = pickupLng;
//       locationName = locale.customerPickupLocation;
//     } else {
//       targetLat = destinationLat;
//       targetLng = destinationLng;
//       locationName = locale.finalDestination;
//     }
//
//     Dialogs.showSuccessToast(message: locale.openingGoogleMapsToLocation(locationName));
//
//     await openGoogleMaps(
//       context: context,
//       latitude: targetLat,
//       longitude: targetLng,
//       locationName: locationName,
//     );
//   }
// }
//
