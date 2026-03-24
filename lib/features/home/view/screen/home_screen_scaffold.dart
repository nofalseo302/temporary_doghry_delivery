part of 'home_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class HomeScaffold extends StatelessWidget {
  const HomeScaffold({required this.controller, super.key});
  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    return const _HomeScaffoldBody();
  }
}

class _HomeScreenState extends State<HomeScreen> {
  late final HomeController controller;
  
  // Store listener removal functions for proper cleanup
  Function()? _mapLocationListenerRemover;

  @override
  void initState() {
    super.initState();
    
    // ========================================
    // Create V2 LocationService (CONSOLIDATED - single GPS stream)
    // ========================================
    final locationService = LocationService(
      config: LocationConfig.production,
    );
    
    // ========================================
    // Create V2 NavigationCameraController
    // ========================================
    final cameraController = NavigationCameraController();
    
    // ========================================
    // Create DirectionsRepository first (needed for NavigationCubit)
    // ========================================
    final directionsRepo = DirectionsRepository(
      apiKey: GoogleMapsConfig.apiKey,
    );
    
    // ========================================
    // Create V2 NavigationCubit
    // ========================================

    final navigationCubit = NavigationCubit(
      locationService: locationService,
      cameraController: cameraController,
      directionsRepository: directionsRepo,
    );
    
    // ========================================
    // Create other dependencies
    // ========================================

    final socketManager = SocketManager();

    // ========================================
    // Create HomeController with V2 services
    // ========================================

    controller = HomeController(
      context: context,
      socketManager: socketManager,
      audioHelper: AudioHelper(),
      vibrationHelper: VibrationHelper(),
      mapCubit: MapCubit(
        locationService: locationService,
        directionsRepo: directionsRepo,
      ),
      tripStateCubit: TripStateCubit(),
      driverProgressCubit: DriverProgressCubit(socketManager),
      navigationCubit: navigationCubit,
      locationService: locationService,
      directionsRepository: directionsRepo,
    );
    
    // ========================================
    // Setup location listeners BEFORE initialization
    // ========================================

    _mapLocationListenerRemover = locationService.addListener((location) {
      // Update MapCubit with location
      controller.mapCubit.handleLocationUpdate(location);
      // Emit to socket (if needed)
      controller.emitLocationToSocket(location.position);
    });
    
    // NavigationCubit already sets up its own listener in constructor
    
    // ========================================
    // Setup availability callback
    // ========================================

    controller.addAvailabilityListener(() {
      if (mounted) setState(() {});
    });
    
    // ========================================
    // Initialize controller (sets up TripLocationTrackingService)
    // ========================================
    controller.initialize();
  }

  @override
  void dispose() {
    // Cleanup location listeners
    _mapLocationListenerRemover?.call();
    _mapLocationListenerRemover = null;
    
    // Dispose controller (handles other cleanup)
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: controller.tripStateCubit),
        BlocProvider.value(value: controller.driverProgressCubit),
        BlocProvider.value(value: controller.mapCubit),
        BlocProvider.value(value: controller.navigationCubit),
      ],
      child: HomeScaffold(controller: controller),
    );
  }
}

