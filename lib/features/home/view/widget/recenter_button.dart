import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/utils/app_colors.dart';
import '../../cubit/map_cubit.dart';
import '../../logic/cubit/navigation_cubit.dart';
import '../../logic/cubit/navigation_state.dart';

/// Recenter button that appears when user pans away from delivery location
///
/// Features:
/// - Automatically shows/hides based on camera following state
/// - Animates in/out smoothly
/// - Works with both MapCubit (idle mode) and NavigationCubit (navigation mode)
class RecenterButton extends StatelessWidget {
  const RecenterButton({
    super.key,
    this.bottom = 120.0,
    this.right = 16.0,
  });

  final double bottom;
  final double right;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NavigationCubit, NavigationState>(
      buildWhen: (previous, current) =>
          previous.isFollowingCamera != current.isFollowingCamera ||
          previous.status != current.status,
      builder: (context, navState) {
        // Show button when:
        // 1. Navigation is active and NOT following camera
        // 2. Or in idle mode and camera is not centered (handled separately)
        final showButton = navState.isActive && !navState.isFollowingCamera;

        return AnimatedPositioned(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          bottom: bottom.h,
          right: showButton ? right.w : -80.w,
          // Slide off-screen when hidden
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 200),
            opacity: showButton ? 1.0 : 0.0,
            child: _RecenterButtonContent(
              onPressed: () => _handleRecenter(context),
            ),
          ),
        );
      },
    );
  }

  void _handleRecenter(BuildContext context) {
    final navigationCubit = context.read<NavigationCubit>();
    final mapCubit = context.read<MapCubit>();

    if (navigationCubit.state.isActive) {
      // Navigation mode - resume navigation (which recenters camera)
      navigationCubit.resumeNavigation();
    } else {
      // Idle mode - just recenter on delivery location
      final driverLocation = mapCubit.state.driverLocation;
      if (driverLocation != null) {
        mapCubit.cameraController.recenter(
          currentLocation: driverLocation,
          bearing: mapCubit.state.driverBearing,
        );
      }
    }
  }
}

/// The actual button content
class _RecenterButtonContent extends StatelessWidget {
  const _RecenterButtonContent({
    required this.onPressed,
  });

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 4,
      borderRadius: BorderRadius.circular(28.r),
      color: Colors.white,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(28.r),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28.r),
            border: Border.all(
              color: AppColors.primaryColor.withValues(alpha: 0.2),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.navigation_rounded,
                color: AppColors.primaryColor,
                size: 24.sp,
              ),
              SizedBox(width: 8.w),
              Text(
                'Recenter',
                style: TextStyle(
                  color: AppColors.primaryColor,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Standalone recenter FAB for use outside of navigation mode
class RecenterFAB extends StatelessWidget {
  const RecenterFAB({
    super.key,
    required this.onPressed,
    this.isVisible = true,
  });

  final VoidCallback onPressed;
  final bool isVisible;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      duration: const Duration(milliseconds: 200),
      scale: isVisible ? 1.0 : 0.0,
      child: FloatingActionButton(
        heroTag: 'recenter_fab',
        mini: true,
        backgroundColor: Colors.white,
        elevation: 4,
        onPressed: onPressed,
        child: Icon(
          Icons.my_location_rounded,
          color: AppColors.primaryColor,
          size: 24.sp,
        ),
      ),
    );
  }
}
