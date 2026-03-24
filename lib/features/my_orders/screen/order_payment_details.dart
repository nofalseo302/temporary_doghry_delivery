import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:delivery/core/MainWidgets/AppBar/custom_app_bar.dart';
import 'package:delivery/core/utils/app_styles.dart';
import 'package:delivery/core/utils/assets.dart';
import 'package:flutter/material.dart';
import 'package:delivery/core/utils/app_colors.dart';
import 'package:delivery/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

class OrderPaymentDetails extends StatelessWidget {
  const OrderPaymentDetails({super.key});

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(70),
        child: CustomAppBar(title: locale.paymentDetails),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Divider(thickness: 8, color: Color(0xFFF1F5F9)),
            _buildOrderInfoSection(),
            Divider(thickness: 8, color: Color(0xFFF1F5F9)),
            _buildAddressSection(context),
            Divider(thickness: 8, color: Color(0xFFF1F5F9)),
            _buildStatusSection(context),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderInfoSection() {
    return Padding(
      padding: EdgeInsets.all(16.w),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(
                    "رقم الطلب ",
                    style: AppStyles.font16w700.copyWith(
                      color: AppColors.blackColor,
                    ),
                  ),
                  Text(
                    "#238793",
                    style: AppStyles.font16w700.copyWith(
                      color: AppColors.primaryColor,
                    ),
                  ),
                ],
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primaryColor2.withOpacity(.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  "قيد التنفيذ",
                  style: AppStyles.font16w700.copyWith(
                    color: AppColors.primaryColor2,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CachedNetworkImage(
                    imageUrl: Assets.networkPlaceHolder,
                    errorWidget: (context, url, error) => Image.asset(
                      Assets.logo,
                      fit: BoxFit.contain,
                    ),
                    fit: BoxFit.contain,
                    height: 80.h,
                    width: 80.w,
                  )
                ],
              ),
              12.horizontalSpace,
              Expanded(
                child: Column(
                  children: [
                    _buildDetailRow("كلاسيك تشيز برجر", "", isBlack: true),
                    _buildDetailRow("تاريخ الطلب", "7 ديسمبر 2025"),
                    _buildDetailRow("الكمية", "x3"),
                    _buildDetailRow("السعر", "450 جنية"),
                    _buildDetailRow("الاجمالى", "470 جنية", isBold: true),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(
    String label,
    String value, {
    bool isBold = false,
    bool isBlack = false,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 2.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            flex: 1,
            child: Text(
              label,
              style: AppStyles.font16w700.copyWith(
                color: isBlack ? AppColors.blackColor : AppColors.iconGrey,
              ),
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              value,
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
              style: AppStyles.font16w700.copyWith(color: AppColors.blackColor),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddressSection(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "عنوان التوصيل (المنزل)",
                style: AppStyles.font16w700.copyWith(
                  color: AppColors.blackColor,
                ),
              ),
            ],
          ),
          Text(
            "Sami awad",
            style: AppStyles.font16w400.copyWith(color: AppColors.primaryColor),
          ),
          SizedBox(height: 4.h),
          Row(
            children: [
              Text(
                " توصيل إلى ",
                overflow: TextOverflow.ellipsis,
                style: AppStyles.font16w400.copyWith(
                  color: AppColors.blackColor,
                ),
              ),
              Expanded(
                child: Text(
                  " المنوفية - شبين الكوم ",
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                  style: AppStyles.font16w400.copyWith(
                    color: AppColors.iconGrey,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusSection(BuildContext context) {
    final locale = AppLocalizations.of(context)!;
    return Padding(
      padding: EdgeInsets.all(16.w),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                locale.orderDetails,
                style: AppStyles.font16w700.copyWith(
                  color: AppColors.blackColor,
                ),
              ),
            ],
          ),
          SizedBox(height: 20.h),
          _buildOrderDetailRow(" 3x   كلاسيك تشيز برجر  ", "140 جنية"),
          _buildOrderDetailRow(locale.subtotal, "420 جنية"),
          _buildOrderDetailRow(locale.delivery_fees, "60 جنية"),
          _buildOrderDetailRow(locale.service_fees, "20 جنية"),
          _buildOrderDetailRow(locale.total_order_value, "500 جنية"),
          _buildOrderDetailRow(locale.payment_method, "cash"),
          _buildOrderDetailRow(locale.delivery_time, "60 min"),
          30.verticalSpace,
          GestureDetector(
            child: Container(
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: AppColors.blackColor.withOpacity(0.2),
                    blurRadius: 4,
                  ),
                ],
                color: AppColors.whiteColor,
                borderRadius: BorderRadius.circular(17.r),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 24.w),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SvgPicture.asset(
                      Assets.supportt,
                      height: 20.h,
                      width: 20.w,
                      color: AppColors.iconGrey,
                    ),
                    10.horizontalSpace,
                    Text(
                      locale.getHelp,
                      style: AppStyles.font16w700
                          .copyWith(color: AppColors.iconGrey),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderDetailRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 2.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppStyles.font16w700.copyWith(color: AppColors.iconGrey),
          ),
          Text(
            value,
            overflow: TextOverflow.ellipsis,
            maxLines: 2,
            style: AppStyles.font16w700.copyWith(color: AppColors.blackColor),
          ),
        ],
      ),
    );
  }
}
