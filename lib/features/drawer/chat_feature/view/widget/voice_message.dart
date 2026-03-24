import 'package:delivery/core/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'voice_message_cubit/voice_message_cubit.dart';

class VoiceWidget extends StatelessWidget {
  const VoiceWidget({
    super.key,
    required this.url,
    required this.isMine,
  });

  final String url;
  final bool isMine;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => VoiceMessageCubit(url: url),
      child: _VoiceWidgetContent(isMine: isMine),
    );
  }
}

class _VoiceWidgetContent extends StatelessWidget {
  const _VoiceWidgetContent({required this.isMine});

  final bool isMine;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
        decoration: BoxDecoration(
          color: isMine
              ? AppColors.primaryColor.withOpacity(.1)
              : AppColors.text300Color.withOpacity(.1),
          borderRadius: BorderRadius.circular(20.0),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: BlocBuilder<VoiceMessageCubit, VoiceMessageState>(
            builder: (context, state) {
              final cubit = context.read<VoiceMessageCubit>();
              
              return Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  InkWell(
                    onTap: () => cubit.togglePlayer(),
                    child: Icon(
                      state.isPlaying
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                      size: 28,
                      color: isMine
                          ? AppColors.primaryColor
                          : AppColors.text300Color,
                    ),
                  ),
                  Text(
                    state.positionProgress,
                    style: TextStyle(
                      color: isMine
                          ? AppColors.primaryColor
                          : AppColors.text300Color,
                      fontSize: 14.0,
                    ),
                  ),
                  Expanded(
                    child: Slider(
                      activeColor: isMine
                          ? AppColors.primaryColor
                          : AppColors.text300Color,
                      inactiveColor: isMine
                          ? AppColors.primaryColor.withOpacity(.2)
                          : AppColors.text300Color.withOpacity(.2),
                      thumbColor: Colors.white,
                      min: 0,
                      max: state.duration?.inSeconds.toDouble() ?? 0.0,
                      value: state.positionInSeconds.toDouble().clamp(
                        0.0,
                        state.duration?.inSeconds.toDouble() ?? 0.0,
                      ),
                      onChanged: (value) {
                        cubit.seekTo(Duration(seconds: value.toInt()));
                      },
                    ),
                  ),
                  Text(
                    state.durationProgress,
                    style: TextStyle(
                      color: isMine
                          ? AppColors.primaryColor
                          : AppColors.text300Color,
                      fontSize: 14.0,
                    ),
                  ),
                  const SizedBox(width: 5.0),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
