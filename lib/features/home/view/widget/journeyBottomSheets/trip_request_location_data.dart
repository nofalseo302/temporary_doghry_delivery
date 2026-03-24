import 'package:dotted_line/dotted_line.dart';
import 'package:delivery/core/utils/app_colors.dart';
import 'package:delivery/core/utils/app_styles.dart';
import 'package:delivery/core/utils/assets.dart';
import 'package:delivery/features/home/data/models/trip_model.dart';
import 'package:delivery/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
class RideTimeline extends StatelessWidget {
  RideTimeline({
    super.key,
    required this.hasStop,
    required this.tripRequest,
  });
  
  final bool hasStop;
  final TripRequest tripRequest;
  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context);
    final stops = tripRequest.stops;
    final segments = tripRequest.segments;
    
    // Calculate times for each segment
    int currentTime = 0;
    final List<int> segmentTimes = [];
    for (int i = 0; i < segments.length; i++) {
      currentTime += segments[i];
      segmentTimes.add(currentTime);
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            buildSvgPicture(Assets.pickUpSvg),
            SizedBox(height: 4),
            // Build stops with times
            if (hasStop) ...[
              for (int i = 0; i < stops.length; i++) ...[
                _buildDottedWithTime(
                  i < segmentTimes.length 
                      ? "${segmentTimes[i]} ${locale.minute}"
                      : i < segments.length 
                          ? "${segments[i]} ${locale.minute}"
                          : "${tripRequest.time} ${locale.minute}",
                ),
                buildSvgPicture(Assets.stopSvg),
                SizedBox(height: 4),
              ],
            ],
            // Final segment time to destination
            if (segments.isNotEmpty)
              _buildDottedWithTime(
                "${tripRequest.time} ${locale.minute}",
              ),
            buildSvgPicture(Assets.dropOffSvg),
          ],
        ),
        SizedBox(width: 16),

        // RIGHT SIDE (texts)
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// Pickup
              _routeItem(
                title: locale.pickupLocation,
                subtitle: tripRequest.pickupLocation,
              ),

              // Build stops
              if (hasStop) ...[
                for (int i = 0; i < stops.length; i++) ...[
                  SizedBox(height: 16),
                  _routeItem(
                    title: "${locale.stopLocation} ${i + 1}",
                    subtitle: stops[i],
                  ),
                ],
              ],

              SizedBox(height: 16),

              /// Drop off
              _routeItem(
                title: locale.dropOffAt,
                subtitle: tripRequest.destination,
              ),
            ],
          ),
        )
      ],
    );
  }

  Row _buildDottedWithTime(String time) {
    return Row(
      children: [
        Text(time,
            style: TextStyle(color: Colors.grey, fontSize: 14)),
        8.horizontalSpace,
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 5),
          child: SizedBox(
            height: 30,
            child: DottedLine(
              direction: Axis.vertical,
              dashLength: 4,
              dashGapLength: 4,
              lineThickness: 2,
              dashColor: AppColors.primaryColor,
            ),
          ),
        ),
        13.horizontalSpace,
      ],
    );
  }

  SvgPicture buildSvgPicture(String image) {
    return SvgPicture.asset(
      image,
      width: 30,
      height: 30,
    );
  }

  Widget _routeItem({
    required String title,
    required String subtitle,
    // String? time,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppStyles.font13w400
              .copyWith(color: AppColors.black.withOpacity(.5)),
        ),
        SizedBox(height: 4),
        Text(
          subtitle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppStyles.font13w400.copyWith(color: AppColors.black),
        ),
      ],
    );
  }
}

