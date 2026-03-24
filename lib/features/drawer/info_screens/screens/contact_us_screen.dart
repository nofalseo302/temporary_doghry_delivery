// ignore_for_file: prefer_const_constructors

import 'package:delivery/core/MainWidgets/MediaUploading/advanced_media_uploader.dart';
import 'package:delivery/core/MainWidgets/dialogs/toast_dialogs.dart';
import 'package:delivery/core/utils/app_colors.dart';
import 'package:delivery/features/drawer/info_screens/logic/cubit/info_screens_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/MainWidgets/AppBar/custom_app_bar.dart';
import '../../../../core/MainWidgets/Button/app_button.dart';
import '../../../../core/MainWidgets/DropDown/custom_drop_down.dart';
import '../../../../core/MainWidgets/textField/text_field_component.dart';
import '../../../../l10n/app_localizations.dart';
class ContactUsScreenUI extends StatelessWidget {
  const ContactUsScreenUI({super.key});



  @override
  Widget build(BuildContext context) {
    final cubit = context.read<InfoScreensCubit>();
    final locale = AppLocalizations.of(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
     cubit.getProblemTypes();
    });
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(70),
        child: CustomAppBar(
          title: locale.communicateWithUs,
        ),
      ),
      body: Form(
          key: cubit.formKey,
          child: Column(children: [
            Container(
              width: double.infinity,
              height: 8.h,
              color: AppColors.lightGray,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding:
                EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// Problem type
                    Text(
                      locale.problemType,
                      style: Theme.of(context).textTheme.labelSmall!.copyWith(
                        color: AppColors.secondaryColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    16.verticalSpace,
                    BlocBuilder<InfoScreensCubit, InfoScreensState>(
                      buildWhen: (previous, current) {
                        return current is SelectProblemType ||
                            current is GetProblemsLoading ||
                            current is GetProblemsSuccess ||
                            current is GetProblemsFailure;
                      },
                      builder: (context, state) {
                        if (state is GetProblemsLoading) {
                          return const Center(
                              child: CircularProgressIndicator());
                        } else if (state is GetProblemsFailure) {
                          return Text(
                            locale.failedToLoadProblemTypes,
                            style: TextStyle(color: Colors.red),
                          );
                        }
                        
                        // Use stored problem types from cubit (available after GetProblemsSuccess)
                        final problemTypes = cubit.problemTypes;
                        if (problemTypes.isEmpty) {
                          return SizedBox(
                            height: 60,
                            child: CustomDropDownFormField(
                              value: cubit.problemTypeId,
                              icon: const Icon(Icons.arrow_downward_rounded),
                              items: const [],
                              onChanged: (value) {},
                            ),
                          );
                        }
                        
                        return SizedBox(
                          height: 60,
                          child: CustomDropDownFormField(
                            value: cubit.problemTypeId,
                            icon: const Icon(Icons.arrow_downward_rounded),
                            items: problemTypes.map((problem) {
                              return DropdownMenuItem<String>(
                                value: problem.id,
                                child: Text(problem.title),
                              );
                            }).toList(),
                            onChanged: (value) {
                              if (value != null) {
                                final problem = problemTypes.firstWhere(
                                  (p) => p.id == value,
                                );
                                cubit.selectProblemType(value, problem.title);
                              }
                            },
                          ),
                        );
                      },
                    ),
                    10.verticalSpace,
                    Text(
                      locale.writeYourProblem,
                      style: Theme.of(context).textTheme.labelSmall!.copyWith(
                        color: AppColors.secondaryColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    16.verticalSpace,
                    TextFieldComponent(
                      controller: cubit.otherProblemController,
                      label: locale.writeYourProblem,
                      hint:  locale.problem,
                      maxLines: 1,
                      borderColor: AppColors.bgGrey,
                    ),
                    16.verticalSpace,
                    Text(
                       locale.problemDescription,
                      style: Theme.of(context).textTheme.labelSmall!.copyWith(
                        color: AppColors.secondaryColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFieldComponent(
                      controller: cubit.descriptionController,
                      hint:  locale.problemDescription,
                      maxLines: 5,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return  locale.thisFieldIsRequired;
                        }
                        return null;
                      },
                      borderColor: AppColors.bgGrey,
                    ),

                    const SizedBox(height: 16),

                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text:  locale.attachFile,
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall!
                                .copyWith(
                              color: AppColors.blackColor,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          TextSpan(
                            text: ' (${ locale.optional}) ',
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall!
                                .copyWith(
                              color: AppColors.grey.withOpacity(0.6),
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    AdvancedMediaUploader(
                      isProfile: false,
                      allowMultipleSelection: false,
                      onFileSelected: (value){
                        cubit.selectImage(value!);
                      },
                      maxFileSizeMB: 3.0,
                      allowedExtensions: const ['jpg', 'jpeg', 'png'],
                      existingImageUrls: const [],
                    ),

                    SizedBox(height: 20.h),

                    Container(
                        color: AppColors.whiteColor,
                        child:
                        BlocListener<InfoScreensCubit, InfoScreensState>(
                          listener: (context, state) {
                            if (state is ContactUsFailure) {
                              Dialogs.showFailedToast(message: state.message);
                            } else if (state is ContactUsSuccess) {
                              Dialogs.showSuccessToast(
                                  message: state.message);
                              Navigator.of(context).pop();
                            }
                          },
                          child:
                          BlocBuilder<InfoScreensCubit, InfoScreensState>(
                            builder: (context, state) {
                              if (state is ContactUsLoading) {
                                return const Center(
                                    child: CircularProgressIndicator());
                              }
                              return AppButton.build(
                                type: AppButtonType.filled,
                                backgroundColor: AppColors.primaryColor,
                                textColor: AppColors.white500,
                                text:  locale.send,
                                onPressed: () {
                                  if (cubit.formKey.currentState!.validate()) {
                                    if (cubit.problemTypeId == null) {
                                      Dialogs.showFailedToast(
                                          message:
                                           locale.pleaseSelectProblemType);
                                      return;
                                    }
                                    if (cubit.problemName == 'Other' &&
                                        (cubit.otherProblemController
                                            .text.isEmpty)) {
                                      Dialogs.showFailedToast(
                                          message:
                                           locale.pleaseWriteYourProblem);
                                      return;
                                    }
                                    context
                                        .read<InfoScreensCubit>()
                                        .contactUs(
                                      another: cubit.otherProblemController.text,
                                      problemTypeId: cubit.problemTypeId ?? '',
                                      problemDescription: cubit.descriptionController.text,
                                      attachment: cubit.attachment,
                                    );
                                  }
                                },
                              );
                            },
                          ),
                        )),
                  ],
                ),
              ),
            )
          ])),
    );
  }
}
