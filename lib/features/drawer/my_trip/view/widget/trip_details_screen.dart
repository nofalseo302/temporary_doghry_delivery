import 'package:delivery/features/drawer/my_trip/logic/models/trips_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../../core/MainWidgets/rating_stars.dart';
import '../../../../../core/helpers/hive_helper.dart';
import '../../../../../core/utils/app_colors.dart';
import '../../../../../core/utils/app_styles.dart';
import '../../../../../core/utils/assets.dart';
import '../../../../../l10n/app_localizations.dart';

class TripDetailsItemWidget extends StatelessWidget {
  final TripsModel trip;

  const TripDetailsItemWidget({
    super.key,
    required this.trip,
  });

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context);

    // Extract data from trip model
    final customerName =
        trip.passenger.name.isNotEmpty ? trip.passenger.name : '-';
    final customerRate = trip.passenger.rating;
    final fromText = trip.pickupLocation.address.isNotEmpty
        ? trip.pickupLocation.address
        : '-';
    final toText =
        trip.destination.address.isNotEmpty ? trip.destination.address : '-';
    final distance = trip.finalDistance;
    final journeyDate = trip.tripDate.isNotEmpty ? trip.tripDate : '-';
    final duration = trip.tripTime.isNotEmpty ? trip.tripTime : '-';
    final price = trip.finalPrice ?? 0;
    final paymentMethod =
        trip.paymentMethod.isNotEmpty ? trip.paymentMethod : '-';
    final tripId = trip.counterId.toString();
    final hasStops = trip.stops.isNotEmpty;
    final stopAt = hasStops && trip.stops[0].address.isNotEmpty
        ? trip.stops[0].address
        : '-';
    final tips = trip.tip ?? 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                  text: locale.tripNumber,
                  style: AppStyles.font14w600
                      .copyWith(color: AppColors.primaryColor)),
              TextSpan(text: ' #$tripId ', style: AppStyles.font14w600),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            ClipOval(
              child: trip.passenger.avatar.isNotEmpty
                  ? Image.network(
                      trip.passenger.avatar,
                      width: 40,
                      height: 40,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Colors.grey[200],
                            shape: BoxShape.circle,
                          ),
                          child: SvgPicture.asset(
                            Assets.user,
                            fit: BoxFit.scaleDown,
                          ),
                        );
                      },
                    )
                  : Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        shape: BoxShape.circle,
                      ),
                      child: SvgPicture.asset(
                        Assets.user,
                        fit: BoxFit.scaleDown,
                      ),
                    ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(customerName, style: AppStyles.font18w600),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      StarRating(
                        rating: customerRate,
                      ),
                      const SizedBox(width: 4),
                      // Text("$customerRate",
                      //     style: AppStyles.font14w600
                      //         .copyWith(color: const Color(0xff8A8A8A))),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
              color: AppColors.backgroundColor,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  spreadRadius: 2,
                  blurRadius: 5,
                  offset: const Offset(0, 3),
                ),
              ]),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TripRowTextWidget(title: locale.from, subTitle: fromText),
              const SizedBox(height: 12),
              TripRowTextWidget(title: locale.to, subTitle: toText),
              const SizedBox(height: 12),
              if (hasStops) ...[
                TripRowTextWidget(title: locale.stopAt, subTitle: stopAt),
                const SizedBox(height: 12),
              ],
              TripRowTextWidget(
                  title: locale.distance,
                  subTitle:
                      "${distance.toStringAsFixed(2)} ${locale.egp}"),
              const SizedBox(height: 12),
              TripRowTextWidget(
                  title: locale.journeyDate, subTitle: journeyDate),
              const SizedBox(height: 12),
              TripRowTextWidget(
                  title: locale.journeyDuration, subTitle: duration),
              const SizedBox(height: 12),
              if(tips!=0)...[TripRowTextWidget(
                  title: locale.tips,
                  subTitle: tips.toStringAsFixed(2),
                  color: AppColors.primaryColor),
              const SizedBox(height: 12),],
              TripRowTextWidget(
                  title: locale.totalFare,
                  subTitle:  "${trip.finalPrice.toStringAsFixed(2)} ${locale.egp}",
                  color: AppColors.primaryColor),
              const SizedBox(height: 12),
              TripRowTextWidget(
                  title: locale.paymentType, subTitle: paymentMethod),

            ],
          ),
        ),
      ],
    );
  }
}

class TripRowTextWidget extends StatelessWidget {
  final String title;
  final String subTitle;
  final Color? color;

  const TripRowTextWidget({
    super.key,
    required this.title,
    required this.subTitle,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title,
            style:
                AppStyles.font14w600.copyWith(color: const Color(0xff8A8A8A))),
        const Spacer(),
        Expanded(
          child: Text(subTitle,
              style: AppStyles.font14w600
                  .copyWith(color: color ?? AppColors.blackColor),
              textAlign: TextAlign.end),
        ),
      ],
    );
  }
}
