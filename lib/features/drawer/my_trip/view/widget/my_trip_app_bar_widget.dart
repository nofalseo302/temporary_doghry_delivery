import 'package:delivery/core/MainWidgets/AppBar/custom_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:delivery/core/utils/assets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
  
 import 'package:flutter_svg/svg.dart';
import '../../../../../core/utils/app_colors.dart';
import '../../../../../core/utils/app_styles.dart';
import '../../../../../l10n/app_localizations.dart';

class MyTripAppBarWidget extends StatelessWidget {
  final Function(String) onSearchChanged;

   MyTripAppBarWidget({super.key, required this.onSearchChanged});

  final TextEditingController searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context);

    return Container(
      decoration: BoxDecoration(
          color: AppColors.whiteColor,
        boxShadow: [
          BoxShadow(
            color: AppColors.blackColor.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ]
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CustomAppBar(title: locale.trips,),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10).r,
            child: SizedBox(
              height: 50,
              child: TextFormField(
                controller: searchController,
                decoration: InputDecoration(
                  hintText: locale.searchForTrip ,
                  hintStyle: AppStyles.font13w400
                      .copyWith(color: AppColors.iconGrey),
                  filled: true,
                  fillColor: AppColors.fieldColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10.0),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 15),
                  prefixIcon: Padding(
                    padding: const EdgeInsets.all(10),
                    child: SvgPicture.asset(
                      Assets.search,
                      color: AppColors.iconGrey,
                    ),
                  ),
                ),
                onChanged: (value) {
                  onSearchChanged(value);
                },
                onFieldSubmitted: (value) {
                  onSearchChanged(value);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
