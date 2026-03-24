import 'package:delivery/core/MainWidgets/Button/app_button.dart';
import 'package:delivery/core/MainWidgets/DropDown/custom_drop_down.dart';
import 'package:delivery/core/utils/app_styles.dart';
import 'package:delivery/features/home/logic/cubit/driver_progress_cubit.dart';
import 'package:delivery/features/home/logic/cubit/driver_progress_state.dart';
import 'package:delivery/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:delivery/core/utils/app_colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CancelOrderReasonBottomSheet extends StatefulWidget {
  final String? cancelText;
  final Function(String reasonId) onConfirmCancel; // Changed to accept reasonId

  const CancelOrderReasonBottomSheet({
    super.key,
    this.cancelText,
    required this.onConfirmCancel,
  });

  @override
  State<CancelOrderReasonBottomSheet> createState() =>
      _CancelOrderReasonBottomSheetState();
}


class _CancelOrderReasonBottomSheetState
    extends State<CancelOrderReasonBottomSheet> {
  String? _selectedReasonId; // Store selected reason ID locally
  bool _hasRequestedReasons = false; // Track if we've requested reasons

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context);
    
    return BlocListener<DriverProgressCubit, DriverProgressState>(
      listener: (context, state) {
        // Request reasons once when cubit is available
        if (!_hasRequestedReasons) {
          _hasRequestedReasons = true;
          context.read<DriverProgressCubit>().getCancelReasons();
        }
      },
      child: Container(
        height: 280.h,
        width: 1.sw,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20.r),
            topRight: Radius.circular(20.r),
          ),
          color: AppColors.whiteColor,
        ),
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  locale.doYouWannaCancelTheJourney,
                  style: AppStyles.font16w600,
                ),
                Container(
                  decoration: const BoxDecoration(
                    color: AppColors.lightGray,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    icon: const Icon(Icons.close),
                  ),
                ),
              ],
            ),
            BlocBuilder<DriverProgressCubit, DriverProgressState>(
              builder: (context, state) {
                // Request reasons on first build if not already requested
                if (!_hasRequestedReasons) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted && !_hasRequestedReasons) {
                      _hasRequestedReasons = true;
                      context.read<DriverProgressCubit>().getCancelReasons();
                    }
                  });
                }
                
                if (state is CancellationReasonsLoading) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20.0),
                    child: CircularProgressIndicator(),
                  ),
                );
              } else if (state is CancellationReasonsLoaded) {
                if (state.reasons.isEmpty) {
                  return Center(
                    child: Text(
                      'No cancellation reasons available',
                      style: AppStyles.font14w500,
                    ),
                  );
                }
                return CustomDropDownFormField(
                  items: state.reasons.map((reason) => DropdownMenuItem(
                    value: reason.id,
                    child: Text(reason.reason),
                  )).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedReasonId = value;
                    });
                  },
                );
              } else if (state is CancellationReasonsFailure) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(
                      state.message,
                      style: AppStyles.font14w500.copyWith(
                        color: AppColors.backgroundRed,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              }
              // Initial state - show loading
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(20.0),
                  child: CircularProgressIndicator(),
                ),
              );
            },
          ),
          10.verticalSpace,
          Opacity(
            opacity: _selectedReasonId != null ? 1.0 : 0.5,
            child: AppButton.build(
              type: AppButtonType.filled,
              textColor: AppColors.white700,
              backgroundColor: AppColors.primaryColor,
              text: locale.send,
              onPressed: _selectedReasonId != null
                  ? () {
                      // Pass the selected reason ID to the callback
                      widget.onConfirmCancel(_selectedReasonId!);
                    }
                  : () {}, // Disable button if no reason selected (empty callback)
            ),
          ),
        ],
      ),
      ),
    );
  }
}
