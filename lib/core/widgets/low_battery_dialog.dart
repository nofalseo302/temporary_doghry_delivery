import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lottie/lottie.dart';

class LowBatteryDialog extends StatelessWidget {
  final int batteryLevel;

  const LowBatteryDialog({
    super.key,
    required this.batteryLevel,
  });

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final title = isRtl ? 'انخفاض مستوى البطارية' : 'Low Battery';
    final description = isRtl
        ? 'شحن جهازك أقل من 10% (الحالي: $batteryLevel%). وصل جهازك بالشاحن أو انتظر حتى يزيد عن 10% لاستمرار الاستخدام.'
        : 'Your battery is below 10% (current: $batteryLevel%). Please plug in the charger or wait until it exceeds 10% to keep using the app.';
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Container(
        padding: EdgeInsets.all(24.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Lottie.asset(
              'assets/lotti_files/BatteryCharge.json',
              width: 150.w,
              height: 150.h,
              fit: BoxFit.contain,
            ),
            SizedBox(height: 16.h),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                fontFamily: 'DIN Next',
                color: Colors.red.shade700,
              ),
            ),
            SizedBox(height: 12.h),
            Text(
              description,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14.sp,
                fontFamily: 'DIN Next',
                color: Colors.grey.shade600,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

