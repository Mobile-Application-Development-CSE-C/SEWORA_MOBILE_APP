import 'package:shared_preferences/shared_preferences.dart';
import '../models/sewora_message.dart';

/// Persists received messages locally using SharedPreferences so they survive restarts.
class MessageStorageService {
  static const String _storageKey = 'sewora_exp7_messages_v1';

  Future<List<SeworaMessage>> loadMessages() async {
    final prefs = await SharedPreferences.getInstance();
    final rawList = prefs.getStringList(_storageKey);
    if (rawList == null || rawList.isEmpty) {
      final examples = SeworaMessage.initialExamples();
      await saveMessages(examples);
      return examples;
    }
    return rawList.map(SeworaMessage.fromJson).toList()
      ..sort((a, b) => b.receivedAt.compareTo(a.receivedAt));
  }

  Future<void> saveMessages(List<SeworaMessage> messages) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = messages.map((m) => m.toJson()).toList();
    await prefs.setStringList(_storageKey, encoded);
  }

  Future<List<SeworaMessage>> addMessage(SeworaMessage message) async {
    final current = await loadMessages();
    final updated = [message, ...current.where((m) => m.id != message.id)];
    await saveMessages(updated);
    return updated;
  }

  Future<List<SeworaMessage>> toggleRead(String id, bool isRead) async {
    final current = await loadMessages();
    final updated = current
        .map((m) => m.id == id ? m.copyWith(isRead: isRead) : m)
        .toList();
    await saveMessages(updated);
    return updated;
  }
}
