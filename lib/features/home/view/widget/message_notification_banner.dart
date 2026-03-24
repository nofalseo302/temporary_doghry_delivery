import 'package:flutter/material.dart';
import 'package:delivery/core/utils/app_colors.dart';
import 'package:delivery/routes/app_routes.dart';
import 'package:go_router/go_router.dart';
import 'package:delivery/l10n/app_localizations.dart';

class MessageNotificationBanner {
  static void show({
    required BuildContext context,
    required Map<String, dynamic> data,
    required String senderName,
    String? senderAvatar,
    String? senderPhone,
    VoidCallback? onDismissed,
    VoidCallback? onOpened,
  }) {
    if (!Navigator.of(context).mounted) return;

    final isMe = data['isMe'] == true;
    if (isMe) return;

    final locale = AppLocalizations.of(context);
    final messageText = data['message']?.toString() ?? locale.newMessage;
    final tripId = data['tripId']?.toString() ?? '';
    final chatRoomId = data['chatRoomId']?.toString() ?? '';
    final messageType = data['messageType']?.toString() ?? 'text';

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
              onDismissed?.call();
            },
            child: Text(
              locale.close,
              style: const TextStyle(color: Colors.white),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              messenger.hideCurrentMaterialBanner();
              onOpened?.call();
              await context.push(
                Routes.chat,
                extra: {
                  'tripId': tripId,
                  'chatRoomId': chatRoomId,
                  'customerName': senderName,
                  'customerImage': senderAvatar,
                  'phone': senderPhone,
                },
              );

              onDismissed?.call();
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

    // Auto-hide after 5 seconds
    Future.delayed(const Duration(seconds: 5), () {
      if (Navigator.of(context).mounted) {
        ScaffoldMessenger.of(context).hideCurrentMaterialBanner();
      }
    });
  }

  /// Hide any currently showing material banner
  static void hide(BuildContext context) {
    if (!Navigator.of(context).mounted) return;
    ScaffoldMessenger.of(context).hideCurrentMaterialBanner();
  }
}
