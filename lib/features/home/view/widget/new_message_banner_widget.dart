import 'package:flutter/material.dart';
import 'package:delivery/core/utils/app_colors.dart';
import 'package:delivery/routes/app_routes.dart';
import 'package:go_router/go_router.dart';
import 'package:delivery/l10n/app_localizations.dart';

class NewMessageBannerWidget {
  final BuildContext context;
  final Function(bool) onChatOpenChanged;

  NewMessageBannerWidget({
    required this.context,
    required this.onChatOpenChanged,
  });

  void showNewMessageNotification({
    required String senderName,
    required String messageText,
    required String messageType,
    required String tripId,
    required String chatRoomId,
    required String customerAvatar,
    required String customerPhone,
  }) {
    if (!Navigator.of(context).mounted) return;

    final locale = AppLocalizations.of(context);
    String messagePreview;
    IconData messageIcon;

    switch (messageType) {
      case 'image':
        messagePreview = locale.image;
        messageIcon = Icons.image;
        break;
      case 'record':
        messagePreview = locale.voiceMessage;
        messageIcon = Icons.mic;
        break;
      default:
        messagePreview = messageText.length > 50
            ? '${messageText.substring(0, 50)}...'
            : messageText;
        messageIcon = Icons.message;
    }

    final messenger = ScaffoldMessenger.of(context);
    messenger.showMaterialBanner(
      MaterialBanner(
        padding: const EdgeInsets.all(16),
        backgroundColor: AppColors.primaryColor,
        leading: CircleAvatar(
          backgroundColor: Colors.white,
          child: Icon(messageIcon, color: AppColors.primaryColor),
        ),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              senderName,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              messagePreview,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              messenger.hideCurrentMaterialBanner();
            },
            child: Text(
              locale.close,
              style: const TextStyle(color: Colors.white),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              messenger.hideCurrentMaterialBanner();
              onChatOpenChanged(true);
              try {
                await context.push(
                  Routes.chat,
                  extra: {
                    'tripId': tripId,
                    'chatRoomId': chatRoomId,
                    'customerName': senderName,
                    'customerImage': customerAvatar,
                    'phone': customerPhone,
                  },
                );
              } catch (e) {
                // Handle error silently
              }
              onChatOpenChanged(false);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.primaryColor,
            ),
            child: Text(locale.view),
          ),
        ],
      ),
    );

    Future.delayed(const Duration(seconds: 5), () {
      if (Navigator.of(context).mounted) {
        try {
          ScaffoldMessenger.of(context).hideCurrentMaterialBanner();
        } catch (e) {
          // Handle error silently
        }
      }
    });
  }
}
