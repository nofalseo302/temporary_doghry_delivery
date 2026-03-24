import 'package:delivery/core/helpers/hive_helper.dart';
import 'package:delivery/features/drawer/my_account/widget/delete_account_bottom_sheet.dart';
import 'package:delivery/features/home/view/widget/logout_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:delivery/core/utils/assets.dart';
import 'package:delivery/core/utils/app_colors.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/app_styles.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../routes/app_routes.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String userName = 'مستخدم';
  String userImage = '';
  String phoneNumber = '';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadProfileData());
  }

  void _loadProfileData() {
    try {
      userName = HiveHelper.getFullNameSync() ?? 'مستخدم';
      userImage = HiveHelper.getImageSync() ?? '';
      phoneNumber = HiveHelper.getPhone() ?? '';
    } catch (_) {}
    if (mounted) setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return _ScreenContent(
        userName: userName, userImage: userImage, phoneNumber: phoneNumber);
  }
}

class _ScreenContent extends StatelessWidget {
  const _ScreenContent(
      {required this.userName,
      required this.userImage,
      required this.phoneNumber});

  final String userName;
  final String userImage;
  final String phoneNumber;

  void _navigateTo(BuildContext context, String route) {
    try {
      // Close the drawer if it's open
      if (Scaffold.maybeOf(context)?.isDrawerOpen ?? false) {
        Navigator.pop(context);
      }

      context.push(route);
    } catch (_) {
      context.push(route);
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context);
    return Material(
      color: AppColors.backgroundColor,
      child: SafeArea(
        child: Stack(children: [
          Positioned.fill(
            child: SingleChildScrollView(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    InkWell(
                      onTap: () =>
                          _navigateTo(context, Routes.editProfileScreen),
                      child: Padding(
                        padding: const EdgeInsets.only(top: 16, bottom: 24),
                        child: ListTile(
                          leading:
                              ClipOval(child: _Avatar(userImage: userImage)),
                          title: _UserInfo(
                              userName: userName, phoneNumber: phoneNumber),
                        ),
                      ),
                    ),
                    Container(
                      height: 8.h,
                      color: AppColors.lightGray,
                    ),
                    8.verticalSpace,
                    _item(context,
                        icon: Assets.user,
                        label: locale.myAccount,
                        onTap: () =>
                            _navigateTo(context, Routes.editProfileScreen)),
                    _item(context,
                        icon: Assets.finishedOrders,
                        label: locale.finishedOrders,
                        onTap: () => _navigateTo(context, Routes.myOrders)),
                    _item(context,
                        icon: Assets.walletDrawer,
                        label: locale.wallet,
                        onTap: () => _navigateTo(context, Routes.walletScreen)),
                    ListTile(
                      leading: Text(locale.settings,
                          style: AppStyles.font20w600
                              .copyWith(color: AppColors.textGrey)),
                    ),
                    _item(context,
                        icon: Assets.language,
                        label: locale.changeLanguage,
                        onTap: () =>
                            _navigateTo(context, Routes.changeLanguageScreen)),
                    _item(context,
                        icon: Assets.privacyPolicy,
                        label: locale.privacyPolicy,
                        onTap: () =>
                            _navigateTo(context, Routes.privacyPolicyScreen)),
                    _item(context,
                        icon: Assets.contactUs,
                        label: locale.contactUs,
                        onTap: () => _navigateTo(context, Routes.contactUs)),
                    _item(context,
                        icon: Assets.about,
                        label: locale.aboutUs,
                        onTap: () =>
                            _navigateTo(context, Routes.aboutUsServicesScreen)),
                    _item(context,
                        icon: Assets.deleteAccount,
                        label: locale.deleteAccount,
                        iconColor: Colors.red,
                        onTap: () => {
                              showModalBottomSheet(
                                context: context,
                                isScrollControlled: true,

                                // makes the sheet height dynamic
                                backgroundColor: Colors.transparent,
                                // keeps rounded corners visible
                                builder: (_) =>
                                    const DeleteAccountBottomSheet(),
                              )
                            }),
                    _item(context,
                        icon: Assets.logOut,
                        label: locale.logout,
                        iconColor: Colors.red, onTap: () {
                      showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: Colors.transparent,
                          builder: (_) => const LogoutBottomSheet());
                    }),
                    20.verticalSpace,
                  ]),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _item(
    BuildContext context, {
    required String icon,
    required String label,
    required VoidCallback onTap,
    Color? iconColor,
  }) {
    return ListTile(
      leading: Container(
        height: 40,
        width: 40,
        decoration: BoxDecoration(
            color: iconColor != null
                ? iconColor.withValues(alpha: 0.1)
                : AppColors.primaryColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: SvgPicture.asset(icon,
              color: iconColor ?? AppColors.primaryColor),
        ),
      ),
      trailing: const Icon(Icons.arrow_forward_ios,
          size: 16, color: AppColors.textGrey),
      title: Text(label,
          style: AppStyles.font16w700, overflow: TextOverflow.ellipsis),
      onTap: onTap,
      hoverColor: AppColors.primaryColor.withValues(alpha: 0.1),
      splashColor: AppColors.primaryColor.withValues(alpha: 0.2),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.userImage});

  final String userImage;

  @override
  Widget build(BuildContext context) {
    if (userImage.isNotEmpty) {
      return Image.network(userImage,
          height: 60.sp,
          width: 60.sp,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, p) =>
              p == null ? child : _placeholder(),
          errorBuilder: (c, e, s) => _icon());
    }
    return _icon();
  }

  Widget _icon() => Container(
      height: 60.sp,
      width: 60.sp,
      decoration:
          BoxDecoration(color: Colors.grey[200], shape: BoxShape.circle),
      child: SvgPicture.asset(
        Assets.user,
        fit: BoxFit.scaleDown,
        color: AppColors.primaryColor2,
      ));

  Widget _placeholder() => Container(
      height: 60.sp,
      width: 60.sp,
      color: Colors.grey[200],
      child: const Center(child: CircularProgressIndicator(strokeWidth: 2)));
}

class _UserInfo extends StatelessWidget {
  const _UserInfo({required this.userName, required this.phoneNumber});

  final String userName;
  final String phoneNumber;

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(userName.isNotEmpty ? userName : 'مستخدم',
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16.sp)),
      if (phoneNumber.isNotEmpty) ...[
        4.verticalSpace,
        Text(phoneNumber,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 14.sp, color: Colors.grey.shade600)),
      ],
    ]);
  }
}
