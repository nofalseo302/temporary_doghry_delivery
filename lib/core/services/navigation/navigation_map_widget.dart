import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:delivery/core/services/navigation/navigation_manager.dart';
import 'package:delivery/core/services/navigation/background_location_manager.dart';
import 'package:delivery/core/services/navigation/enhanced_camera_controller.dart';

/// ============================================================================
/// NAVIGATION MAP WIDGET - EXAMPLE IMPLEMENTATION
/// ============================================================================
/// Complete example showing how to integrate the navigation system with
/// a Google Maps widget in a Flutter application.
///
/// FEATURES DEMONSTRATED:
/// - Initializing navigation manager
/// - Starting/stopping navigation
/// - Handling user gestures (pan/zoom)
/// - Displaying route polylines
/// - Showing navigation progress
/// - Recenter button
/// - Camera mode switching
///
/// USAGE:
/// ```dart
/// Navigator.push(
///   context,
///   MaterialPageRoute(
///     builder: (_) => NavigationMapWidget(
///       routePoints: routeFromAPI,
///       destination: destinationLatLng,
///     ),
///   ),
/// );
/// ```
/// ============================================================================

class NavigationMapWidget extends StatefulWidget {
  /// Route points from directions API
  final List<LatLng> routePoints;

  /// Destination location
  final LatLng destination;

  /// Initial camera position (defaults to first route point)
  final LatLng? initialPosition;

  const NavigationMapWidget({
    super.key,
    required this.routePoints,
    required this.destination,
    this.initialPosition,
  });

  @override
  State<NavigationMapWidget> createState() => _NavigationMapWidgetState();
}

class _NavigationMapWidgetState extends State<NavigationMapWidget>
    with WidgetsBindingObserver {
  // Navigation manager instance
  late final NavigationManager _navigationManager;

  // State
  bool _isInitialized = false;
  bool _isNavigating = false;
  bool _showRecenterButton = false;
  double _drivenDistance = 0;
  double _remainingDistance = 0;
  String? _errorMessage;

  // Listener removers
  Function()? _eventListenerRemover;
  Function()? _progressListenerRemover;

  @override
  void initState() {
    super.initState();

    // Register lifecycle observer for foreground/background handling
    WidgetsBinding.instance.addObserver(this);

    // Initialize navigation
    _initializeNavigation();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _eventListenerRemover?.call();
    _progressListenerRemover?.call();
    _navigationManager.dispose();
    super.dispose();
  }

  /// Handle app lifecycle changes (foreground/background)
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    switch (state) {
      case AppLifecycleState.paused:
        // App going to background
        // Location tracking continues via BackgroundLocationManager
        debugPrint('App backgrounded - location tracking continues');
        break;

      case AppLifecycleState.resumed:
        // App coming to foreground
        debugPrint('App resumed - recentering camera');
        if (_isNavigating) {
          _navigationManager.recenterCamera();
        }
        break;

      case AppLifecycleState.detached:
        // App being terminated
        _navigationManager.stopNavigation();
        break;

      default:
        break;
    }
  }

  /// Initialize the navigation manager
  Future<void> _initializeNavigation() async {
    _navigationManager = NavigationManager();

    // Initialize with navigation-optimized config
    final success = await _navigationManager.initialize(
      locationConfig: LocationTrackingConfig.navigation,
    );

    if (!success) {
      setState(() {
        _errorMessage = 'Failed to initialize navigation';
      });
      return;
    }

    // Add event listener
    _eventListenerRemover = _navigationManager.addEventListener(_onNavigationEvent);

    // Add progress listener
    _progressListenerRemover = _navigationManager.addProgressListener(
      (driven, remaining) {
        setState(() {
          _drivenDistance = driven;
          _remainingDistance = remaining;
        });
      },
    );

    setState(() {
      _isInitialized = true;
    });
  }

  /// Handle navigation events
  void _onNavigationEvent(NavigationEvent event) {
    switch (event.type) {
      case NavigationEventType.started:
        setState(() => _isNavigating = true);
        break;

      case NavigationEventType.stopped:
        setState(() => _isNavigating = false);
        break;

      case NavigationEventType.arrived:
        _showArrivalDialog();
        break;

      case NavigationEventType.offRoute:
        _showOffRouteSnackbar(event.data as double);
        break;

      case NavigationEventType.error:
        setState(() => _errorMessage = event.data?.toString());
        break;

      default:
        break;
    }
  }

  /// Called when GoogleMap is created
  void _onMapCreated(GoogleMapController controller) {
    // Attach map to navigation manager
    _navigationManager.attachMap(controller);

    // Start navigation if route is available
    if (widget.routePoints.isNotEmpty) {
      _startNavigation();
    }
  }

  /// Start navigation
  Future<void> _startNavigation() async {
    final success = await _navigationManager.startNavigation(
      routePoints: widget.routePoints,
      destination: widget.destination,
    );

    if (!success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to start navigation')),
      );
    }
  }

  /// Stop navigation
  Future<void> _stopNavigation() async {
    await _navigationManager.stopNavigation();
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  /// Show arrival dialog
  void _showArrivalDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('You have arrived!'),
        content: Text(
          'Total distance: ${(_drivenDistance / 1000).toStringAsFixed(2)} km',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(); // Close dialog
              Navigator.of(context).pop(); // Go back
            },
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  /// Show off-route snackbar
  void _showOffRouteSnackbar(double distance) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('You are ${distance.toStringAsFixed(0)}m off route'),
        action: SnackBarAction(
          label: 'Reroute',
          onPressed: () {
            // Trigger rerouting logic here
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_errorMessage != null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text(_errorMessage!),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Go Back'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      body: Stack(
        children: [
          // Google Map
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: widget.initialPosition ?? widget.routePoints.first,
              zoom: 15,
            ),
            onMapCreated: _onMapCreated,

            // IMPORTANT: Pass polylines from navigation manager
            polylines: _navigationManager.polylines,

            // IMPORTANT: Pass markers from navigation manager
            markers: _navigationManager.markers,

            // IMPORTANT: Handle user gestures for auto-recenter
            onCameraMoveStarted: () {
              _navigationManager.onUserGesture();
              setState(() => _showRecenterButton = true);
            },
            onCameraIdle: () {
              _navigationManager.onCameraIdle();
            },

            // Map settings for navigation
            myLocationEnabled: true,
            myLocationButtonEnabled: false, // We use custom recenter button
            zoomControlsEnabled: false,
            compassEnabled: true,
            mapToolbarEnabled: false,
            buildingsEnabled: true,
            trafficEnabled: true,
          ),

          // Top info panel
          Positioned(
            top: MediaQuery.of(context).padding.top + 16,
            left: 16,
            right: 16,
            child: _buildInfoPanel(),
          ),

          // Recenter button (shows when user pans away)
          if (_showRecenterButton && _isNavigating)
            Positioned(
              right: 16,
              bottom: 200,
              child: FloatingActionButton(
                mini: true,
                onPressed: () async {
                  await _navigationManager.recenterCamera();
                  setState(() => _showRecenterButton = false);
                },
                child: const Icon(Icons.my_location),
              ),
            ),

          // Bottom panel with controls
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _buildBottomPanel(),
          ),
        ],
      ),
    );
  }

  /// Build top info panel
  Widget _buildInfoPanel() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const Icon(Icons.navigation, color: Colors.blue),
              const SizedBox(width: 8),
              Text(
                _isNavigating ? 'Navigating...' : 'Ready',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildDistanceChip(
                'Driven',
                _formatDistance(_drivenDistance),
                Colors.grey,
              ),
              _buildDistanceChip(
                'Remaining',
                _formatDistance(_remainingDistance),
                Colors.blue,
              ),
            ],
          ),
          if (_isNavigating) ...[
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: _navigationManager.progressPercentage / 100,
              backgroundColor: Colors.grey[200],
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.blue),
            ),
          ],
        ],
      ),
    );
  }

  /// Build distance chip
  Widget _buildDistanceChip(String label, String distance, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
        Text(
          distance,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  /// Build bottom control panel
  Widget _buildBottomPanel() {
    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        MediaQuery.of(context).padding.bottom + 16,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Camera mode toggle
          IconButton(
            icon: const Icon(Icons.layers),
            onPressed: _toggleCameraMode,
            tooltip: 'Toggle view',
          ),

          // Overview button
          IconButton(
            icon: const Icon(Icons.zoom_out_map),
            onPressed: _navigationManager.showRouteOverview,
            tooltip: 'Show full route',
          ),

          const Spacer(),

          // Stop navigation button
          ElevatedButton.icon(
            onPressed: _stopNavigation,
            icon: const Icon(Icons.stop),
            label: const Text('End Navigation'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Toggle camera mode
  void _toggleCameraMode() {
    final currentMode = _navigationManager.cameraController.mode;
    final nextMode = switch (currentMode) {
      CameraMode.navigation => CameraMode.follow,
      CameraMode.follow => CameraMode.overview,
      CameraMode.overview => CameraMode.navigation,
      CameraMode.free => CameraMode.navigation,
    };

    _navigationManager.cameraController.setMode(nextMode);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Camera mode: ${nextMode.name}'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  /// Format distance for display
  String _formatDistance(double meters) {
    if (meters < 1000) {
      return '${meters.toStringAsFixed(0)} m';
    }
    return '${(meters / 1000).toStringAsFixed(1)} km';
  }
}
