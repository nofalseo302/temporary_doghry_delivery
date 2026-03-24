import 'package:delivery/core/MainWidgets/dialogs/toast_dialogs.dart';
import 'package:delivery/core/MainWidgets/rating_stars.dart';
import 'package:delivery/features/drawer/my_trip/logic/models/trips_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import '../../../../../core/MainWidgets/Button/app_button.dart';
import '../../../../../core/helpers/hive_helper.dart';
import '../../../../../core/utils/app_colors.dart';
import '../../../../../core/utils/app_styles.dart';
import '../../../../../core/utils/assets.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../../routes/app_routes.dart';
import '../../../../rate_and_complaint_feature/screens/rate_bottom_sheet.dart';
import 'trip_details_screen.dart';
import 'package:cached_network_image_ce/cached_network_image.dart';

class MyTripItemWidget extends StatelessWidget {
  final TripsModel trip;

  const MyTripItemWidget({
    super.key,
    required this.trip,
  });

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context);

    final customerName =
        trip.passenger.name.isNotEmpty ? trip.passenger.name : '-';
    final customerImage = trip.passenger.avatar;
    final fromText = trip.pickupLocation.address.isNotEmpty
        ? trip.pickupLocation.address
        : '-';
    final toText =
        trip.destination.address.isNotEmpty ? trip.destination.address : '-';
    final price = trip.finalPrice;
    final paymentMethod =
        trip.paymentMethod.isNotEmpty ? trip.paymentMethod : '-';
    final tripId = trip.id;
    final canRate = trip.canRate;
    final counterId = trip.counterId.toString();
    final rate = trip.passenger.rating;
    final bool hasStops = trip.stops.isNotEmpty;
    final stopAt = hasStops && trip.stops[0].address.isNotEmpty 
        ? trip.stops[0].address 
        : '-';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: AppColors.backgroundColor,
          boxShadow: [
            BoxShadow(
              color: AppColors.blackColor.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "${locale.orderNumber}: #$counterId",
            style: AppStyles.font14w600.copyWith(color: AppColors.primaryColor),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              ClipOval(
                child: SizedBox(
                  width: 48,
                  height: 48,
                  child: CachedNetworkImage(
                    imageUrl: customerImage,
                    fit: BoxFit.cover,
                    errorWidget: (context, url, error) => SvgPicture.asset(
                      Assets.user,
                      fit: BoxFit.cover,
                    ),
                    placeholder: (context, url) => SvgPicture.asset(
                      Assets.user,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      customerName,
                      style: AppStyles.font18w600,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    //
                    StarRating(rating: rate),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TripRowTextWidget(title: locale.from, subTitle: fromText),
          const SizedBox(height: 12),
          TripRowTextWidget(title: locale.to, subTitle: toText),
          const SizedBox(height: 18),
          if(hasStops)...[
          TripRowTextWidget(title: locale.stopAt, subTitle: stopAt),
          const SizedBox(height: 18),
          ],
          TripRowTextWidget(
              title: locale.totalFare, subTitle: '${price.toStringAsFixed(2)} ${locale.egp}'),
          const SizedBox(height: 12),
          TripRowTextWidget(
              title: locale.payementMeathod, subTitle: paymentMethod),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: AppButton.build(
                  backgroundColor: AppColors.primaryColor,
                  type: AppButtonType.filled,
                  textColor: AppColors.white700,
                  text: locale.details,
                  onPressed: () {
                    context.push(Routes.myTripDetails, extra: trip);
                  },
                ),
              ),
              const SizedBox(width: 12),
              if (canRate == true)
                Expanded(
                  child: AppButton.build(
                    type: AppButtonType.filled,
                    backgroundColor: AppColors.backgroundRed,
                    textColor: AppColors.primaryColor,
                    text: locale.rate,
                    onPressed: () {
                      canRate
                          ? showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              backgroundColor: Colors.transparent,
                              builder: (_) => Padding(
                                padding: EdgeInsets.only(
                                  bottom:
                                      MediaQuery.of(context).viewInsets.bottom,
                                ),
                                child: RateBottomSheetUI(
                                  tripId: tripId,
                                  isFromOrderDetails: true,
                                ),
                              ),
                            )
                          : Dialogs.showFailedToast(
                              message: locale.youCantRateThisTrip);
                    },
                  ),
                )
            ],
          ),
        ],
      ),
    );
  }
}
