// import 'package:delivery/core/Utils/app_colors.dart';
// import 'package:delivery/core/utils/app_styles.dart';
// import 'package:delivery/core/utils/assets.dart';
// import 'package:delivery/features/splash_feature/view/screen/widgets/build_animation_button.dart';
// import 'package:delivery/l10n/app_localizations.dart';
// import 'package:delivery/routes/app_routes.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:go_router/go_router.dart';
//
// import '../../../../core/helpers/hive_helper.dart'; // ضيف دي في الـ pubspec
//
// class OnBoardingScreen extends StatefulWidget {
//   const OnBoardingScreen({super.key});
//
//   @override
//   State<OnBoardingScreen> createState() => _OnBoardingScreenState();
// }
//
// class _OnBoardingScreenState extends State<OnBoardingScreen>
//     with TickerProviderStateMixin {
//   late PageController _pageController;
//   int currentIndex = 0;
//
//   // Animation Controllers
//   late AnimationController _contentController;
//   late Animation<double> _contentFade;
//   late Animation<Offset> _contentSlide;
//
//   final List<String> images = [
//     Assets.onboarding1,
//     Assets.onboarding2,
//     Assets.onboarding3,
//   ];
//
//   @override
//   void initState() {
//     super.initState();
//     _pageController = PageController();
//
//     _contentController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 600),
//     );
//
//     _contentFade = CurvedAnimation(
//       parent: _contentController,
//       curve: Curves.easeIn,
//     );
//     _contentSlide = Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero)
//         .animate(
//       CurvedAnimation(
//         parent: _contentController,
//         curve: Curves.easeOutBack,
//       ),
//     );
//
//     _contentController.forward();
//   }
//
//   @override
//   void dispose() {
//     _pageController.dispose();
//     _contentController.dispose();
//     super.dispose();
//   }
//
//   void _onPageChanged(int index) {
//     setState(() => currentIndex = index);
//     _contentController.reset();
//     _contentController.forward();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final locale = AppLocalizations.of(context)!;
//     final titles = [
//       locale.onboardingTitle1,
//       locale.onboardingTitle2,
//       locale.onboardingTitle3,
//     ];
//     final subtitles = [
//       locale.onboardingSubtitle1,
//       locale.onboardingSubtitle2,
//       locale.onboardingSubtitle3,
//     ];
//
//     return Scaffold(
//       backgroundColor: AppColors.whiteColor,
//       body: Stack(
//         children: [
//           // 1. Background Image with Parallax & Gradient Overlay
//           PageView.builder(
//             controller: _pageController,
//             onPageChanged: _onPageChanged,
//             itemCount: images.length,
//             itemBuilder: (context, index) {
//               return Stack(
//                 // fit: StackFit.expand,
//                 children: [
//                   Column(
//                     mainAxisAlignment: MainAxisAlignment.start,
//                     children: [
//                       120.verticalSpace,
//                       Center(
//                         child: Image.asset(
//                           images[index],
//                           fit: BoxFit.cover,
//                         ),
//                       ),
//                     ],
//                   ),
//                   // Dark/Gradient Overlay for readability
//                   Container(
//                     decoration: BoxDecoration(
//                       gradient: LinearGradient(
//                         begin: Alignment.topCenter,
//                         end: Alignment.bottomCenter,
//                         colors: [
//                           // Colors.black.withOpacity(0.2),
//                           Colors.transparent,
//                           AppColors.whiteColor.withOpacity(0.8),
//                           AppColors.whiteColor,
//                         ],
//                         stops: const [0.0, 0.4, 0.75, 0.9],
//                       ),
//                     ),
//                   ),
//                 ],
//               );
//             },
//           ),
//
//           //  Content Area
//           Align(
//             alignment: Alignment.bottomCenter,
//             child: Padding(
//               padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 40.h),
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   30.verticalSpace,
//                   // Animated Text Content
//                   FadeTransition(
//                     opacity: _contentFade,
//                     child: SlideTransition(
//                       position: _contentSlide,
//                       child: Column(
//                         children: [
//                           Text(
//                             titles[currentIndex],
//                             textAlign: TextAlign.center,
//                             style: AppStyles.font24w500.copyWith(
//                               color: AppColors.primaryColor2,
//                               fontSize: 26.sp,
//                               height: 1.2,
//                             ),
//                           ),
//                           16.verticalSpace,
//                           Text(
//                             subtitles[currentIndex],
//                             textAlign: TextAlign.center,
//                             style: AppStyles.font16w400.copyWith(
//                               color: AppColors.blackColor.withOpacity(0.65),
//                               height: 1.6,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//
//                   40.verticalSpace,
//
//                   // 4. Action Button (The circular one you requested to keep)
//                   GestureDetector(
//                     onTap: () {
//                       if (currentIndex < images.length - 1) {
//                         _pageController.nextPage(
//                           duration: const Duration(milliseconds: 600),
//                           curve: Curves.easeInOutQuart,
//                         );
//                       } else {
//                         _navigateToWelcome();
//                       }
//                     },
//                     child: buildAnimatedButton(locale, currentIndex, images),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   void _navigateToWelcome() {
//     HiveHelper.setOnboardingViewed();
//     context.go(Routes.welcomeScreen);
//   }
// }
