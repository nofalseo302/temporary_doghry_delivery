import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../../core/services/navigation_camera_controller.dart';
import '../../cubit/map_cubit.dart';
import '../../cubit/map_state.dart';

/// Map view widget with professional navigation camera integration
///
/// IMPORTANT: Camera updates are handled OUTSIDE of build() to prevent jitter.
/// The NavigationCameraController manages all camera movements.
class MapView extends StatefulWidget {
  const MapView({
    super.key,
    this.onMapReady,
    this.showRecenterButton = true,
  });

  final VoidCallback? onMapReady;
  final bool showRecenterButton;

  @override
  State<MapView> createState() => _MapViewState();
}

class _MapViewState extends State<MapView> with WidgetsBindingObserver {
  // Single instance - NEVER recreated
  GoogleMapController? _mapController;

  // Camera controller reference from MapCubit
  NavigationCameraController? _cameraController;

  // Track if we've done initial camera positioning
  bool _hasAnimatedToInitialLocation = false;

  // Camera settings for idle mode
  static const double _idleModeZoom = 15.0;
  static const double _idleModeTilt = 0.0;

  @override
  void initState() {
    super.initState();
    // Register for app lifecycle events (background/foreground)
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    // Invalidate controller before disposal to prevent orphaned references
    _cameraController?.invalidateMapController();
    _mapController?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    // Handle app resume from background
    if (state == AppLifecycleState.resumed) {
      _cameraController?.onAppResumed();
    }
  }

  @override
  Widget build(BuildContext context) {
    // NOTE: No camera updates inside build() - this prevents jitter

    return BlocConsumer<MapCubit, MapState>(
      // Only listen for error messages - NOT for camera updates
      listenWhen: (previous, current) =>
          previous.errorMessage != current.errorMessage,
      listener: (context, state) {
        // Show error messages only
        if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 3),
            ),
          );
        }
      },
      // Only rebuild for marker/polyline changes - NOT for location updates
      buildWhen: (previous, current) =>
          previous.markers != current.markers ||
          previous.polylines != current.polylines ||
          previous.isLoading != current.isLoading ||
          previous.isMapReady != current.isMapReady,
      builder: (context, state) {
        return Stack(
          children: [
            // Google Map - with gesture detection for navigation mode
            GoogleMap(
              onMapCreated: _onMapCreated,
              initialCameraPosition: CameraPosition(
                target: state.driverLocation ?? const LatLng(30.4697, 30.9390),
                zoom: _idleModeZoom,
              ),
              mapType: MapType.normal,
              myLocationEnabled: false,
              // Using custom driver marker
              myLocationButtonEnabled: false,
              markers: state.markers,
              polylines: state.polylines,
              zoomControlsEnabled: false,
              mapToolbarEnabled: false,
              compassEnabled: true,
              rotateGesturesEnabled: true,
              scrollGesturesEnabled: true,
              tiltGesturesEnabled: true,
              zoomGesturesEnabled: true,
              trafficEnabled: true,
              buildingsEnabled: false,

              // ─── Gesture Detection ────────────────────────────────────
              // These callbacks detect user interaction to pause auto-follow

              onCameraMoveStarted: () {
                // User started interacting with map - notify camera controller
                _cameraController?.onUserInteraction();
              },

              onCameraMove: (CameraPosition position) {
                // Camera is moving - could be user or animation
                // We already detected start, no action needed here
              },

              onCameraIdle: () {
                // Camera stopped moving - no action needed
              },
            ),

            // Loading indicator
            if (state.isLoading) const Center(child: SizedBox.shrink()),
          ],
        );
      },
    );
  }

  /// Called when GoogleMap is created - ONLY ONCE
  void _onMapCreated(GoogleMapController controller) {
    // Store controller reference - never recreate
    _mapController = controller;

    // Notify MapCubit that map is ready
    context.read<MapCubit>().setMapReady();

    // Set controller in NavigationCameraController
    _setupCameraController(controller);

    // Animate to initial location ONCE
    _animateToInitialLocation();

    // Notify parent
    widget.onMapReady?.call();
  }

  /// Setup camera controller with the GoogleMapController
  void _setupCameraController(GoogleMapController controller) {
    // Get camera controller from MapCubit
    final mapCubit = context.read<MapCubit>();
    _cameraController = mapCubit.cameraController;
    _cameraController?.setMapController(controller);
  }

  /// Animate to initial delivery location - called ONCE after map creation
  void _animateToInitialLocation() {
    if (_hasAnimatedToInitialLocation) return;

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || _mapController == null) return;

      final state = context.read<MapCubit>().state;
      if (state.driverLocation != null) {
        _hasAnimatedToInitialLocation = true;

        await _mapController?.animateCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(
              target: state.driverLocation!,
              zoom: _idleModeZoom,
              tilt: _idleModeTilt,
            ),
          ),
        );
      }
    });
  }
}
