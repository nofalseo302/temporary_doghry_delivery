import 'dart:io';
import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:delivery/core/utils/app_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/utils/app_colors.dart';
import '../../../../../l10n/app_localizations.dart';
import 'voice_message.dart';

class MessageBuilder extends StatelessWidget {
  const MessageBuilder({
    super.key,
    required this.isMe,
    required this.message,
    required this.messageType,
    this.attach,
    required this.time,
    this.isArabic = false,
    this.isPending = false,
  });

  final bool isMe;
  final String messageType;
  final String message;
  final String? time;
  final String? attach;
  final bool isArabic;
  final bool isPending;

  bool _isLocalFile(String path) {
    return path.startsWith('/') || path.startsWith('file://');
  }

  @override
  Widget build(BuildContext context) {
    final alignment = isMe ? Alignment.centerRight : Alignment.centerLeft;

    // Check message type
    final isVoiceMessage = messageType == 'record' || messageType == 'voice';
    final isImageMessage = messageType == 'image';
    final isTextMessage =
        messageType == 'text' || (!isVoiceMessage && !isImageMessage);
    final locale = AppLocalizations.of(context);
    return Container(
      alignment: alignment,
      margin: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
      child: isVoiceMessage
          ? Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment:
                  isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
              children: [
                SizedBox(
                  height: 50.h,
                  width: 0.65.sw,
                  child: VoiceWidget(
                    isMine: isMe,
                    url: message,
                  ),
                ),
              ],
            )
          : Column(
              crossAxisAlignment:
                  isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    // Display text message
                    if (isTextMessage && message.isNotEmpty)
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 20.w,
                          vertical: 10.h,
                        ),
                        constraints: BoxConstraints(
                          maxWidth: 0.7 * MediaQuery.of(context).size.width,
                        ),
                        decoration: BoxDecoration(
                          color: isMe
                              ? AppColors.main50
                              : AppColors.textDarkGreyColor,
                          border: BoxBorder.all(color: isMe?AppColors.primaryColor:AppColors.textDarkGreyColor,width: 1),
                          borderRadius: BorderRadiusDirectional.only(
                            bottomEnd: Radius.circular(16.r),
                            bottomStart: Radius.circular(16.r),
                            topEnd: isMe
                                ? Radius.circular(0)
                                : const Radius.circular(16),
                            topStart: isMe
                                ? const Radius.circular(16)
                                : const Radius.circular(0),
                          ),
                          // boxShadow: [
                          //   BoxShadow(
                          //     color: AppColors.blackColor.withOpacity(0.25),
                          //     blurRadius: 5.r,
                          //     spreadRadius: -1,
                          //   )
                          // ],
                        ),
                        child: Text(
                          message,
                          style:AppStyles.font14w400.copyWith(
                            color: AppColors.textGrey
                          ),
                        ),
                      ),

                    // Display image message
                    if (isImageMessage && message.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: GestureDetector(
                          onTap: () {
                            showDialog(
                              context: context,
                              builder: (context) => Dialog(
                                backgroundColor: Colors.transparent,
                                insetPadding: EdgeInsets.all(10.w),
                                child: Stack(
                                  children: [
                                    Center(
                                      child: InteractiveViewer(
                                        child: _isLocalFile(message)
                                            ? Image.file(
                                                File(message),
                                                fit: BoxFit.contain,
                                              )
                                            : CachedNetworkImage(
                                                imageUrl: message,
                                                fit: BoxFit.contain,
                                                placeholder: (context, url) =>
                                                    const Center(
                                                  child: CircularProgressIndicator(
                                                    color: AppColors.primaryColor,
                                                  ),
                                                ),
                                                errorWidget: (context, url, error) =>
                                                    const Icon(Icons.error,
                                                        color: Colors.white),
                                              ),
                                      ),
                                    ),
                                    Positioned(
                                      top: 10.h,
                                      right: 10.w,
                                      child: IconButton(
                                        icon: Icon(
                                          Icons.close,
                                          color: Colors.white,
                                          size: 30.sp,
                                        ),
                                        onPressed: () => Navigator.pop(context),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10.r),
                            child: _isLocalFile(message)
                                ? Image.file(
                                    File(message),
                                    height: 0.25.sh,
                                    width: 0.6.sw,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Container(
                                        height: 0.25.sh,
                                        width: 0.6.sw,
                                        decoration: BoxDecoration(
                                          color: Colors.grey[300],
                                          borderRadius: BorderRadius.circular(10.r),
                                        ),
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                              Icons.broken_image,
                                              size: 40.sp,
                                              color: Colors.grey[600],
                                            ),
                                            SizedBox(height: 8.h),
                                            Text(
                                              locale.fail_to_load_image,
                                              style: TextStyle(
                                                color: Colors.grey[600],
                                                fontSize: 12.sp,
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  )
                                : CachedNetworkImage(
                                    imageUrl: message,
                                    height: 0.25.sh,
                                    width: 0.6.sw,
                                    fit: BoxFit.cover,
                                    placeholder: (context, url) => Container(
                                      height: 0.25.sh,
                                      width: 0.6.sw,
                                      color: Colors.grey[300],
                                      child: const Center(
                                        child: CircularProgressIndicator(
                                          color: AppColors.primaryColor,
                                        ),
                                      ),
                                    ),
                                    errorWidget: (context, url, error) {
                                      return Container(
                                        height: 0.25.sh,
                                        width: 0.6.sw,
                                        decoration: BoxDecoration(
                                          color: Colors.grey[300],
                                          borderRadius: BorderRadius.circular(10.r),
                                        ),
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                              Icons.broken_image,
                                              size: 40.sp,
                                              color: Colors.grey[600],
                                            ),
                                            SizedBox(height: 8.h),
                                            Text(
                                              locale.fail_to_load_image,
                                              style: TextStyle(
                                                color: Colors.grey[600],
                                                fontSize: 12.sp,
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                          ),
                        ),
                      ),
                  ],
                ),
                SizedBox(height: 5.h),
                // Show clock icon for pending messages, actual time for sent messages
                if (isPending)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.access_time,
                        size: 12.sp,
                        color: AppColors.textInputBorderColor,
                      ),
                      SizedBox(width: 4.w),
                    ],
                  )
                else if (time != null && time!.isNotEmpty)
                  Text(
                    time ?? '',
                    style: Theme.of(context).textTheme.labelSmall!.copyWith(
                          color: AppColors.textInputBorderColor,
                        ),
                  ),
              ],
            ),
    );
  }
}
