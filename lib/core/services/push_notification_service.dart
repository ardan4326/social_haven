import 'dart:convert';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:provider/provider.dart';
import 'package:social_haven/presentation/providers/notification_provider.dart';
import 'package:social_haven/presentation/providers/auth_provider.dart';
import 'package:social_haven/core/navigation.dart';
import 'package:social_haven/firebase_options.dart';

Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

class PushNotificationService {
  static final PushNotificationService _instance = PushNotificationService._internal();
  factory PushNotificationService() => _instance;
  PushNotificationService._internal();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _local = FlutterLocalNotificationsPlugin();

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'carisobat_notifications',
    'Cari Sobat Notifications',
    description: 'Notifications for Cari Sobat',
    importance: Importance.high,
  );

  Future<void> initialize() async {
    try {
      const AndroidInitializationSettings androidSettings =
          AndroidInitializationSettings('ic_launcher');
      final DarwinInitializationSettings iosSettings = DarwinInitializationSettings(
        requestSoundPermission: true,
        requestBadgePermission: true,
        requestAlertPermission: true,
      );

      final settings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      await _local.initialize(settings, onDidReceiveNotificationResponse: (response) {
        _handleNotificationTap(response.payload);
      });

      await _local
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(_channel);

      await _messaging.requestPermission(alert: true, badge: true, sound: true);

      // Foreground messages: show local notification
      FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
        await _showLocalNotification(message);
        await _refreshNotifications();
      });

      // When notification is opened (app in background)
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) async {
        _handleNotificationTap(jsonEncode(message.data));
        await _refreshNotifications();
      });

      // Handle app opened from terminated state
      final initialMessage = await _messaging.getInitialMessage();
      if (initialMessage != null) {
        _handleNotificationTap(jsonEncode(initialMessage.data));
        await _refreshNotifications();
      }
    } catch (_) {
      // Ignore notification errors — app must work without notifications
    }
  }

  Future<void> _showLocalNotification(RemoteMessage message) async {
    final notification = message.notification;
    final data = message.data;
    final title = notification?.title ?? data['title'] ?? 'Cari Sobat';
    final body = notification?.body ?? data['body'] ?? '';

    final androidDetails = AndroidNotificationDetails(
      _channel.id,
      _channel.name,
      channelDescription: _channel.description,
      importance: Importance.max,
      priority: Priority.high,
      ticker: 'ticker',
    );

    final iosDetails = DarwinNotificationDetails();

    final platform = NotificationDetails(android: androidDetails, iOS: iosDetails);

    await _local.show(
      message.hashCode,
      title,
      body,
      platform,
      payload: jsonEncode(data),
    );
  }

  Future<void> _refreshNotifications() async {
    try {
      final ctx = navigatorKey.currentContext;
      if (ctx == null) return;
      final auth = Provider.of<AuthProvider>(ctx, listen: false);
      final notifier = Provider.of<NotificationProvider>(ctx, listen: false);
      final userId = auth.user?.id;
      if (userId != null) {
        await notifier.loadNotifications(userId);
      }
    } catch (_) {}
  }

  void _handleNotificationTap(String? payload) {
    if (payload == null || payload.isEmpty) {
      navigatorKey.currentState?.pushNamed('/main');
      return;
    }

    try {
      final data = jsonDecode(payload) as Map<String, dynamic>;
      final type = data['type'] as String?;
      if (type == 'event' && data['event_id'] != null) {
        final id = int.tryParse(data['event_id'].toString());
        if (id != null) {
          navigatorKey.currentState?.pushNamed('/event-detail', arguments: id);
          return;
        }
      }
      navigatorKey.currentState?.pushNamed('/main');
    } catch (_) {
      navigatorKey.currentState?.pushNamed('/main');
    }
  }
}
