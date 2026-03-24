import 'package:delivery/core/MainWidgets/Button/custom_back_button.dart';
import 'package:delivery/core/utils/app_colors.dart';
import 'package:delivery/core/utils/app_styles.dart';
import 'package:delivery/core/utils/assets.dart';
import 'package:delivery/features/my_orders/screen/widgets/orders_card.dart';
import 'package:delivery/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

class MyOrdersScreen extends StatefulWidget {
  final bool isFromNavBar;
  MyOrdersScreen({super.key, this.isFromNavBar = false});

  @override
  State<MyOrdersScreen> createState() => _MyOrdersScreenState();
}

class _MyOrdersScreenState extends State<MyOrdersScreen> {
  // To track the selected filter
  String selectedFilter = 'منذ ٣ اشهر';


  @override
  void initState() {
    super.initState();

  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppColors.whiteColor,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(70),
        child: AppBar(
          centerTitle: true,
          backgroundColor: AppColors.whiteColor,
          elevation: 0,
          title: Text(locale.myOrders, style: AppStyles.font24w700),
          leadingWidth: 100.w, // Ensure enough space for the leading container
          leading:widget.isFromNavBar
              ? const SizedBox.shrink()
              : Padding(
            padding: EdgeInsetsDirectional.only(start: 20.w),
            child: const Center(child: CustomBackButton()),
          ),
          actions: [
            Padding(
              padding: EdgeInsetsDirectional.symmetric(horizontal: 20.w, ),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.lightGray.withOpacity(0.3), // Matches light grey in image
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: PopupMenuButton<String>(
                  color: AppColors.whiteColor,
                  icon: SvgPicture.asset('assets/svg/filter.svg', color: AppColors.primaryColor2,),
                  offset: const Offset(0, 50), // Position the menu below the icon
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15.r),
                  ),
                  onSelected: (String value) {
                    setState(() {
                      selectedFilter = value;
                    });
                    // Add your filtering logic here
                  },
                  itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                    _buildPopupMenuItem('منذ ٣ اشهر', isSelected: selectedFilter == 'منذ ٣ اشهر'),
                    _buildPopupMenuItem('منذ ٦ اشهر', isSelected: selectedFilter == 'منذ ٦ اشهر'),
                    _buildPopupMenuItem('هذة السنة', isSelected: selectedFilter == 'هذة السنة'),
                    _buildPopupMenuItem('كل الوقت', isSelected: selectedFilter == 'كل الوقت'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Container(
            height: 8.h,
            width: double.infinity,
            color: AppColors.lightGray,
          ),
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
              itemCount: 5,
              itemBuilder: (context, index) {
                return const OrdersCard();
              },
            ),
          ),
        ],
      ),
    );
  }

  PopupMenuItem<String> _buildPopupMenuItem(String title, {required bool isSelected}) {
    return PopupMenuItem<String>(

      value: title,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 8.w),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryColor.withOpacity(0.05) : Colors.transparent,
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Text(
          title,
          textAlign: TextAlign.right, // For Arabic alignment
          style: AppStyles.font14w400.copyWith(
            color: isSelected ? AppColors.primaryColor : AppColors.blackColor,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}