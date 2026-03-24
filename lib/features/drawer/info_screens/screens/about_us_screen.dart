import 'package:delivery/core/MainWidgets/AppBar/custom_app_bar.dart';
import 'package:delivery/core/utils/app_colors.dart';
import 'package:delivery/core/utils/app_styles.dart';
import 'package:delivery/features/drawer/info_screens/screens/widget/contact_info_card.dart';
import 'package:delivery/features/drawer/info_screens/screens/widget/social_media_card.dart';
import 'package:delivery/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/utils/skeleton_loaders.dart';
import '../logic/cubit/info_screens_cubit.dart';


class AboutUsServicesScreenUI extends StatelessWidget {
  const AboutUsServicesScreenUI({super.key});

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context);

    // Call API on screen load
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<InfoScreensCubit>().getAboutSeda();
    });

    return Scaffold(
      backgroundColor: AppColors.whiteColor,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(70),
        child: CustomAppBar(
          title: locale.aboutUs,
        ),
      ),
      body:
      Column(
        children: [
          Container(
            width: double.infinity,
            height: 8.h,
            color: AppColors.lightGray,
          ),
          Expanded(
            child: BlocBuilder<InfoScreensCubit, InfoScreensState>(
              builder: (context, state) {
                // Loading State
                if (state is GetAboutSedaLoading) {
                  return SkeletonLoaders.aboutSeda(count: 10);
                }

                // Error State
                if (state is GetAboutSedaFailure) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          state.message,
                          style: AppStyles.font16w600.copyWith(color: Colors.red),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 20.h),
                        ElevatedButton(
                          onPressed: () {
                            context.read<InfoScreensCubit>().getAboutSeda();
                          },
                          child:  Text(locale.retry),
                        ),
                      ],
                    ),
                  );
                }

                // Success State
                if (state is GetAboutSedaSuccess) {
                  final aboutData = state.content;
                  return Column(
                    children: [
                     
                      Expanded(
                        child: RefreshIndicator(
                          onRefresh: () async {
                            context.read<InfoScreensCubit>().getAboutSeda();
                          },
                          child: SingleChildScrollView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.all(20.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ...aboutData.items.map((item) => Padding(
                                      padding: EdgeInsets.only(bottom: 20.h),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item.title,
                                            style: AppStyles.font18w600,
                                          ),
                                          SizedBox(height: 10.h),
                                          Text(
                                            item.description,
                                            style: AppStyles.font16w500.copyWith(
                                              color: AppColors.grey,
                                            ),
                                          ),
                                        ],
                                      ),
                                    )),

                                SizedBox(height: 10.h),

                                // Contact Info Card with real data
                                ContactInfoCard(
                                  phoneNumber: aboutData.contactInfo.phone,
                                  email: aboutData.contactInfo.email,
                                  supportLink: aboutData.contactInfo.supportEmail,
                                ),

                                SizedBox(height: 16.h),

                                // Social Media Card with real data
                                SocialMediaCard(
                                  instagram: aboutData.socialMedia.instagram,
                                  facebook: aboutData.socialMedia.facebook,
                                  telegram: aboutData.socialMedia.telegram,
                                  twitter: aboutData.socialMedia.twitter,
                                ),

                                SizedBox(height: 30.h),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                }

                return const SizedBox();
              },
            ),
          ),
        ],
      ),
    );
  }
}
