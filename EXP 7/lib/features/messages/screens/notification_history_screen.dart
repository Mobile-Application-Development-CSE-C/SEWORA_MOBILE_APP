import 'package:material_ui/material_ui.dart';
import '../../../core/theme/sewora_colors.dart';
import '../models/sewora_message.dart';
import 'message_details_screen.dart';

/// Displays full persisted notification/message history with unread tracking.
class NotificationHistoryScreen extends StatelessWidget {
  const NotificationHistoryScreen({
    super.key,
    required this.messages,
    required this.onToggleRead,
  });

  final List<SeworaMessage> messages;
  final Future<void> Function(String id, bool isRead) onToggleRead;

  @override
  Widget build(BuildContext context) {
    final unreadCount = messages.where((m) => !m.isRead).length;

    return Scaffold(
      appBar: AppBar(
        title: Text('Notification History ($unreadCount unread)'),
      ),
      body: SafeArea(
        child: messages.isEmpty
            ? const Center(
                child: Text(
                  'No messages yet.',
                  style: TextStyle(color: SeworaColors.textMutedPurple),
                ),
              )
            : ListView.separated(
                padding: const EdgeInsets.all(20),
                itemCount: messages.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final msg = messages[index];
                  return Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      leading: CircleAvatar(
                        backgroundColor: msg.isRead
                            ? SeworaColors.backgroundCream
                            : SeworaColors.primaryCoralPink
                                .withValues(alpha: 0.16),
                        child: Icon(
                          msg.isRead
                              ? Icons.mark_email_read_rounded
                              : Icons.mark_email_unread_rounded,
                          color: msg.isRead
                              ? SeworaColors.textMutedPurple
                              : SeworaColors.primaryCoralPink,
                        ),
                      ),
                      title: Text(
                        '${msg.sender} • ${msg.title}',
                        style: TextStyle(
                          fontWeight:
                              msg.isRead ? FontWeight.w500 : FontWeight.w700,
                          fontSize: 14,
                          color: SeworaColors.textDeepPurple,
                        ),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          msg.body,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: SeworaColors.textMutedPurple,
                          ),
                        ),
                      ),
                      trailing: !msg.isRead
                          ? Container(
                              width: 10,
                              height: 10,
                              decoration: const BoxDecoration(
                                color: SeworaColors.primaryCoralPink,
                                shape: BoxShape.circle,
                              ),
                            )
                          : null,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) => MessageDetailsScreen(
                              message: msg,
                              onToggleRead: onToggleRead,
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
      ),
    );
  }
}
