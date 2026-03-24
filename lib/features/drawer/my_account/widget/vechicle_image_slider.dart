import 'package:delivery/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:delivery/core/utils/app_colors.dart';
import '../../../../../../../core/utils/app_styles.dart';

class VehicleImageSlider extends StatefulWidget {
  final List<String> images;
  final int initialIndex;
  final ValueChanged<int> onPageChanged;

  const VehicleImageSlider({
    super.key,
    required this.images,
    required this.initialIndex,
    required this.onPageChanged,
  });

  @override
  State<VehicleImageSlider> createState() => VehicleImageSliderState();
}

class VehicleImageSliderState extends State<VehicleImageSlider> {
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PageView.builder(
      controller: _pageController,
      itemCount: widget.images.length,
      onPageChanged: widget.onPageChanged,
      itemBuilder: (context, index) {
        return Container(
          margin: const EdgeInsets.all(16).r,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16.r),
            color: const Color(0xffF8F9FA),
            border: Border.all(
              color: Colors.grey.shade200,
              width: 1,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16.r),
            child: Stack(
              children: [
                // Main Image
                Center(
                  child: Image.network(
                    widget.images[index],
                    height: 250.h,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.broken_image_outlined,
                            size: 60.sp,
                            color: Colors.grey.shade400,
                          ),
                          8.verticalSpace,
                          Text(
                            'failedToLoadImage',
                            style: AppStyles.font14w600.copyWith(
                              color: Colors.grey.shade500,
                              fontSize: 12.sp,
                            ),
                          ),
                        ],
                      );
                    },
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Center(
                        child: CircularProgressIndicator(
                          value: loadingProgress.expectedTotalBytes != null
                              ? loadingProgress.cumulativeBytesLoaded /
                                  loadingProgress.expectedTotalBytes!
                              : null,
                          color: AppColors.primaryColor,
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
