import 'dart:convert';

/// Represents a tailoring or system message received by the SEWORA customer.
class SeworaMessage {
  const SeworaMessage({
    required this.id,
    required this.sender,
    required this.title,
    required this.body,
    required this.receivedAt,
    this.isRead = false,
    this.source = 'FCM',
  });

  final String id;
  final String sender;
  final String title;
  final String body;
  final DateTime receivedAt;
  final bool isRead;
  final String source;

  SeworaMessage copyWith({bool? isRead}) {
    return SeworaMessage(
      id: id,
      sender: sender,
      title: title,
      body: body,
      receivedAt: receivedAt,
      isRead: isRead ?? this.isRead,
      source: source,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'sender': sender,
        'title': title,
        'body': body,
        'receivedAt': receivedAt.toIso8601String(),
        'isRead': isRead,
        'source': source,
      };

  factory SeworaMessage.fromMap(Map<String, dynamic> map) {
    return SeworaMessage(
      id: map['id'] as String? ?? DateTime.now().microsecondsSinceEpoch.toString(),
      sender: map['sender'] as String? ?? 'SEWORA',
      title: map['title'] as String? ?? 'New Message',
      body: map['body'] as String? ?? '',
      receivedAt: DateTime.tryParse(map['receivedAt'] as String? ?? '') ??
          DateTime.now(),
      isRead: map['isRead'] as bool? ?? false,
      source: map['source'] as String? ?? 'FCM',
    );
  }

  String toJson() => jsonEncode(toMap());

  static SeworaMessage fromJson(String source) =>
      SeworaMessage.fromMap(jsonDecode(source) as Map<String, dynamic>);

  /// Meaningful SEWORA tailoring sample messages seeded on first launch.
  static List<SeworaMessage> initialExamples() {
    final now = DateTime.now();
    return [
      SeworaMessage(
        id: 'example-1',
        sender: 'Tailor',
        title: 'Booking Confirmed',
        body: 'Your tailoring booking has been accepted!',
        receivedAt: now.subtract(const Duration(hours: 6)),
        isRead: true,
        source: 'Example',
      ),
      SeworaMessage(
        id: 'example-2',
        sender: 'Tailor',
        title: 'Work Started',
        body: 'Your dress stitching is now in progress.',
        receivedAt: now.subtract(const Duration(hours: 3)),
        isRead: true,
        source: 'Example',
      ),
      SeworaMessage(
        id: 'example-3',
        sender: 'Tailor',
        title: 'Ready for Delivery',
        body: 'Your dress is ready for collection!',
        receivedAt: now.subtract(const Duration(minutes: 45)),
        isRead: false,
        source: 'Example',
      ),
      SeworaMessage(
        id: 'example-4',
        sender: 'SEWORA',
        title: 'Delivery Reminder',
        body: 'Your scheduled delivery date is approaching.',
        receivedAt: now.subtract(const Duration(minutes: 15)),
        isRead: false,
        source: 'Example',
      ),
    ];
  }
}
