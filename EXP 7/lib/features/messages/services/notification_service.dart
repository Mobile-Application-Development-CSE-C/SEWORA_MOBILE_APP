import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../models/sewora_message.dart';
import 'message_storage_service.dart';

/// Top-level handler for FCM messages received while app is in background/terminated.
@pragma('vm:entry-point')
Future<void> seworaFirebaseBackgroundHandler(RemoteMessage remoteMessage) async {
  try {
    await Firebase.initializeApp();
  } catch (_) {
    // Firebase credentials may not yet be configured in this environment.
  }

  final message = SeworaMessage(
    id: remoteMessage.messageId ??
        DateTime.now().microsecondsSinceEpoch.toString(),
    sender: remoteMessage.data['sender']?.toString() ?? 'SEWORA',
    title: remoteMessage.notification?.title ??
        remoteMessage.data['title']?.toString() ??
        'New Message',
    body: remoteMessage.notification?.body ??
        remoteMessage.data['body']?.toString() ??
        '',
    receivedAt: remoteMessage.sentTime ?? DateTime.now(),
    isRead: false,
    source: 'FCM',
  );

  await MessageStorageService().addMessage(message);
}

/// Manages Firebase Cloud Messaging and local notification display.
class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'sewora_messages_channel',
    'SEWORA Message Alerts',
    description: 'Notifications for tailoring bookings and customer messages.',
    importance: Importance.high,
  );

  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  bool firebaseReady = false;
  String? fcmToken;
  String notificationStatus = 'Initializing...';
  String? firebaseError;

  Future<void> initialize({
    required void Function(SeworaMessage message) onForegroundMessage,
    required void Function(SeworaMessage message) onNotificationTap,
  }) async {
    // 1. Initialize local notifications plugin & Android channel
    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidSettings);
    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (response) {
        if (response.payload != null && response.payload!.isNotEmpty) {
          try {
            onNotificationTap(SeworaMessage.fromJson(response.payload!));
          } catch (_) {}
        }
      },
    );

    final androidPlugin = _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.createNotificationChannel(_channel);
    await androidPlugin?.requestNotificationsPermission();

    // 2. Initialize Firebase Core & FCM (requires real google-services.json)
    try {
      await Firebase.initializeApp();
      firebaseReady = true;
    } catch (e) {
      firebaseReady = false;
      firebaseError =
          'Firebase is not yet configured (missing google-services.json / FirebaseOptions). '
          'Add your Firebase project credentials to enable live push notifications.';
      notificationStatus = 'Firebase Setup Required';
      return;
    }

    FirebaseMessaging.onBackgroundMessage(seworaFirebaseBackgroundHandler);

    final messaging = FirebaseMessaging.instance;
    final settings = await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    notificationStatus = switch (settings.authorizationStatus) {
      AuthorizationStatus.authorized => 'Authorized',
      AuthorizationStatus.provisional => 'Provisional',
      AuthorizationStatus.denied => 'Permission Denied',
      AuthorizationStatus.notDetermined => 'Not Determined',
    };

    try {
      fcmToken = await messaging.getToken();
    } catch (e) {
      firebaseError = 'Unable to fetch FCM token: $e';
    }

    // Foreground messages
    FirebaseMessaging.onMessage.listen((remoteMessage) async {
      final msg = _toSeworaMessage(remoteMessage);
      await MessageStorageService().addMessage(msg);
      await showLocalNotification(msg);
      onForegroundMessage(msg);
    });

    // Notification tapped when app was in background
    FirebaseMessaging.onMessageOpenedApp.listen((remoteMessage) async {
      final msg = _toSeworaMessage(remoteMessage);
      await MessageStorageService().addMessage(msg);
      onNotificationTap(msg);
    });

    // Notification tapped when app was terminated
    final initialMessage = await messaging.getInitialMessage();
    if (initialMessage != null) {
      final msg = _toSeworaMessage(initialMessage);
      await MessageStorageService().addMessage(msg);
      onNotificationTap(msg);
    }
  }

  SeworaMessage _toSeworaMessage(RemoteMessage remoteMessage) {
    return SeworaMessage(
      id: remoteMessage.messageId ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      sender: remoteMessage.data['sender']?.toString() ?? 'SEWORA',
      title: remoteMessage.notification?.title ??
          remoteMessage.data['title']?.toString() ??
          'New SEWORA Message',
      body: remoteMessage.notification?.body ??
          remoteMessage.data['body']?.toString() ??
          '',
      receivedAt: remoteMessage.sentTime ?? DateTime.now(),
      isRead: false,
      source: 'FCM',
    );
  }

  Future<void> showLocalNotification(SeworaMessage message) async {
    const androidDetails = AndroidNotificationDetails(
      'sewora_messages_channel',
      'SEWORA Message Alerts',
      channelDescription:
          'Notifications for tailoring bookings and customer messages.',
      importance: Importance.high,
      priority: Priority.high,
    );
    await _localNotifications.show(
      message.id.hashCode,
      '${message.sender}: ${message.title}',
      message.body,
      const NotificationDetails(android: androidDetails),
      payload: message.toJson(),
    );
  }
}
