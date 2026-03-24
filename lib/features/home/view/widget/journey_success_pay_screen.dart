import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:dotted_line/dotted_line.dart';
import 'package:delivery/core/MainWidgets/AppBar/custom_app_bar.dart';
import 'package:delivery/core/MainWidgets/Button/app_button.dart';
import 'package:delivery/core/utils/app_styles.dart';
import 'package:delivery/features/rate_and_complaint_feature/logic/repo/rating_repo.dart';
import 'package:delivery/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:delivery/core/utils/assets.dart';
import 'package:delivery/core/utils/app_colors.dart';
import 'package:flutter_svg/svg.dart';
import '../../../../core/helpers/hive_helper.dart';
import '../../../rate_and_complaint_feature/logic/cubit/rating_cubit.dart';
import '../../../rate_and_complaint_feature/screens/complaint_sheet_widget.dart';
import '../../../rate_and_complaint_feature/screens/rate_bottom_sheet.dart';
import '../../data/models/trip_ended_model.dart';
import '../../data/models/trip_assigned_model.dart';
import 'title_subtitle_widget.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class JourneySuccessPayScreen extends StatefulWidget {
  final TripEndedModel? tripEndedData;

  const JourneySuccessPayScreen({
    super.key,
    this.tripEndedData,
  });

  @override
  State<JourneySuccessPayScreen> createState() =>
      _JourneySuccessPayScreenState();
}

class _JourneySuccessPayScreenState extends State<JourneySuccessPayScreen> {
  final _commentController = TextEditingController();

  late TripEndedModel _tripData;

  @override
  void initState() {
    super.initState();
    // Use provided trip data or create dummy data as fallback
    if (widget.tripEndedData != null) {
      _tripData = widget.tripEndedData!;
    } else {
      // Fallback dummy data if no data provided
      _tripData = TripEndedModel(
        tripId: '-',
        counterId: 0,
        passenger: PersonInfo(
          id: '-',
          name: '-',
          avatar: '',
          averageRating: 0,
        ),
        driver: PersonInfo(
          id: '-',
          name: '-',
          avatar: '',
          averageRating: 0,
        ),
        pickupLocation: LocationModel(
          lat: 0,
          lng: 0,
          address: '-',
        ),
        stops: [],
        destination: LocationModel(
          lat: 0,
          lng: 0,
          address: '-',
        ),
        isInEgypt: true,
        distance: 10.5,
        time: 15,
        baseFare: 10.0,
        waitingTime: 0,
        waitingTimeFee: 0.0,
        discount: 0.0,
        finalPrice: 50.0,
        date: '',
        paymentMethod: '-',
        diffProfit: 0.0,
        driverProfit: 50.0,
      );
    }
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context);
    final haveTips = false;

    return BlocProvider(
      create: (context) => RatingCubit(RatingRepo()),
      child: Scaffold(
        backgroundColor: AppColors.whiteColor,
        appBar: PreferredSize(
            preferredSize: Size.fromHeight(60.h),
            child: CustomAppBar(
              title: locale.tripEnded,
              hasBackButton: true,
            )),
        body: SingleChildScrollView(
          child: Column(
            children: [
              Container(
                width: double.infinity,
                height: 8.h,
                color: AppColors.lightGray,
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  SizedBox(height: 24.h),
                  _buildSuccessCard(context, locale),
                  SizedBox(height: 24.h),
                  haveTips
                      ? Padding(
                          padding: EdgeInsets.symmetric(horizontal: 20),
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppColors.primaryColor.withOpacity(.1),
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 20.w, vertical: 17.h),
                              child: Row(
                                children: [
                                  SvgPicture.asset(
                                    Assets.bonusIcon,
                                    height: 24.sp,
                                    width: 24.sp,
                                    color: AppColors.primaryColor,
                                  ),
                                  8.horizontalSpace,
                                  Text(
                                    locale.youReceivedTip,
                                    style: AppStyles.font16w500.copyWith(
                                        color: AppColors.primaryColor),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                      : SizedBox.shrink(),
                  100.verticalSpace
                ],
              ),
            ],
          ),
        ),
        bottomSheet: Container(
          color: AppColors.whiteColor,
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
          child: _buildActionButtons(context, locale),
        ),
      ),
    );
  }

  Widget _buildSuccessCard(BuildContext context, AppLocalizations locale) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.lightGray, width: 1),
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: locale.tripID,
                    style:
                        AppStyles.font16w600.copyWith(color: AppColors.black),
                  ),
                  TextSpan(
                    text: '  #${_tripData.counterId}',
                    style: AppStyles.font14w400
                        .copyWith(color: AppColors.black.withOpacity(.5)),
                  ),
                ],
              ),
            ),
            SizedBox(height: 8.h),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: ClipOval(
                child: CachedNetworkImage(
                  imageUrl: _tripData.passenger.avatar.isNotEmpty
                      ? _tripData.passenger.avatar
                      : Assets.networkPlaceHolder,
                  height: 50.sp,
                  width: 50.sp,
                  fit: BoxFit.cover,
                  errorWidget: (context, url, error) {
                    return Image.asset(
                      Assets.profile,
                      height: 50.sp,
                      width: 50.sp,
                      fit: BoxFit.cover,
                    );
                  },
                ),
              ),
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    locale.tripWith,
                    style: AppStyles.font14w400
                        .copyWith(color: AppColors.black.withOpacity(.5)),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    _tripData.passenger.name,
                    style:
                        AppStyles.font16w500.copyWith(color: AppColors.black),
                  ),
                ],
              ),
            ),
            8.h.verticalSpace,
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                height: 60.sp,
                width: 60.sp,
                decoration: BoxDecoration(
                  color: AppColors.primaryColor.withOpacity(.1),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: SvgPicture.asset(
                    Assets.dropLocation,
                    color: AppColors.primaryColor,
                  ),
                ),
              ),
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    locale.dropOffAt,
                    style: AppStyles.font14w400
                        .copyWith(color: AppColors.black.withOpacity(.5)),
                  ),
                  Text(
                    _tripData.destination.address,
                    style:
                        AppStyles.font16w500.copyWith(color: AppColors.black),
                  ),
                ],
              ),
            ),
            SizedBox(height: 16.h),
            _buildDetailsRow(locale),
            SizedBox(height: 25.h),
            dottedLine(),
            16.h.verticalSpace,
            Text(
              locale.paymentInformation,
              style: AppStyles.font20w600.copyWith(color: AppColors.black),
            ),
            16.h.verticalSpace,
            _build_payment_information(
              label: locale.baseFare,
              amount: '${_tripData.baseFare.toStringAsFixed(1)} ${locale.egp}',
            ),
            // if (_tripData.waitingTime > 0)
            _build_payment_information(
              label: locale.waitingTime,
              amount:
                  '${_tripData.waitingTimeFee.toStringAsFixed(1)} ${locale.egp}',
            ),

            _build_payment_information(
              label: locale.discountCharge,
              amount: '${_tripData.discount.toStringAsFixed(1)} ${locale.egp}',
            ),

            16.h.verticalSpace,
            dottedLine(),
            20.h.verticalSpace,
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  locale.total,
                  style: AppStyles.font16w600.copyWith(color: AppColors.black),
                ),
                Text(
                  '${_tripData.finalPrice.toStringAsFixed(1)} ${locale.egp}',
                  style: AppStyles.font16w600
                      .copyWith(color: AppColors.primaryColor),
                ),
              ],
            ),
            if (_tripData.discount != 0 &&
                (_tripData.paymentMethod.toLowerCase() == 'cash' ||
                    _tripData.paymentMethod.toLowerCase() == 'كاش')) ...[
              15.h.verticalSpace,
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    locale.total,
                    style:
                        AppStyles.font16w600.copyWith(color: AppColors.black),
                  ),
                  Text(
                    '${_tripData.finalPrice.toStringAsFixed(1)} ${locale.egp}',
                    style: AppStyles.font16w600
                        .copyWith(color: AppColors.primaryColor),
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'from cash',
                    style:
                        AppStyles.font16w600.copyWith(color: AppColors.black),
                  ),
                  Text(
                    '${_tripData.finalPrice.toStringAsFixed(1)} ${locale.egp}',
                    style: AppStyles.font16w600
                        .copyWith(color: AppColors.primaryColor),
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'will be collected online',
                    style:
                        AppStyles.font16w600.copyWith(color: AppColors.black),
                  ),
                  Text(
                    '${_tripData.diffProfit.toStringAsFixed(1)} ${locale.egp}',
                    style: AppStyles.font16w600
                        .copyWith(color: AppColors.primaryColor),
                  ),
                ],
              ),
            ]
          ],
        ),
      ),
    );
  }

  DottedLine dottedLine() {
    return DottedLine(
      dashColor: AppColors.darkGray,
      dashLength: 6.w,
      dashGapLength: 4.w,
    );
  }

  Padding _build_payment_information({
    required String label,
    required String amount,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppStyles.font13w400
                .copyWith(color: AppColors.black.withOpacity(.5)),
          ),
          Text(
            amount,
            style: AppStyles.font16w600.copyWith(color: AppColors.black),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailsRow(AppLocalizations locale) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: TitleSubtitleWidget(
            tit: locale.distance,
            sub: '${_tripData.distance} ${locale.kilometer}',
          ),
        ),
        Expanded(
          child: TitleSubtitleWidget(
            tit: locale.tripDuration,
            sub: formatDuration(_tripData.time),
          ),
        ),
        Expanded(
          child: TitleSubtitleWidget(
            tit: locale.payementMeathod,
            sub: _tripData.paymentMethod,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context, AppLocalizations locale) {
    return Row(
      children: [
        Expanded(
          child: AppButton.build(
            type: AppButtonType.filled,
            text: locale.recived,
            backgroundColor: AppColors.primaryColor,
            textColor: AppColors.whiteColor,
            onPressed: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (BuildContext context) {
                  return Padding(
                    padding: EdgeInsets.only(
                        bottom: MediaQuery.of(context).viewInsets.bottom),
                    child: RateBottomSheetUI(
                      tripId: _tripData.tripId,
                      isFromOrderDetails: false,
                    ),
                  );
                },
              );
            },
          ),
        ),
        SizedBox(width: 16.w),
        Expanded(
          child: AppButton.build(
              type: AppButtonType.outline,
              text: locale.complain,
              backgroundColor: AppColors.white700,
              textColor: AppColors.redColor,
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (BuildContext context) {
                    return Padding(
                      padding: EdgeInsets.only(
                          bottom: MediaQuery.of(context).viewInsets.bottom),
                      child: ComplaintBottomSheet(
                        tripId: _tripData.tripId,
                      ),
                    );
                  },
                );
              }),
        ),
      ],
    );
  }

  String formatDuration(dynamic minutes) {
    if (minutes == null) return "0:00";
    final int intMinutes = (minutes is String)
        ? int.tryParse(minutes) ?? 0
        : (minutes is int)
            ? minutes
            : 0;
    final h = intMinutes ~/ 60;
    final m = intMinutes % 60;
    return "${h.toString().padLeft(1, '0')}:${m.toString().padLeft(2, '0')}";
  }
}
