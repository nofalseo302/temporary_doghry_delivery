import 'package:delivery/features/drawer/my_account/screens/language/cubit/language_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../Utils/app_colors.dart';

class CardSkeletonizer extends StatelessWidget {
  final int itemCount;
  const CardSkeletonizer({
    super.key,
    required this.itemCount,
  });

  @override
  Widget build(BuildContext context) {
    final lang = LanguageCubit().getCurrentLanguage();
    final bool isRTL = lang == 'ar'? true : false;
    return Directionality(
      textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0),
        child: Skeletonizer(
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: itemCount,
            separatorBuilder: (_, __) => 16.verticalSpace,
            itemBuilder: (context, index) {
              return Container(
                padding: EdgeInsets.all(20.r),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 50.w,
                      height: 50.h,
                      decoration: BoxDecoration(
                        color: AppColors.grey.withOpacity(0.2),
                        shape: BoxShape.circle
                      ),
                    ),
                    12.horizontalSpace,
                    Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Container(
                              width: 80.w,
                              height: 12.h,
                              color: AppColors.grey.withOpacity(0.3),
                            ),
                            4.horizontalSpace,
                            Container(
                              width: 130.w,
                              height: 12.h,
                              color: AppColors.grey.withOpacity(0.15),
                            ),
                          ],
                        ),
                        4.verticalSpace,
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Container(
                              width: 40.w,
                              height: 12.h,
                              color: AppColors.grey.withOpacity(0.3),
                            ),
                            4.horizontalSpace,
                            Container(
                              width: 30.w,
                              height: 12.h,
                              color: AppColors.grey.withOpacity(0.15),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );

  }
}