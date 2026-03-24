import 'package:delivery/core/MainWidgets/AppBar/custom_app_bar.dart';
import 'package:delivery/features/drawer/my_trip/logic/models/trips_model.dart';
import 'package:flutter/material.dart';
import 'package:delivery/core/utils/app_colors.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/MainWidgets/Button/app_button.dart';
import '../../../../../core/helpers/hive_helper.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../rate_and_complaint_feature/screens/complaint_sheet_widget.dart';
import '../widget/trip_details_screen.dart';

class MyTripDetailsScreen extends StatelessWidget {
  final TripsModel trip;

  const MyTripDetailsScreen({
    super.key,
    required this.trip,
  });

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColors.lightWhiteColor,
      appBar: PreferredSize(
          preferredSize: Size.fromHeight(60.h),
          child: CustomAppBar(
            title: locale.orderDetails,
          )),
      bottomNavigationBar: trip.canRate
          ? Padding(
              padding: const EdgeInsets.all(20.0),
              child: AppButton.build(
                  type: AppButtonType.filled,
                  backgroundColor: AppColors.redColor,
                  textColor: AppColors.white700,
                  text: locale.applyComplaint,
                  onPressed: () {
                    showModalBottomSheet(
                      context: context,
                      builder: (_) => Padding(
                        padding:  EdgeInsets.only(
                            bottom: MediaQuery.of(context).viewInsets.bottom),
                        child: ComplaintBottomSheet(tripId: trip.id),
                      ),
                      isScrollControlled: true,
                    );
                  }),
            )
          : null,
      body: Column(
        children: [
          Container(
            height: 8.h,
            color: AppColors.lightGray,
          ),
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: TripDetailsItemWidget(trip: trip),
          ),
        ],
      ),
    );
  }
}
