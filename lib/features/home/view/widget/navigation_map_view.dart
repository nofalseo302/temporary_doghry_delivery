import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../cubit/map_cubit.dart';
import '../../cubit/map_state.dart';
import '../../logic/cubit/navigation_cubit.dart';
import '../../logic/cubit/navigation_state.dart';
import 'package:delivery/core/utils/app_colors.dart';
import 'package:delivery/core/services/navigation_camera_controller.dart';
import 'package:delivery/core/helpers/debugging_helper.dart';

/// Enhanced map view with full navigation support and lifecycle handling
/// Fixes: Lifecycle recovery, hot reload safety, rebuild safety
class NavigationMapView extends StatefulWidget {
  const NavigationMapView({
    super.key,
    this.onMapReady,
  });

  final VoidCallback? onMapReady;

  @override
  State<NavigationMapView> createState() => _NavigationMapViewState();
}

class _NavigationMapViewState extends State<NavigationMapView>
    with WidgetsBindingObserver {
  GoogleMapController? _mapController;
  bool _hasAnimatedToInitialLocation = false;
  final NavigationCameraController _cameraController =
      NavigationCameraController();
  bool _showRecenterButton = false;

  // ─── FIX: Track if camera move is programmatic (not user gesture) ────────
  bool _isProgrammaticCameraMove = false;

  // Camera constants
  static const double _idleModeZoom = 15.0;
  static const double _idleModeTilt = 0.0;

  @override
  void initState() {
    super.initState();
    // Add lifecycle observer for background/foreground handling
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    // Remove lifecycle observer
    WidgetsBinding.instance.removeObserver(this);
    _cameraController.dispose();
    _mapController?.dispose();
    super.dispose();
  }

  /// Handle app lifecycle changes (background/foreground)
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    switch (state) {
      case AppLifecycleState.resumed:
        // App returned from background - recover navigation state
        _handleAppResumed();
        break;
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
        // App went to background - navigation will resume when app returns
        break;
    }
  }

  /// Handle app resume - recover navigation state and camera
  void _handleAppResumed() {
    if (!mounted) return;

    final navCubit = context.read<NavigationCubit>();
    final navState = navCubit.state;

    // If navigation was active, restore camera state
    if (navState.isActive &&
        navState.currentLocation != null &&
        _mapController != null) {
      // Re-set map controller in camera controller (may have been lost)
      _cameraController.setMapController(_mapController);

      // Restore camera to current location
      _cameraController.recenter(
        currentLocation: navState.currentLocation!,
        bearing: navState.bearing ?? 0.0,
      );

      DebugHelper.logInfo(
          'NavigationMapView: Recovered navigation state after app resume');
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        // Listen to MapCubit for basic map updates
        BlocListener<MapCubit, MapState>(
          listener: (context, mapState) {
            // Show error messages
            if (mapState.errorMessage != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(mapState.errorMessage!),
                  backgroundColor: Colors.red,
                  duration: const Duration(seconds: 3),
                ),
              );
            }

            // Initial camera animation (only once)
            if (!_hasAnimatedToInitialLocation &&
                mapState.driverLocation != null &&
                _mapController != null) {
              _hasAnimatedToInitialLocation = true;
              WidgetsBinding.instance.addPostFrameCallback((_) async {
                if (_mapController != null && mounted) {
                  await _mapController!.animateCamera(
                    CameraUpdate.newCameraPosition(
                      CameraPosition(
                        target: mapState.driverLocation!,
                        zoom: _idleModeZoom,
                        tilt: _idleModeTilt,
                      ),
                    ),
                  );
                }
              });
            }
          },
        ),
        // Listen to NavigationCubit for navigation-specific updates
        BlocListener<NavigationCubit, NavigationState>(
          listenWhen: (previous, current) {
            // Only listen when navigation state actually changes
            if (current.isActive) {
              return previous.currentLocation != current.currentLocation ||
                  previous.bearing != current.bearing ||
                  previous.status != current.status;
            }
            return previous.status != current.status;
          },
          listener: (context, navState) {
            // Update camera controller when navigation state changes
            if (navState.isActive && navState.currentLocation != null) {
              // Ensure auto-follow is enabled FIRST before updating location
              if (!_cameraController.isFollowing) {
                _cameraController.enableFollowing();
                setState(() {
                  _showRecenterButton = false;
                });
              }

              // ─── FIX: Mark camera move as programmatic ────────────────
              _isProgrammaticCameraMove = true;

              // Update camera with location and bearing
              // Camera controller handles throttling and smoothing
              _cameraController.onLocationUpdate(
                currentLocation: navState.currentLocation!,
                bearing: navState.bearing,
                forceUpdate: false,
              );
            } else if (navState.isPaused) {
              // Navigation paused - disable auto-follow
              _cameraController.disableFollowing();
              setState(() {
                _showRecenterButton = true;
              });
            } else if (navState.isIdle) {
              // Navigation stopped - reset camera controller
              _cameraController.disableFollowing();
            }
          },
        ),
        // Listen to MapCubit for driver location updates
        BlocListener<MapCubit, MapState>(
          listenWhen: (previous, current) =>
              previous.driverLocation != current.driverLocation &&
              current.driverLocation != null,
          listener: (context, mapState) {
            final navCubit = context.read<NavigationCubit>();
            final navState = navCubit.state;

            // Update navigation cubit with location if navigation is active or paused
            // NavigationCubit will handle whether to emit state or not
            if (!navState.isIdle && mapState.driverLocation != null) {
              // LocationService already handles this, but we can pass it through
              // The actual location updates come from LocationService listener in NavigationCubit
            }
          },
        ),
      ],
      child: BlocBuilder<MapCubit, MapState>(
        builder: (context, mapState) {
          return BlocBuilder<NavigationCubit, NavigationState>(
            builder: (context, navState) {
              // Determine which polylines to show
              final navigationCubit = context.read<NavigationCubit>();
              final polylines = navState.isActive
                  ? navigationCubit.getNavigationPolylines()
                  : mapState.polylines;

              return Stack(
                children: [
                  // Google Map
                  GoogleMap(
                    onMapCreated: _onMapCreated,
                    initialCameraPosition: CameraPosition(
                      target: mapState.driverLocation ??
                          const LatLng(30.4697, 30.9390),
                      zoom: _idleModeZoom,
                    ),
                    mapType: MapType.normal,
                    myLocationEnabled: false,
                    myLocationButtonEnabled: false,
                    markers: mapState.markers,
                    polylines: polylines,
                    zoomControlsEnabled: false,
                    mapToolbarEnabled: false,
                    compassEnabled: false,
                    rotateGesturesEnabled: true,
                    scrollGesturesEnabled: true,
                    tiltGesturesEnabled: true,
                    zoomGesturesEnabled: true,
                    trafficEnabled: true,
                    buildingsEnabled: false,
                    // Detect user interaction to disable auto-follow
                    onCameraMoveStarted: () {
                      // ─── FIX: Ignore programmatic camera moves ────────────
                      if (_isProgrammaticCameraMove) {
                        // This is a programmatic move (from our code), not user gesture
                        // Don't disable following
                        return;
                      }

                      // User started interacting with map (drag, zoom, rotate)
                      if (_cameraController.isFollowing) {
                        _cameraController.disableFollowing();
                        if (navState.isActive) {
                          context.read<NavigationCubit>().pauseNavigation();
                        }
                        setState(() {
                          _showRecenterButton = true;
                        });
                      }
                    },

                    onCameraIdle: () {
                      // ─── FIX: Reset programmatic flag when camera stops ───
                      _isProgrammaticCameraMove = false;
                    },
                  ),

                  // Loading indicator
                  if (mapState.isLoading)
                    const Center(
                      child: CircularProgressIndicator(),
                    ),

                  // Re-routing indicator
                  if (navState.isRerouting)
                    Positioned(
                      top: 16,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.orange.withOpacity(0.9),
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.2),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                'Re-routing...',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                  // Recenter button (shown when auto-follow disabled or navigation paused)
                  if (_showRecenterButton ||
                      (navState.isPaused) ||
                      (!navState.isActive && mapState.hasTripActive))
                    Positioned(
                      bottom: 100,
                      right: 16,
                      child: _RecenterButton(
                        onPressed: () =>
                            _recenterCamera(context, navState, mapState),
                      ),
                    ),

                  // Error message display (non-blocking)
                  if (navState.errorMessage != null)
                    Positioned(
                      top: 80,
                      left: 16,
                      right: 16,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.orange.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.warning_amber_rounded,
                                color: Colors.white, size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                navState.errorMessage!,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  // Debug overlay (optional - shows bearing, speed, distance)
                  // TODO: Make conditional (debug mode only) before production
                  if (navState.isActive && navState.currentLocation != null)
                    Positioned(
                      top: 16,
                      left: 16,
                      child: _NavigationDebugOverlay(
                        bearing: navState.bearing,
                        speed: navState.speed,
                        distanceRemaining: navState.distanceRemaining,
                        drivenDistance: navState.drivenDistance,
                        isOffRoute: navState.isOffRoute,
                      ),
                    ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  /// Called when map is created
  /// FIX: Rebuild-safe - always sets controller even if widget rebuilds
  void _onMapCreated(GoogleMapController controller) async {
    _mapController = controller;
    context.read<MapCubit>().setMapReady();

    // Set controller in navigation camera controller
    // FIX: Always set, even if widget rebuilt
    _cameraController.setMapController(controller);

    widget.onMapReady?.call();
  }

  /// Recenter camera and resume navigation
  /// Instantly restores navigation camera: zoom=18, tilt=60, bearing=current
  Future<void> _recenterCamera(
    BuildContext context,
    NavigationState navState,
    MapState mapState,
  ) async {
    final currentLocation = navState.currentLocation ?? mapState.driverLocation;
    if (currentLocation == null) return;

    // Get current bearing from navigation state
    final bearing = navState.bearing;

    // Recenter camera controller (instantly restores zoom=18, tilt=60, bearing=current)
    await _cameraController.recenter(
      currentLocation: currentLocation,
      bearing: bearing,
    );

    // Update UI state - hide recenter button
    setState(() {
      _showRecenterButton = false;
    });

    // Resume navigation if it was paused
    if (navState.isPaused) {
      await context.read<NavigationCubit>().resumeNavigation();
    }
  }
}

/// Recenter button widget
class _RecenterButton extends StatelessWidget {
  const _RecenterButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.small(
      onPressed: onPressed,
      backgroundColor: AppColors.whiteColor,
      child: Icon(
        Icons.my_location,
        color: AppColors.primaryColor,
      ),
    );
  }
}

/// Debug overlay showing navigation info (optional)
class _NavigationDebugOverlay extends StatelessWidget {
  const _NavigationDebugOverlay({
    this.bearing,
    this.speed,
    this.distanceRemaining,
    this.drivenDistance,
    this.isOffRoute,
  });

  final double? bearing;
  final double? speed;
  final double? distanceRemaining;
  final double? drivenDistance;
  final bool? isOffRoute;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.7),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isOffRoute == true)
            Text(
              '⚠️ Off Route',
              style: TextStyle(
                color: Colors.orange,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          if (bearing != null)
            Text(
              'Bearing: ${bearing!.toStringAsFixed(1)}°',
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
          if (speed != null)
            Text(
              'Speed: ${(speed! * 3.6).toStringAsFixed(1)} km/h',
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
          if (distanceRemaining != null)
            Text(
              'Remaining: ${(distanceRemaining! / 1000).toStringAsFixed(2)} km',
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
          if (drivenDistance != null && drivenDistance! > 0)
            Text(
              'Driven: ${(drivenDistance! / 1000).toStringAsFixed(2)} km',
              style: const TextStyle(color: Colors.green, fontSize: 12),
            ),
        ],
      ),
    );
  }
}
