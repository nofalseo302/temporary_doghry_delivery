import 'package:delivery/core/utils/app_styles.dart';
import 'package:delivery/core/utils/assets.dart';
import 'package:flutter/material.dart';
 import 'package:delivery/core/utils/app_colors.dart';
import 'package:flutter_svg/flutter_svg.dart';

class StarRating extends StatelessWidget {
  final double rating;
  final int maxRating;
  final Color filledColor;
  final Color emptyColor;

  const StarRating({
    super.key,
    required this.rating,
    this.maxRating = 5,
    this.filledColor = AppColors.primaryColor,
    this.emptyColor = AppColors.white700,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        ...List.generate(maxRating, (index) {
          if (index < rating) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal:2),
              child: SvgPicture.asset(
                Assets.starRating,
                color: filledColor,
              ),
            );
          } else if (index < rating && rating - index < 1) {
            // For half star if needed
            return Icon(
              Icons.star_half_rounded,
              color: filledColor,
            );
          } else {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: SvgPicture.asset(
                Assets.starRating,
                color: emptyColor,
              ),
            );
          }
        }),
        const SizedBox(width: 8),
        Text(
          "($rating)",
          style: AppStyles.font12w500
              .copyWith(color: AppColors.darkGray, fontSize: 12),
        ),
      ],
    );
  }
}
