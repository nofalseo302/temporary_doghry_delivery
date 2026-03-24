import 'package:delivery/core/Utils/app_colors.dart';
import 'package:delivery/core/utils/app_styles.dart';
import 'package:delivery/core/utils/assets.dart';
import 'package:delivery/features/drawer/my_account/screens/profile_screen.dart';
import 'package:delivery/features/home_delivery/screen/delivery_home_screen.dart';
import 'package:delivery/features/my_orders/screen/my_orders.dart';
import 'package:delivery/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

class BottomNavigationBar extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onItemTapped;

  const BottomNavigationBar({
    super.key,
    required this.selectedIndex,
    required this.onItemTapped,
  });

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context)!;

    final List<_NavigationItem> navigationItems = [
      _NavigationItem(icon: Assets.home, label: locale.home, index: 0),
      _NavigationItem(icon: Assets.orders, label: locale.myOrders, index: 1),
      _NavigationItem(
          icon: Assets.navProfile, label: locale.myAccount, index: 2),
    ];

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: AppColors.darkGray,
            offset: Offset.zero,
            blurRadius: 2,
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: navigationItems
              .map((item) => _buildNavItem(context, item))
              .toList(),
        ),
      ),
    );
  }

  Widget _buildNavItem(BuildContext context, _NavigationItem item) {
    final bool isSelected = selectedIndex == item.index;

    return InkWell(
      onTap: () => onItemTapped(item.index),
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: Container(
        color: Colors.transparent,
        width: 100.w,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 4.h,
              width: isSelected ? 20.w : 0,
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primaryColor : Colors.transparent,
                borderRadius:
                    BorderRadius.vertical(bottom: Radius.circular(4.r)),
              ),
            ),
            10.verticalSpace,
            SvgPicture.asset(
              item.icon,
              height: 24.h,
              width: 24.w,
              colorFilter: ColorFilter.mode(
                isSelected ? AppColors.primaryColor : AppColors.iconGrey,
                BlendMode.srcIn,
              ),
            ),
            6.verticalSpace,
            Text(
              item.label,
              style: AppStyles.font14w400.copyWith(
                color: isSelected ? AppColors.primaryColor : AppColors.iconGrey,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
            10.verticalSpace,
          ],
        ),
      ),
    );
  }
}

class _NavigationItem {
  final String icon;
  final String label;
  final int index;

  const _NavigationItem(
      {required this.icon, required this.label, required this.index});
}

class MainLayoutScreen extends StatefulWidget {
  final int startIndex;

  const MainLayoutScreen({super.key, this.startIndex = 0});

  @override
  State<MainLayoutScreen> createState() => _MainLayoutScreenState();
}

class _MainLayoutScreenState extends State<MainLayoutScreen> {
  late int _currentIndex;

  final List<Widget> _screens = [
    const DeliveryHomeScreen(),
    MyOrdersScreen(),
    const ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.startIndex;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        selectedIndex: _currentIndex,
        onItemTapped: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
    );
  }
}
