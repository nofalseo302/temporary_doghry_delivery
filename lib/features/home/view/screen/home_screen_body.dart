part of 'home_screen.dart';

class _HomeScaffoldBody extends StatelessWidget {
  const _HomeScaffoldBody();

  @override
  Widget build(BuildContext context) {
    final controller =
        (context.findAncestorStateOfType<_HomeScreenState>()!).controller;
    return Scaffold(
      drawer: const ProfileScreen(),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      backgroundColor: AppColors.whiteColor,
      body: Column(children: [
        Expanded(child: _MapStack(controller: controller)),
        _BottomArea(controller: controller)
      ]),
    );
  }
}

class _MapStack extends StatefulWidget {
  const _MapStack({required this.controller});

  final HomeController controller;

  @override
  State<_MapStack> createState() => _MapStackState();
}

class _MapStackState extends State<_MapStack> {
  @override
  void initState() {
    super.initState();
    // Register this widget to listen to availability changes
    widget.controller.addAvailabilityListener(_onAvailabilityChanged);
  }

  void _onAvailabilityChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    widget.controller.removeAvailabilityListener(_onAvailabilityChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context);

    return BlocListener<MapCubit, MapState>(
      bloc: widget.controller.mapCubit,
      listenWhen: (previous, current) {
        // Listen when delivery location becomes available
        return previous.driverLocation == null &&
            current.driverLocation != null &&
            widget.controller.tripStateCubit.state.hasActiveTrip &&
            !widget.controller.mapCubit.state.hasTripActive;
      },
      listener: (context, mapState) async {
        final tripState = widget.controller.tripStateCubit.state;
        if (tripState.currentTrip != null && mapState.driverLocation != null) {
          final pickup = LatLng(
            tripState.currentTrip!.pickupLocation.lat,
            tripState.currentTrip!.pickupLocation.lng,
          );
          final destination = LatLng(
            tripState.currentTrip!.destination.lat,
            tripState.currentTrip!.destination.lng,
          );

          await widget.controller.mapCubit.restoreTripRoute(
            pickup: pickup,
            destination: destination,
            hasArrivedAtPickup: tripState.hasArrivedAtPickup,
          );
        }
      },
      child: BlocBuilder<TripStateCubit, CurrentTripState>(
        bloc: widget.controller.tripStateCubit,
        builder: (context, tripState) {
          final hasActiveTrip = tripState.hasActiveTrip;
          final hasPendingRequest = tripState.hasPendingRequest;

          return Stack(
            clipBehavior: Clip.none,
            children: [
              // Navigation Map View with professional camera system
              Positioned.fill(
                child: NavigationMapView(
                  onMapReady: () {
                    // Map is ready for navigation
                  },
                ),
              ),

              // Offline Overlay - Allow touches to pass through when transparent
              IgnorePointer(
                ignoring: widget.controller.isDriverAvailable,
                child: _OfflineOverlay(controller: widget.controller),
              ),

              // Floating Customer Info Card (shown during all active trip states)
              if (tripState.hasActiveTrip && tripState.currentTrip != null)
                Positioned(
                  top: 100.h,
                  left: 0,
                  right: 0,
                  child: TripCustomerInfoCard(
                    trip: tripState.currentTrip!,
                  ),
                ),

              // Header
              Positioned(
                top: 40.h,
                left: 20.w,
                right: 20.w,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Builder(
                          builder: (ctx) => _buildCircleButton(
                            icon: Assets.drawer,
                            onTap: () {
                              Scaffold.of(ctx).openDrawer();
                            },
                          ),
                        ),
                        _buildCircleButton(
                          icon: Assets.notification,
                          onTap: () {
                            context.push(Routes.notification);
                          },
                        ),
                      ],
                    ),
                    SizedBox(height: 20.h),
                    // Show status card only when no active trip AND no pending request
                    // When there's a pending request, show customer info from the request
                    if (!hasActiveTrip && !hasPendingRequest)
                      _buildStatusCard(context, locale),

                    // Show pending request customer info card
                    if (hasPendingRequest && tripState.pendingTripRequest != null)
                      _buildPendingRequestCustomerCard(context, tripState.pendingTripRequest!),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCircleButton({
    required VoidCallback onTap,
    required String icon,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: AppColors.backgroundColor,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.25),
              blurRadius: 10,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: SvgPicture.asset(
          icon,
          height: 20.h,
          width: 20.w,
          colorFilter: ColorFilter.mode(
            AppColors.black.withOpacity(.7),
            BlendMode.srcIn,
          ),
        ),
      ),
    );
  }

  Widget _buildStatusCard(BuildContext context, AppLocalizations locale) {
    final isOnline = widget.controller.isDriverAvailable;
    final driverName = HiveHelper.getFullNameSync() ?? locale.johnyTheo;
    final driverAvatar = HiveHelper.getImageSync();

    return Container(
      padding: EdgeInsets.all(15.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 25.r,
            backgroundImage: driverAvatar != null && driverAvatar.isNotEmpty
                ? NetworkImage(driverAvatar)
                : null,
            child: driverAvatar == null || driverAvatar.isEmpty
                ? Icon(Icons.person, size: 25.r)
                : null,
          ),
          SizedBox(width: 15.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  driverName,
                  style: AppStyles.font16w600,
                ),
                Text(
                  isOnline ? locale.online : locale.offline,
                  style: AppStyles.font14w400.copyWith(
                    color: isOnline ? Colors.green : Colors.grey,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 10.w),
          ConnectivitySwitch(
            onTap: widget.controller.toggleDriverAvailability,
            init: isOnline,
          ),
        ],
      ),
    );
  }

  Widget _buildPendingRequestCustomerCard(BuildContext context, TripRequest tripRequest) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.15),
            blurRadius: 15,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          // Customer Avatar
          CircleAvatar(
            radius: 28.r,
            backgroundImage: tripRequest.avatar.isNotEmpty
                ? NetworkImage(tripRequest.avatar)
                : null,
            child: tripRequest.avatar.isEmpty
                ? Icon(Icons.person, size: 28.r, color: AppColors.grey)
                : null,
          ),
          SizedBox(width: 12.w),
          // Customer Name and Rating
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  tripRequest.name,
                  style: AppStyles.font16w600.copyWith(
                    color: AppColors.blackColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 4.h),
                Row(
                  children: [
                    Icon(
                      Icons.star,
                      size: 16.w,
                      color: Colors.amber,
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      tripRequest.averageRating.toStringAsFixed(1),
                      style: AppStyles.font14w400.copyWith(
                        color: AppColors.darkGray,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


class _OfflineOverlay extends StatelessWidget {
  const _OfflineOverlay({required this.controller});

  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context);
    return AnimatedOpacity(
      opacity: controller.isDriverAvailable ? 0.0 : 1.0,
      duration: const Duration(milliseconds: 300),
      child: Container(
        color: Colors.white.withOpacity(0.7),
        child: Center(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 40.w),
            child: Text(
              locale.youAreOffline,
              textAlign: TextAlign.center,
              style: AppStyles.font16w600.copyWith(
                color: AppColors.redColor,
                height: 1.5,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TopLeftSwitch extends StatefulWidget {
  const _TopLeftSwitch({required this.controller});

  final HomeController controller;

  @override
  State<_TopLeftSwitch> createState() => _TopLeftSwitchState();
}

class _TopLeftSwitchState extends State<_TopLeftSwitch> {
  @override
  void initState() {
    super.initState();
    // Register this widget to listen to availability changes
    widget.controller.addAvailabilityListener(_onAvailabilityChanged);
  }

  void _onAvailabilityChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    widget.controller.removeAvailabilityListener(_onAvailabilityChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 40.h,
      left: 16.w,
      child: ConnectivitySwitch(
        onTap: widget.controller.toggleDriverAvailability,
        init: widget.controller.isDriverAvailable,
      ),
    );
  }
}

class _BottomArea extends StatelessWidget {
  const _BottomArea({required this.controller});

  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TripStateCubit, CurrentTripState>(
      bloc: controller.tripStateCubit,
      builder: (context, tripState) {
        return AnimatedSize(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          child: Container(
            decoration: const BoxDecoration(
                color: AppColors.whiteColor,
                borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20))),
            child: _buildBottomContent(context, tripState),
          ),
        );
      },
    );
  }

  Widget _buildBottomContent(BuildContext context, CurrentTripState tripState) {
    // Show TripRequestBottomSheet when there's a pending request
    if (tripState.hasPendingRequest && tripState.pendingTripRequest != null) {
      return DestinationBottomSheet(
        tripRequest: tripState.pendingTripRequest!,
        onAccept: () => controller.handleAcceptTripRequest(),
        onReject: () => controller.handleRejectTripRequest(),
      );
    }

    // Show trip-related bottom sheets when there's an active trip
    if (tripState.hasActiveTrip && tripState.currentTrip != null) {
      return _buildTripBottomContent(
        context: context,
        tripState: tripState,
        controller: controller,
      );
    }

    // Default: show delivery status sheet
    return const DriverStatusSheet();
  }

  Widget _buildTripBottomContent({
    required BuildContext context,
    required CurrentTripState tripState,
    required HomeController controller,
  }) {
    final mode = controller.getTripSheetMode();

    // Show StartTripBottomSheet when ready to start
    if (mode == TripSheetMode.readyToStart) {
      return StartTripBottomSheet(
        tripAssigned: tripState.currentTrip!,
        onStart: () => controller.handleStartTrip(context),
        onCancel: () => controller.handleCancelTrip(context),
        onChatOpened: () => controller.handleOpenChat(context),
        onCallPressed: () {
          // TODO: Implement phone call functionality
        },
        showChatBadge: !controller.isChatOpen && controller.hasNewChat,
      );
    }

    // Show WaitingBottomSheet when waiting at a stop
    if (tripState.isWaitingAtStop &&
        tripState.tripSheetState == TripSheetState.tripInProgress) {
      return WaitingBottomSheet(
        trip: tripState.currentTrip!,
        stopReachedData: tripState.stopReachedData,
        onContinue: () => controller.handleContinueTrip(context),
        onCancel: () => controller.handleCancelTrip(context),
      );
    }

    // Show NextStopBottomSheet when trip is in progress (going to stop or destination)
    if (tripState.tripSheetState == TripSheetState.tripInProgress &&
        !tripState.isWaitingAtStop) {
      final currentDestination = tripState.currentDestination;
      final hasMoreStops = tripState.isGoingToStop;

      return NextStopBottomSheet(
        trip: tripState.currentTrip!,
        currentDestination: currentDestination,
        hasStop: hasMoreStops,
        onStopLocation: () => controller.handleStopLocationReached(context),
        onEndTrip: () => controller.handleEndTrip(context),
      );
    }

    // Show DriverArriveBottomSheet for other states
    return DriverArriveBottomSheet(
      tripAssigned: tripState.currentTrip!,
      mode: mode,
      onArrived: () => controller.handleDriverArrived(context),
      onEndTrip: () => controller.handleEndTrip(context),
      onCancelTrip: () => controller.handleCancelTrip(context),
    );
  }
}
