import 'package:material_ui/material_ui.dart';
import '../../../core/theme/sewora_colors.dart';
import '../models/sewora_message.dart';

/// Displays full details of a selected message with mark read/unread control.
class MessageDetailsScreen extends StatefulWidget {
  const MessageDetailsScreen({
    super.key,
    required this.message,
    required this.onToggleRead,
  });

  final SeworaMessage message;
  final Future<void> Function(String id, bool isRead) onToggleRead;

  @override
  State<MessageDetailsScreen> createState() => _MessageDetailsScreenState();
}

class _MessageDetailsScreenState extends State<MessageDetailsScreen> {
  late bool _isRead;

  @override
  void initState() {
    super.initState();
    _isRead = widget.message.isRead;
    if (!_isRead) {
      _isRead = true;
      widget.onToggleRead(widget.message.id, true);
    }
  }

  Future<void> _toggle() async {
    final next = !_isRead;
    setState(() => _isRead = next);
    await widget.onToggleRead(widget.message.id, next);
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.message;
    final formattedTime = m.receivedAt.toLocal().toString().split('.').first;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Message Details'),
        actions: [
          IconButton(
            tooltip: _isRead ? 'Mark as unread' : 'Mark as read',
            onPressed: _toggle,
            icon: Icon(
              _isRead
                  ? Icons.mark_email_unread_rounded
                  : Icons.mark_email_read_rounded,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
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
                          Icons.mail_rounded,
                          color: SeworaColors.white,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              m.sender,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: SeworaColors.textDeepPurple,
                              ),
                            ),
                            Text(
                              formattedTime,
                              style: const TextStyle(
                                fontSize: 12,
                                color: SeworaColors.textMutedPurple,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Chip(
                        label: Text(
                          _isRead ? 'Read' : 'Unread',
                          style: const TextStyle(fontSize: 11.5),
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 28, color: SeworaColors.borderSoft),
                  Text(
                    m.title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: SeworaColors.textDeepPurple,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    m.body,
                    style: const TextStyle(
                      fontSize: 14.5,
                      height: 1.55,
                      color: SeworaColors.textMutedPurple,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Source: ${m.source}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: SeworaColors.textMutedPurple,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
