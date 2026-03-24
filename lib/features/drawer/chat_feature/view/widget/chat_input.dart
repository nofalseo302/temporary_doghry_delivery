// ignore_for_file: prefer_const_constructors

import 'dart:io';
import 'dart:async';
import 'package:delivery/core/MainWidgets/dialogs/toast_dialogs.dart';
import 'package:delivery/core/socket/socket_manager.dart';
import 'package:delivery/core/socket/socket_config.dart';
import 'package:delivery/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import 'package:delivery/core/utils/assets.dart';
import 'package:delivery/core/utils/app_colors.dart';
import 'package:delivery/core/utils/app_styles.dart';
import '../../logic/cubit/chat_cubit.dart';
import 'chat_input_cubit/chat_input_cubit.dart';

class ConversationInput extends StatelessWidget {
  final String tripId;
  final String? chatRoomId;
  final ScrollController? scrollController;

  const ConversationInput({
    super.key,
    required this.tripId,
    this.chatRoomId,
    this.scrollController,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ChatInputCubit(),
      child: _ConversationInputWidget(
        tripId: tripId,
        chatRoomId: chatRoomId,
        scrollController: scrollController,
      ),
    );
  }
}

class _ConversationInputWidget extends StatefulWidget {
  final String tripId;
  final String? chatRoomId;
  final ScrollController? scrollController;

  const _ConversationInputWidget({
    required this.tripId,
    this.chatRoomId,
    this.scrollController,
  });

  @override
  State<_ConversationInputWidget> createState() => _ConversationInputState();
}

class _ConversationInputState extends State<_ConversationInputWidget> {
  final TextEditingController _messageController = TextEditingController();
  final ValueNotifier<String> _messageNotifier = ValueNotifier<String>('');
  final ImagePicker _picker = ImagePicker();
  final AudioRecorder _audioRecorder = AudioRecorder();
  final _socketManager = SocketManager();

  @override
  void initState() {
    super.initState();
    _messageController.addListener(() {
      _messageNotifier.value = _messageController.text;
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _messageNotifier.dispose();
    _audioRecorder.dispose();
    super.dispose();
  }

  // Show image source selection bottom sheet
  void _showImageSourceBottomSheet() {
    final locale = AppLocalizations.of(context);
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (context) => Container(
        padding: EdgeInsets.all(20.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: AppColors.grey.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
            SizedBox(height: 20.h),
            Text(
              locale.selectImageSource,
              style: AppStyles.font16w500,
            ),
            SizedBox(height: 20.h),
            ListTile(
              leading: Container(
                padding: EdgeInsets.all(10.sp),
                decoration: BoxDecoration(
                  color: AppColors.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Icon(
                  Icons.camera_alt,
                  color: AppColors.primaryColor,
                ),
              ),
              title: Text(locale.camera, style: AppStyles.font14w600),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            SizedBox(height: 10.h),
            ListTile(
              leading: Container(
                padding: EdgeInsets.all(10.sp),
                decoration: BoxDecoration(
                  color: AppColors.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Icon(
                  Icons.photo_library,
                  color: AppColors.primaryColor,
                ),
              ),
              title: Text(locale.gallery, style: AppStyles.font14w600),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
            SizedBox(height: 10.h),
          ],
        ),
      ),
    );
  }

  // Pick image from camera or gallery and send immediately
  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        imageQuality: 70,
      );

      if (image != null) {
        _sendImage(File(image.path));
      }
    } catch (e) {
      if (!mounted) return;
      Dialogs.showFailedToast(
          message: AppLocalizations.of(context).fail_to_select_image);
    }
  }

  // Send image
  Future<void> _sendImage(File imageFile) async {
    if (!mounted) return;

    // Add message optimistically with pending status (using local file path)
    context.read<ChatCubit>().addOutgoingImageMessage(imageFile.path);

    context.read<ChatInputCubit>().setIsSending(true);

    final success = await context.read<ChatCubit>().sendFile(
          tripId: widget.tripId,
          selectedFile: imageFile,
          isImage: true,
        );

    if (!mounted) return;

    context.read<ChatInputCubit>().setIsSending(false);

    if (!success) {
      Dialogs.showFailedToast(
          message: AppLocalizations.of(context).fail_to_send_message);
    }
  }

  // Start voice recording
  Future<void> _startRecording() async {
    try {
      if (await _audioRecorder.hasPermission()) {
        final Directory tempDir = await getTemporaryDirectory();
        final String filePath =
            '${tempDir.path}/voice_${DateTime.now().millisecondsSinceEpoch}.m4a';

        await _audioRecorder.start(
          RecordConfig(
            encoder: AudioEncoder.aacLc,
            bitRate: 128000,
            sampleRate: 44100,
          ),
          path: filePath,
        );

        if (!mounted) return;

        final inputCubit = context.read<ChatInputCubit>();
        inputCubit.setIsRecording(true);

        inputCubit.startRecordTimer((duration) {
          if (duration >= 60) {
            _stopRecording();
          }
        });
      } else {
        if (mounted) {
          Dialogs.showFailedToast(
              message: AppLocalizations.of(context).allow_microphone_access);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('فشل بدء التسجيل: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // Stop recording and send
  Future<void> _stopRecording() async {
    try {
      final String? path = await _audioRecorder.stop();
      context.read<ChatInputCubit>().stopRecordTimer();

      if (!mounted) return;

      final inputCubit = context.read<ChatInputCubit>();
      inputCubit.setIsRecording(false);
      inputCubit.updateRecordDuration(0);

      if (path != null && path.isNotEmpty) {
        _sendVoiceMessage(File(path));
      }
    } catch (e) {
      context.read<ChatInputCubit>().stopRecordTimer();
      if (mounted) {
        final inputCubit = context.read<ChatInputCubit>();
        inputCubit.setIsRecording(false);
        inputCubit.updateRecordDuration(0);
      }
    }
  }

  // Cancel recording
  Future<void> _cancelRecording() async {
    await _audioRecorder.stop();
    context.read<ChatInputCubit>().stopRecordTimer();

    if (!mounted) return;

    final inputCubit = context.read<ChatInputCubit>();
    inputCubit.setIsRecording(false);
    inputCubit.updateRecordDuration(0);
  }

  // Send voice message
  Future<void> _sendVoiceMessage(File voiceFile) async {
    if (!mounted) return;

    // Add message optimistically with pending status (using local file path)
    context.read<ChatCubit>().addOutgoingVoiceMessage(voiceFile.path);

    context.read<ChatInputCubit>().setIsSending(true);

    final success = await context.read<ChatCubit>().sendFile(
          tripId: widget.tripId,
          selectedFile: voiceFile,
          isImage: false,
        );

    if (!mounted) return;

    context.read<ChatInputCubit>().setIsSending(false);

    if (!success) {
      Dialogs.showFailedToast(
          message: AppLocalizations.of(context).fail_to_send_message);
    }
  }

  // Format recording duration
  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  // Send text message via Socket
  void _sendTextMessage() {
    if (_messageController.text.trim().isEmpty) return;

    final message = _messageController.text.trim();

    if (_socketManager.isConnected) {
      // Add message optimistically with pending status
      context.read<ChatCubit>().addOutgoingMessage(message);

      _socketManager.ensureJoinedRoom(widget.tripId);
      _socketManager.emit(SocketConfig.emitSendMessage, {
        'tripId': widget.tripId,
        if (widget.chatRoomId != null && widget.chatRoomId!.isNotEmpty)
          'chatRoomId': widget.chatRoomId,
        'message': message,
        'messageType': 'text',
      });

      _messageController.clear();

      Future.delayed(const Duration(milliseconds: 300), () {
        if (widget.scrollController != null &&
            widget.scrollController!.hasClients) {
          widget.scrollController!.animateTo(
            widget.scrollController!.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      });
    } else {
      Dialogs.showFailedToast(
          message: AppLocalizations.of(context).noInternetConnection);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ChatInputCubit, ChatInputBaseState>(
      builder: (context, inputState) {
        final isSending = inputState is ChatInputState && inputState.isSending;
        final isRecording =
            inputState is ChatInputState && inputState.isRecording;
        final recordDuration =
            inputState is ChatInputState ? inputState.recordDuration : 0;

        return Container(
          padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 10.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Recording indicator
              if (isRecording)
                Container(
                  padding:
                      EdgeInsets.symmetric(vertical: 10.h, horizontal: 15.w),
                  margin: EdgeInsets.only(bottom: 10.h),
                  decoration: BoxDecoration(
                    color: AppColors.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.mic,
                        color: Colors.red,
                        size: 24.sp,
                      ),
                      SizedBox(width: 10.w),
                      Text(
                        AppLocalizations.of(context).recording,
                        style: AppStyles.font14w600.copyWith(
                          color: AppColors.primaryColor,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 12.w, vertical: 6.h),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                        child: Text(
                          _formatDuration(recordDuration),
                          style: AppStyles.font14w600.copyWith(
                            color: Colors.white,
                          ),
                        ),
                      ),
                      SizedBox(width: 10.w),
                      GestureDetector(
                        onTap: _cancelRecording,
                        child: Icon(
                          Icons.close,
                          color: Colors.red,
                          size: 24.sp,
                        ),
                      ),
                    ],
                  ),
                ),

              Directionality(
                textDirection: TextDirection.ltr,
                child: Row(
                  children: [
                    // Text input
                    if (!isRecording)
                      Expanded(
                        child: Container(
                          margin: EdgeInsets.symmetric(horizontal: 10.w),
                          height: 45.h,
                          child: ValueListenableBuilder<String>(
                            valueListenable: _messageNotifier,
                            builder: (context, text, _) {
                              return TextFormField(
                                controller: _messageController,
                                style: AppStyles.font16w600.copyWith(
                                  color: AppColors.blackColor,
                                ),
                                decoration: InputDecoration(
                                  fillColor: Color(0xffF7F7F9),
                                  filled: true,
                                  border: OutlineInputBorder(
                                    borderSide: BorderSide.none,
                                    borderRadius: BorderRadius.circular(11),
                                  ),
                                  hintText:
                                      AppLocalizations.of(context).message,
                                  hintStyle: Theme.of(context)
                                      .textTheme
                                      .labelSmall!
                                      .copyWith(
                                        color: AppColors.textInputBorderColor,
                                      ),
                                  constraints: BoxConstraints(
                                    maxHeight: 45.h,
                                  ),
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: 10.w,
                                    vertical: 0.h,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    if (!isRecording)
                      GestureDetector(
                        onTap: _showImageSourceBottomSheet,
                        child: SvgPicture.asset(
                          Assets.cameraSvg,
                          color: AppColors.primaryColor,
                          height: 35.sp,
                        ),
                      ),

                    // Cancel recording text (when recording)
                    if (isRecording)
                      Expanded(
                        child: Center(
                          child: Text(
                            AppLocalizations.of(context).dragToCancel,
                            style: AppStyles.font14w600.copyWith(
                              color: AppColors.grey,
                            ),
                          ),
                        ),
                      ),

                    // Send button or mic
                    ValueListenableBuilder<String>(
                      valueListenable: _messageNotifier,
                      builder: (context, text, _) {
                        final hasText = text.trim().isNotEmpty;

                        if (hasText && !isRecording) {
                          return GestureDetector(
                            onTap: _sendTextMessage,
                            child: RotatedBox(
                              quarterTurns: 0,
                              child: SvgPicture.asset(
                                Assets.send,
                                width: 35.sp,
                              ),
                            ),
                          );
                        } else if (isSending)
                          return SizedBox(
                            width: 25.sp,
                            height: 25.sp,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.primaryColor,
                            ),
                          );
                        else if (isRecording)
                          return GestureDetector(
                            onTap: _stopRecording,
                            child: Container(
                              padding: EdgeInsets.all(8.sp),
                              decoration: BoxDecoration(
                                color: AppColors.primaryColor,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.send,
                                color: Colors.white,
                                size: 25.sp,
                              ),
                            ),
                          );
                        else
                          return GestureDetector(
                            onTap: _startRecording,
                            child: SvgPicture.asset(
                              Assets.mic,
                              width: 35.sp,
                              color: AppColors.primaryColor,
                            ),
                          );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
