import 'package:delivery/core/MainWidgets/AppBar/custom_app_bar.dart';
import 'package:delivery/core/utils/app_colors.dart';
import 'package:delivery/core/utils/app_styles.dart';
import 'package:delivery/features/drawer/info_screens/logic/cubit/info_screens_cubit.dart';
import 'package:delivery/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/utils/skeleton_loaders.dart';

class TermsAndConditionScreenUI extends StatelessWidget {
  const TermsAndConditionScreenUI({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<InfoScreensCubit>().getPrivacyOrTerms(type: 'terms');
    });
    return Scaffold(
      backgroundColor: AppColors.whiteColor,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(70),
        child: CustomAppBar(
          title: locale.termsAndConditions,
        ),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            height: 8.h,
            color: AppColors.lightGray,
          ),
          Expanded(
            child: BlocBuilder<InfoScreensCubit, InfoScreensState>(
              builder: (context, state) {
                if (state is GetPoliciesAndTermsLoading) {
                  return SkeletonLoaders.policies(count: 10);
                }

                if (state is GetPoliciesAndTermsFailure) {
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
                            context
                                .read<InfoScreensCubit>()
                                .getPrivacyOrTerms(type: 'terms');
                          },
                          child: Text(locale.retry),
                        ),
                      ],
                    ),
                  );
                }
                if (state is GetPoliciesAndTermsSuccess) {
                  final items = state.content;
                  return Column(
                    children: [
                      Expanded(
                        child: RefreshIndicator(
                          onRefresh: () async {
                            context
                                .read<InfoScreensCubit>()
                                .getPrivacyOrTerms(type: 'terms');
                          },
                          child: ListView.builder(
                            padding: const EdgeInsets.all(20),
                            itemCount: items.length,
                            itemBuilder: (context, index) {
                              final item = items[index];

                              return Padding(
                                padding: const EdgeInsets.only(bottom: 20),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.title,
                                      style: AppStyles.font18w600,
                                    ),
                                    15.verticalSpace,
                                    Text(
                                      item.description,
                                      style: AppStyles.font16w600.copyWith(
                                        color: AppColors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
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
