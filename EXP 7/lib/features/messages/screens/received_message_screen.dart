import 'package:material_ui/material_ui.dart';
import '../../../core/theme/sewora_colors.dart';
import '../models/sewora_message.dart';

/// Displays the most recently received message in a dedicated view.
class ReceivedMessageScreen extends StatelessWidget {
  const ReceivedMessageScreen({super.key, this.message});

  final SeworaMessage? message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Received Message')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: message == null
              ? const Center(
                  child: Text(
                    'No live FCM message received yet.',
                    style: TextStyle(color: SeworaColors.textMutedPurple),
                  ),
                )
              : Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'From: ${message!.sender}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: SeworaColors.primaryCoralDark,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          message!.title,
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                            color: SeworaColors.textDeepPurple,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          message!.body,
                          style: const TextStyle(
                            fontSize: 14.5,
                            height: 1.5,
                            color: SeworaColors.textMutedPurple,
                          ),
                        ),
                        const Divider(height: 28, color: SeworaColors.borderSoft),
                        Text(
                          'Received: ${message!.receivedAt.toLocal().toString().split('.').first}',
                          style: const TextStyle(
                            fontSize: 12.5,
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
