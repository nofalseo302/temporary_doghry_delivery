import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:delivery/core/Utils/app_colors.dart';
import 'package:delivery/core/utils/app_styles.dart';
import 'package:delivery/core/utils/assets.dart';
import 'package:delivery/l10n/app_localizations.dart';
import 'package:delivery/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class OrdersCard extends StatefulWidget {
  const OrdersCard({super.key});

  @override
  State<OrdersCard> createState() => _OrdersCardState();
}

class _OrdersCardState extends State<OrdersCard> {
  bool isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context)!;

    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: 8.h,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.whiteColor,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: AppColors.blackColor.withOpacity(.05)),
          boxShadow: [
            BoxShadow(
              color: AppColors.blackColor.withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            // 1. Header: Date and Status
            Padding(
              padding: EdgeInsets.all(16.r),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '٧ ديسيمبر - ٢:٤٥ م',
                    style: AppStyles.font16w700
                        .copyWith(color: AppColors.black200),
                  ),
                  _buildStatusBadge('تم الإستلام', AppColors.greenColor),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.lightGray),

            // 2. Main Info: Logo, Name, and Toggle
            ListTile(
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              leading: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.lightGray),
                ),
                child: ClipOval(
                  child: CachedNetworkImage(
                    imageUrl: Assets.networkPlaceHolder,
                    errorWidget: (context, url, error) =>
                        const Icon(Icons.restaurant, color: AppColors.iconGrey),
                    width: 50.w,
                    height: 50.w,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              title: Text('Burger King', style: AppStyles.font16w700),
              subtitle: Text(
                '${locale.orderNumber} #1232',
                style: AppStyles.font14w400.copyWith(color: AppColors.iconGrey),
              ),
              trailing: Icon(
                isExpanded
                    ? Icons.keyboard_arrow_up
                    : Icons.keyboard_arrow_down,
                color: AppColors.iconGrey,
              ),
              onTap: () => setState(() => isExpanded = !isExpanded),
            ),

            // 3. Expandable Section (Animated)
            AnimatedCrossFade(
              firstChild: const SizedBox.shrink(),
              secondChild: _buildOrderDetails(),
              crossFadeState: isExpanded
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,
              duration: const Duration(milliseconds: 300),
            ),

            // 4. Footer: Price and Action
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 16.h),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '250 ${locale.egp}',
                        style: AppStyles.font16w700
                            .copyWith(color: AppColors.primaryColor2),
                      ),
                      GestureDetector(
                        onTap: () {
                          context.push(Routes.orderPaymentDetails);
                        },
                        child: Text(
                          locale.paymentDetails,
                          style: AppStyles.font14w400.copyWith(
                            color: AppColors.black200,
                            decoration: TextDecoration.underline,
                            decorationColor: AppColors.iconGrey,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  // GestureDetector(
                  //     onTap: (){
                  //       context.push(Routes.orderDetails);
                  //     },
                  //     child: Container(
                  //   padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                  //   decoration: BoxDecoration(
                  //     border: Border.all(
                  //       color: AppColors.primaryColor,
                  //       width: 1.5.w,
                  //     ),
                  //     borderRadius: BorderRadius.circular(24.r),
                  //   ),
                  //   child: Center(
                  //     child: Text(
                  //       locale.orderDetails,
                  //       style: AppStyles.font14w600.copyWith(color: AppColors.primaryColor),
                  //     ),
                  //   ),
                  // ))
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String text, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Text(
        text,
        style: AppStyles.font16w700.copyWith(color: color),
      ),
    );
  }

  Widget _buildOrderDetails() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      child: Column(
        children: [
          _orderItemRow('كلاسيك تشيز برجر', '١٤٠ ج.م'),
          SizedBox(height: 8.h),
          _orderItemRow('بطاطس حجم عائلي', '٦٠ ج.م'),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8.0),
            child: Divider(color: AppColors.lightGray, thickness: 0.5),
          ),
        ],
      ),
    );
  }

  Widget _orderItemRow(String name, String price) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(name,
            style: AppStyles.font16w700.copyWith(color: AppColors.black200)),
        Text(price,
            style: AppStyles.font16w700.copyWith(color: AppColors.blackColor)),
      ],
    );
  }
}
