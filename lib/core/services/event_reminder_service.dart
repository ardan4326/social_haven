import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;

class EventReminderService {
  static final EventReminderService _instance = EventReminderService._internal();
  factory EventReminderService() => _instance;
  EventReminderService._internal();

  final FlutterLocalNotificationsPlugin _local = FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    tz_data.initializeTimeZones();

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

    await _local.initialize(settings);

    const channel = AndroidNotificationChannel(
      'event_reminders',
      'Pengingat Event',
      description: 'Pengingat untuk event olahraga',
      importance: Importance.high,
    );

    await _local
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }

  Future<void> scheduleEventReminder({
    required int eventId,
    required String eventTitle,
    required DateTime eventDateTime,
  }) async {
    final scheduledTime = eventDateTime.subtract(const Duration(hours: 1));

    if (scheduledTime.isBefore(DateTime.now())) {
      return;
    }

    const androidDetails = AndroidNotificationDetails(
      'event_reminders',
      'Pengingat Event',
      channelDescription: 'Pengingat untuk event olahraga',
      importance: Importance.high,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails();
    const platform = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _local.zonedSchedule(
      eventId,
      'Pengingat Event',
      '$eventTitle akan dimulai dalam 1 jam!',
      tz.TZDateTime.from(scheduledTime, tz.local),
      platform,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<void> cancelReminder(int eventId) async {
    await _local.cancel(eventId);
  }

  Future<void> cancelAllReminders() async {
    await _local.cancelAll();
  }
}
