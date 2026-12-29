import 'package:material_ui/material_ui.dart';
import '../../../core/theme/sewora_colors.dart';
import '../models/sewora_message.dart';

/// Foreground in-app alert dialog shown automatically when a message arrives.
class InAppAlertDialog extends StatelessWidget {
  const InAppAlertDialog({
    super.key,
    required this.message,
    required this.onViewMessage,
  });

  final SeworaMessage message;
  final VoidCallback onViewMessage;

  static Future<void> show(
    BuildContext context, {
    required SeworaMessage message,
    required VoidCallback onViewMessage,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) => InAppAlertDialog(
        message: message,
        onViewMessage: onViewMessage,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: SeworaColors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              gradient: SeworaColors.brandGradient,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.notifications_active_rounded,
              color: SeworaColors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'New Message Alert',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: SeworaColors.textDeepPurple,
                  ),
                ),
                Text(
                  'From: ${message.sender}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: SeworaColors.primaryCoralDark,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            message.title,
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: SeworaColors.textDeepPurple,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            message.body,
            style: const TextStyle(
              fontSize: 13.5,
              height: 1.45,
              color: SeworaColors.textMutedPurple,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Dismiss'),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.of(context).pop();
            onViewMessage();
          },
          child: const Text('View Message'),
        ),
      ],
    );
  }
}
