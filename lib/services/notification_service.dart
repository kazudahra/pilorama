import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  NotificationService._internal();
  static final NotificationService instance = NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  int _idCounter = 0;
  static const int _trialWarningId = 999001;

  Future<void> init() async {
    // 1. Android sozlamasi
    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // 2. Linux sozlamasi (Linux platformasi uchun shart!)
    const linuxSettings = LinuxInitializationSettings(
      defaultActionName: 'Open notification',
    );

    // 3. Umumiy sozlamalar yig'indisi
    const settings = InitializationSettings(
      android: androidSettings,
      linux: linuxSettings,
    );

    // Initializatsiya qilish
    await _plugin.initialize(settings);

    // Android 13+ da bildirishnoma ko'rsatish uchun ruxsat so'rash
    final androidImpl = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await androidImpl?.requestNotificationsPermission();

    tz_data.initializeTimeZones();
  }

  Future<void> show(String title, String body) async {
    const androidDetails = AndroidNotificationDetails(
      'parket_boshqaruv_channel',
      'Plaramma Boshqaruvi bildirishnomalari',
      channelDescription: 'Zakazlar va omborga oid bildirishnomalar',
      importance: Importance.high,
      priority: Priority.high,
    );
    const linuxDetails = LinuxNotificationDetails();

    const details = NotificationDetails(
      android: androidDetails,
      linux: linuxDetails,
    );
    
    _idCounter++;

    await _plugin.show(
      _idCounter,
      title,
      body,
      details,
    );
  }

  /// Sinov muddati tugashidan 1 kun oldin bildirishnoma rejalashtiradi.
  Future<void> scheduleTrialWarning(
      DateTime trialEnd, String title, String body) async {
    await _plugin.cancel(_trialWarningId);

    final warningTime = trialEnd.subtract(const Duration(days: 1));
    if (warningTime.isBefore(DateTime.now())) return;

    const androidDetails = AndroidNotificationDetails(
      'parket_boshqaruv_trial_channel',
      'Sinov muddati bildirishnomalari',
      channelDescription: "Sinov muddati tugashi haqida ogohlantirish",
      importance: Importance.high,
      priority: Priority.high,
    );
    const linuxDetails = LinuxNotificationDetails();

    const details = NotificationDetails(
      android: androidDetails,
      linux: linuxDetails,
    );

    await _plugin.zonedSchedule(
      _trialWarningId,
      title,
      body,
      tz.TZDateTime.from(warningTime, tz.local),
      details,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }
}