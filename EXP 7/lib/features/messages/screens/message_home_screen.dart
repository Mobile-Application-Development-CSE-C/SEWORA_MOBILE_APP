import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/theme/sewora_colors.dart';
import '../../../shared/widgets/sewora_logo.dart';
import '../../../shared/widgets/sewora_snackbar.dart';
import '../models/sewora_message.dart';
import '../services/message_storage_service.dart';
import '../services/notification_service.dart';
import '../widgets/in_app_alert_dialog.dart';
import 'message_details_screen.dart';
import 'notification_history_screen.dart';
import 'received_message_screen.dart';

/// Main screen for EXP 7: Message Home Screen with FCM status & message list.
class MessageHomeScreen extends StatefulWidget {
  const MessageHomeScreen({super.key});

  @override
  State<MessageHomeScreen> createState() => _MessageHomeScreenState();
}

class _MessageHomeScreenState extends State<MessageHomeScreen> {
  final MessageStorageService _storage = MessageStorageService();
  final NotificationService _notifications = NotificationService.instance;

  List<SeworaMessage> _messages = const [];
  SeworaMessage? _latestReceived;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final stored = await _storage.loadMessages();
    if (mounted) {
      setState(() {
        _messages = stored;
        _latestReceived = stored.isNotEmpty ? stored.first : null;
        _isLoading = false;
      });
    }

    await _notifications.initialize(
      onForegroundMessage: (msg) async {
        final updated = await _storage.loadMessages();
        if (!mounted) return;
        setState(() {
          _messages = updated;
          _latestReceived = msg;
        });
        await InAppAlertDialog.show(
          context,
          message: msg,
          onViewMessage: () => _openDetails(msg),
        );
      },
      onNotificationTap: (msg) async {
        final updated = await _storage.loadMessages();
        if (!mounted) return;
        setState(() {
          _messages = updated;
          _latestReceived = msg;
        });
        _openDetails(msg);
      },
    );

    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _handleToggleRead(String id, bool isRead) async {
    final updated = await _storage.toggleRead(id, isRead);
    if (!mounted) return;
    setState(() {
      _messages = updated;
    });
  }

  void _openDetails(SeworaMessage message) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => MessageDetailsScreen(
          message: message,
          onToggleRead: _handleToggleRead,
        ),
      ),
    );
  }

  void _openHistory() {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => NotificationHistoryScreen(
          messages: _messages,
          onToggleRead: _handleToggleRead,
        ),
      ),
    );
  }

  void _openLatestReceived() {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => ReceivedMessageScreen(message: _latestReceived),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final unreadCount = _messages.where((m) => !m.isRead).length;

    return Scaffold(
      appBar: AppBar(
        title: const SeworaLogo(iconSize: 32, fontSize: 19),
        actions: [
          IconButton(
            tooltip: 'Notification History',
            onPressed: _openHistory,
            icon: const Icon(Icons.history_rounded),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                children: [
                  // Header Card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: SeworaColors.warmHeroGradient,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: SeworaColors.borderSoft),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                gradient: SeworaColors.brandGradient,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Icon(
                                Icons.notifications_active_rounded,
                                color: SeworaColors.white,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Message Alerts',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      color: SeworaColors.textDeepPurple,
                                    ),
                                  ),
                                  Text(
                                    'EXP 7 • $unreadCount unread message(s)',
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      color: SeworaColors.textMutedPurple,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            const Text(
                              'Notification Status: ',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                                color: SeworaColors.textMutedPurple,
                              ),
                            ),
                            Text(
                              _notifications.notificationStatus,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: _notifications.firebaseReady
                                    ? SeworaColors.successGreen
                                    : SeworaColors.warningAmber,
                              ),
                            ),
                          ],
                        ),
                        if (_notifications.fcmToken != null) ...[
                          const SizedBox(height: 8),
                          OutlinedButton.icon(
                            onPressed: () {
                              Clipboard.setData(
                                ClipboardData(text: _notifications.fcmToken!),
                              );
                              SeworaSnackBar.showSuccess(
                                context,
                                'FCM token copied to clipboard.',
                              );
                            },
                            icon: const Icon(Icons.copy_rounded, size: 16),
                            label: const Text('Copy FCM Token'),
                          ),
                        ],
                      ],
                    ),
                  ),

                  if (_notifications.firebaseError != null) ...[
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: SeworaColors.warningAmber.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color:
                              SeworaColors.warningAmber.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Text(
                        _notifications.firebaseError!,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: SeworaColors.textDeepPurple,
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 18),

                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Recent Messages',
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                            color: SeworaColors.textDeepPurple,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: _openLatestReceived,
                        child: const Text('Latest View'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),

                  ..._messages.map(
                    (msg) => Card(
                      margin: const EdgeInsets.only(bottom: 10),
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
                            msg.sender == 'Tailor'
                                ? Icons.content_cut_rounded
                                : Icons.notifications_rounded,
                            color: msg.isRead
                                ? SeworaColors.textMutedPurple
                                : SeworaColors.primaryCoralPink,
                            size: 20,
                          ),
                        ),
                        title: Text(
                          msg.title,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight:
                                msg.isRead ? FontWeight.w500 : FontWeight.w700,
                            color: SeworaColors.textDeepPurple,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 2),
                            Text(
                              msg.body,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: SeworaColors.textMutedPurple,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${msg.sender} • ${msg.receivedAt.toLocal().toString().split('.').first}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: SeworaColors.textMutedPurple,
                              ),
                            ),
                          ],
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
                        onTap: () => _openDetails(msg),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
