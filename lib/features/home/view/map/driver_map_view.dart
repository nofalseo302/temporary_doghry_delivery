import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geolocator/geolocator.dart';

import 'package:delivery/features/home/cubit/map_cubit.dart';
import 'package:delivery/features/home/logic/cubit/trip_state_cubit.dart';
import 'package:delivery/features/home/view/widget/map_view.dart';
import 'package:delivery/l10n/app_localizations.dart';
import 'driver_map_controller.dart';
import 'driver_location_service.dart';
import 'widgets/locate_me_button.dart';

class DriverMapView extends StatefulWidget {
  const DriverMapView({super.key, required this.mapCubit});
  final MapCubit mapCubit;

  @override
  State<DriverMapView> createState() => _DriverMapViewState();
}

class _DriverMapViewState extends State<DriverMapView> {
  late final DriverMapController _ctl;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _ctl = DriverMapController(mapCubit: widget.mapCubit, locationService: DriverLocationService());
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context);
    
    // Update localized strings in MapCubit
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.mapCubit.updateLocalizedStrings((
        yourLocation: locale.yourLocation,
        youAreHere: locale.youAreHere,
        pickupLocation: locale.pickupLocation,
        pickupCustomer: locale.pickupCustomer,
        destinationLocation: locale.destinationLocation,
        tripDestination: locale.tripDestination,
        usingDefaultLocation: locale.usingDefaultLocation,
        failedToStartLocationTracking: locale.failedToStartLocationTracking,
        failedToFetchRoute: locale.failedToFetchRoute,
      ));
    });
    
    return Stack(children: [
      BlocBuilder<TripStateCubit, CurrentTripState>(builder: (context, tripState) {
        return MapView(onMapReady: () {}, showRecenterButton: tripState.hasActiveTrip);
      }),
      Positioned(
        bottom: 100.h,
        right: 16.w,
        child: LocateMeButton(
          loading: _loading,
          onPressed: () async {
            setState(() => _loading = true);
            final msg = await _ctl.locateMe();
            if (mounted) setState(() => _loading = false);
            if (msg == 'GPS_OFF') {
              // ignore: use_build_context_synchronously
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(locale.pleaseEnableGpsToDetermineLocation)),
              );
              return;
            }
            if (msg == 'PERM_DENIED_FOREVER') {
              // ignore: use_build_context_synchronously
              showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  title: Text(locale.locationPermissionDeniedPermanently),
                  content: Text(locale.openSettingsToEnableLocationAccess),
                  actions: [
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                        Geolocator.openAppSettings();
                      },
                      child: Text(locale.openSettings),
                    ),
                  ],
                ),
              );
              return;
            }
            if (msg != null && msg.isNotEmpty) {
              // ignore: use_build_context_synchronously
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
            }
          },
        ),
      ),
    ]);
  }
}


