import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_native_timezone_updated_gradle/flutter_native_timezone.dart';
import 'package:intl/intl.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../models/game.dart';

class NotificationService {
  NotificationService._internal();

  static final NotificationService instance = NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  final List<Duration> _reminderOffsets = <Duration>[
    const Duration(hours: 1),
    Duration.zero,
  ];
  static const int _dailyDigestNotificationId = 990001;

  Future<void> init() async {
    if (_initialized) {
      return;
    }

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initializationSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _plugin.initialize(initializationSettings);

    await _configureLocalTimeZone();
    await _requestPermissions();

    _initialized = true;
  }

  Future<void> _configureLocalTimeZone() async {
    tz.initializeTimeZones();
    try {
      final String timeZoneName =
          await FlutterNativeTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timeZoneName));
    } catch (_) {
      tz.setLocalLocation(tz.getLocation('UTC'));
    }
  }

  Future<void> _requestPermissions() async {
    final androidImplementation = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await androidImplementation?.requestNotificationsPermission();

    final iosImplementation = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    await iosImplementation?.requestPermissions(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  Future<void> scheduleGameNotifications(List<Game> games) async {
    await init();

    for (final game in games) {
      final DateTime localDateTime = game.date.isUtc
          ? game.date.toLocal()
          : game.date;

      final tz.TZDateTime scheduledDate = tz.TZDateTime.from(
        localDateTime,
        tz.local,
      );

      if (scheduledDate.isBefore(tz.TZDateTime.now(tz.local))) {
        continue;
      }

      final String awayName = game.awayTeam.nickname.isNotEmpty
          ? game.awayTeam.nickname
          : game.awayTeam.name;
      final String homeName = game.homeTeam.nickname.isNotEmpty
          ? game.homeTeam.nickname
          : game.homeTeam.name;

      final androidDetails = AndroidNotificationDetails(
        'game_schedule_channel',
        'Game Schedule',
        channelDescription: 'Reminders for upcoming games',
        importance: Importance.max,
        priority: Priority.high,
        ticker: 'game-time',
      );

      const iosDetails = DarwinNotificationDetails();

      for (int index = 0; index < _reminderOffsets.length; index++) {
        final Duration offset = _reminderOffsets[index];
        final tz.TZDateTime triggerTime = scheduledDate.subtract(offset);

        if (triggerTime.isBefore(tz.TZDateTime.now(tz.local))) {
          continue;
        }

        final int notificationId = game.id * 10 + index;
        final String title = '$awayName @ $homeName';
        final String subtitle = offset == Duration.zero
            ? 'Kickoff at ${DateFormat.jm().format(scheduledDate.toLocal())}'
            : '${DateFormat.jm().format(triggerTime.toLocal())} reminder: Kickoff at ${DateFormat.jm().format(scheduledDate.toLocal())}';

        await _plugin.cancel(notificationId);

        await _plugin.zonedSchedule(
          notificationId,
          title,
          subtitle,
          triggerTime,
          NotificationDetails(android: androidDetails, iOS: iosDetails),
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.wallClockTime,
        );
      }
    }
  }

  Future<void> cancelNotification(int id) async {
    await _plugin.cancel(id);
  }

  Future<void> cancelAllNotifications() async {
    await _plugin.cancelAll();
  }

  Future<void> scheduleDailyDigest({
    TimeOfDay? time,
    String title = 'Daily NFL spotlight',
    String body = 'Catch today’s matchups, standings, and betting edges.',
  }) async {
    await init();

    final scheduledTime = time ?? const TimeOfDay(hour: 9, minute: 0);
    final now = tz.TZDateTime.now(tz.local);
    var nextTrigger = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      scheduledTime.hour,
      scheduledTime.minute,
    );

    if (nextTrigger.isBefore(now)) {
      nextTrigger = nextTrigger.add(const Duration(days: 1));
    }

    final androidDetails = AndroidNotificationDetails(
      'daily_digest_channel',
      'Daily Digest',
      channelDescription: 'Daily reminder to check NFL insights',
      importance: Importance.high,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails();

    await _plugin.cancel(_dailyDigestNotificationId);

    await _plugin.zonedSchedule(
      _dailyDigestNotificationId,
      title,
      body,
      nextTrigger,
      NotificationDetails(android: androidDetails, iOS: iosDetails),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.wallClockTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> cancelDailyDigest() async {
    await init();
    await _plugin.cancel(_dailyDigestNotificationId);
  }
}
