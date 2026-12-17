import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const int dailyId = 100;
  static bool _initialized = false;

  static bool get supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static const NotificationDetails _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'rasa_daily',
      'Inspirasi memasak',
      channelDescription: 'Pengingat harian untuk menemukan resep makanan.',
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  static Future<void> initialize() async {
    if (!supported || _initialized) return;

    tzdata.initializeTimeZones();

    final zone = await FlutterTimezone.getLocalTimezone();

    tz.setLocalLocation(tz.getLocation(zone));

    const settings = InitializationSettings(
      android: AndroidInitializationSettings(
        '@mipmap/ic_launcher',
      ),
    );

    await _plugin.initialize(settings);

    _initialized = true;
  }

  static Future<bool> requestPermission() async {
    if (!supported) return false;

    await initialize();

    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    final granted = await android?.requestNotificationsPermission();

    return granted ?? (await android?.areNotificationsEnabled() ?? false);
  }

  static Future<void> scheduleDaily(
    TimeOfDay time,
  ) async {
    if (!supported) {
      throw Exception(
        'Notifikasi tersedia pada Android.',
      );
    }

    if (!await requestPermission()) {
      throw Exception(
        'Izin notifikasi belum diberikan.',
      );
    }

    final now = tz.TZDateTime.now(tz.local);

    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );

    if (!scheduled.isAfter(now)) {
      scheduled = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day + 1,
        time.hour,
        time.minute,
      );
    }

    await _plugin.zonedSchedule(
      dailyId,
      'Sudah punya ide masak hari ini?',
      'Cek bahan di dapur dan temukan resep '
          'yang cocok bersama Rasa!',
      scheduled,
      _details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  static Future<void> cancelDaily() async {
    if (!supported) return;

    await initialize();
    await _plugin.cancel(dailyId);
  }

  static Future<void> testNotification() async {
    if (!await requestPermission()) {
      throw Exception(
        'Notifikasi tidak tersedia atau izin ditolak.',
      );
    }

    await _plugin.show(
      101,
      'Saatnya memasak!',
      'Temukan inspirasi resep favoritmu di Rasa.',
      _details,
    );
  }
}
