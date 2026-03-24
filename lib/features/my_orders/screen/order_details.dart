// import 'package:cached_network_image_ce/cached_network_image.dart';
// import 'package:delivery/core/MainWidgets/AppBar/custom_app_bar.dart';
// import 'package:delivery/core/utils/app_styles.dart';
// import 'package:delivery/core/utils/assets.dart';
// import 'package:delivery/l10n/app_localizations.dart';
// import 'package:delivery/core/utils/app_colors.dart';
// import 'package:delivery/l10n/app_localizations.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
//
// class OrderDetails extends StatelessWidget {
//   const OrderDetails({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     final locale = AppLocalizations.of(context)!;
//     return Scaffold(
//       backgroundColor: Colors.white,
//       appBar: PreferredSize(preferredSize: Size.fromHeight(70),
//           child: CustomAppBar(title:locale.orderDetails)),
//       body: SingleChildScrollView(
//         child: Column(
//           children: [
//             Divider(thickness: 8, color: Color(0xFFF1F5F9)),
//             _buildOrderInfoSection(),
//             Divider(thickness: 8, color: Color(0xFFF1F5F9)),
//             _buildAddressSection(context),
//             Divider(thickness: 8, color: Color(0xFFF1F5F9)),
//             _buildStatusSection(context),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildOrderInfoSection() {
//     return Padding(
//       padding: EdgeInsets.all(16.w),
//       child: Column(
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Row(
//                 children: [
//                   Text(
//                     "رقم الطلب ",
//                     style:  AppStyles.font16w700.copyWith(
//                         color: AppColors.blackColor),
//                   ),
//                   Text(
//                     "#238793",
//                     style:  AppStyles.font16w700.copyWith(
//                         color: AppColors.primaryColor),
//                   ),
//                 ],
//               ),
//               Container(
//                 padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
//                 decoration: BoxDecoration(
//                   color: AppColors.primaryColor2.withOpacity(.1),
//                   borderRadius: BorderRadius.circular(4),
//                 ),
//                 child: Text(
//                   "قيد التنفيذ",
//                   style:  AppStyles.font16w700.copyWith(
//                       color: AppColors.primaryColor2),
//                 ),
//               ),
//             ],
//           ),
//           SizedBox(height: 16.h),
//           Row(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   CachedNetworkImage(
//                     imageUrl: "https://www.pngall.com/wp-content/uploads/5/Classic-Cheese-Burger-PNG-High-Quality-Image.png",
//                     errorWidget: (context, url, error) => Image.asset(
//                       Assets.logo,
//                       fit: BoxFit.contain,
//                     ),
//                     fit: BoxFit.contain,
//                     height: 80.h,
//                     width: 80.w,
//                   ),
//                 ],
//               ),
//               12.horizontalSpace,
//               Expanded(
//                 child: Column(
//                   children: [
//                     _buildDetailRow("كلاسيك تشيز برجر", "",isBlack: true),
//                     _buildDetailRow("تاريخ الطلب", "7 ديسمبر 2025"),
//                     _buildDetailRow("الكمية", "x3"),
//                     _buildDetailRow("السعر", "450 جنية"),
//                     _buildDetailRow("الاجمالى", "470 جنية", isBold: true),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildDetailRow(String label, String value, {bool isBold = false,bool isBlack=false}) {
//     return Padding(
//       padding: EdgeInsets.symmetric(vertical: 2.h),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Expanded(
//             flex: 1,
//             child: Text(
//               label,
//               style: AppStyles.font16w700.copyWith(color: isBlack?AppColors.blackColor:AppColors.iconGrey),
//             ),
//           ),
//           Expanded(
//             flex: 1,
//             child: Text(
//               value,
//               overflow: TextOverflow.ellipsis,
//               maxLines: 2,
//               style: AppStyles.font16w700.copyWith(
//                 color: AppColors.blackColor,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildAddressSection(BuildContext context) {
//     return Padding(
//       padding: EdgeInsets.all(16.w),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text(
//                 "عنوان التوصيل (المنزل)",
//                 style: AppStyles.font16w700.copyWith(
//                   color: AppColors.blackColor,
//                 ),
//               ),]
//           ),
//           Text(
//             "Sami awad",
//             style: AppStyles.font16w400.copyWith(color: AppColors.primaryColor),
//           ),
//           SizedBox(height: 4.h),
//           Row(
//             children: [
//               Text(
//                 " توصيل إلى ",
//                 overflow: TextOverflow.ellipsis,
//
//                 style: AppStyles.font16w400.copyWith(
//                   color: AppColors.blackColor,
//                 ),
//               ),
//               Expanded(
//                 child: Text(
//                   " المنوفية - شبين الكوم ",
//                   overflow: TextOverflow.ellipsis,
//                   maxLines: 2,
//                   style: AppStyles.font16w400.copyWith(color: AppColors.iconGrey),
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildStatusSection(BuildContext context) {
//     return Padding(
//       padding: EdgeInsets.all(16.w),
//       child: Column(
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text(
//                 "حالة الطلب",
//                 style:  AppStyles.font16w700.copyWith(
//                     color: AppColors.blackColor),
//               ),
//               OutlinedButton(
//                 onPressed: () {
//                   showModalBottomSheet(
//                     context: context,
//                     builder: (context) => const CancelOrderButtomSheet(),
//                   );
//                 },
//                 style: OutlinedButton.styleFrom(
//                   side: BorderSide(color: AppColors.redColor),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                 ),
//                 child: Text(
//                   "الغاء التوصيل",
//                   style: AppStyles.font16w700.copyWith(
//                     color: AppColors.redColor,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//           SizedBox(height: 20.h),
//           _buildTimelineItem(
//             "استلام الطلب",
//             "July 26, 2024, 10:00 AM",
//             AppImages.checkCircle,
//             true,
//             true,
//           ),
//           _buildTimelineItem(
//             "جار التحضير",
//             "July 26, 2024, 10:30 AM",
//             AppImages.box,
//             true,
//             true,
//           ),
//           _buildTimelineItem(
//             "خرج للتوصيل",
//             "July 26, 2024, 11:00 AM",
//             AppImages.deliveryCar,
//             true,
//             false,
//             isHighlight: true,
//           ),
//           _buildTimelineItem(
//             "تم التوصيل",
//             "",
//             AppImages.checkCircle,
//             false,
//             true,
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildTimelineItem(
//     String title,
//     String time,
//     String icon,
//     bool showLine,
//     bool isFinished, {
//     bool isHighlight = false,
//   }) {
//     return Row(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Column(
//           children: [
//             CustomImageHandler(
//               icon,
//               color: isHighlight
//                   ? AppColors.primaryColor2
//                   : (isFinished ? AppColors.blackColor : AppColors.grey),
//             ),
//             if (showLine)
//               Container(width: 1, height: 40, color: Colors.grey.shade300),
//           ],
//         ),
//         SizedBox(width: 12.w),
//         Expanded(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 title,
//                 style: AppStyles.font16w700.copyWith(
//                   color: AppColors.blackColor,
//                 ),
//               ),
//               if (time.isNotEmpty)
//                 Text(
//                   time,
//                   style: AppStyles.font16w400.copyWith(
//                     color: AppColors.primaryColor,
//                   ),
//                 ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
// }
