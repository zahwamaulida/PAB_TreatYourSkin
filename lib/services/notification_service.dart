import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import '../models/user_profile.dart';
import 'db_service.dart';
import 'schedule_service.dart';

class NotificationService {
  static final _plugin = FlutterLocalNotificationsPlugin();

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'jadwal_channel',
      'Pengingat Jadwal',
      channelDescription: 'Pengingat skin cycling dan peringatan bahan aktif',
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(),
  );

  static Future<void> init() async {
    if (kIsWeb) return; // notifikasi lokal tidak tersedia di web

    tzdata.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));

    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(),
    );
    await _plugin.initialize(settings);

    // Android 13+ meminta izin notifikasi
    await _plugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  // Jadwalkan pengingat 14 hari ke depan. Dipanggil ulang tiap jadwal berubah.
  static Future<void> rescheduleAll(UserProfile profile) async {
    if (kIsWeb) return;
    try {
      await _plugin.cancelAll();

      final now = tz.TZDateTime.now(tz.local);
      for (var i = 0; i < 14; i++) {
        final day = now.add(Duration(days: i));
        final when = tz.TZDateTime(tz.local, day.year, day.month, day.day, profile.reminderHour);
        if (!when.isAfter(now)) continue;

        final plan = ScheduleService.planFor(profile, DateTime(day.year, day.month, day.day));
        final avoid = plan.avoid.join(', ');

        await _plugin.zonedSchedule(
          i,
          'TreatYourSkin • ${plan.title}',
          '${plan.description} Hindari: $avoid.',
          when,
          _details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
        );
      }

      // Pengingat kedaluwarsa: H-30, H-7, dan hari H
      var id = 200;
      for (final m in await DbService.getMyProducts()) {
        final e = DateTime.parse(m['expiry'] as String);
        for (final before in [30, 7, 0]) {
          final when = tz.TZDateTime(
              tz.local, e.year, e.month, e.day - before, profile.reminderHour);
          if (!when.isAfter(now)) continue;
          await _plugin.zonedSchedule(
            id++,
            'TreatYourSkin • Cek kedaluwarsa',
            before == 0
                ? '${m['name']} kedaluwarsa hari ini.'
                : '${m['name']} kedaluwarsa $before hari lagi.',
            when,
            _details,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            uiLocalNotificationDateInterpretation:
                UILocalNotificationDateInterpretation.absoluteTime,
          );
        }
      }

      // Pengingat wishlist tiap Minggu pukul 10.00
      final wish = await DbService.getWishlist();
      if (wish.isNotEmpty) {
        var w = tz.TZDateTime(tz.local, now.year, now.month, now.day, 10);
        while (w.weekday != DateTime.sunday || !w.isAfter(now)) {
          w = w.add(const Duration(days: 1));
        }
        await _plugin.zonedSchedule(
          300,
          'TreatYourSkin • Wishlist',
          'Ada ${wish.length} produk di wishlist-mu. Sudah waktunya beli?',
          w,
          _details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
        );
      }
    } catch (_) {
      // Notifikasi bersifat tambahan; kegagalan tidak boleh mengganggu aplikasi.
    }
  }

  // Notifikasi langsung (peringatan bentrok, cuti darurat)
  static Future<void> showNow(int id, String title, String body) async {
    if (kIsWeb) return;
    try {
      await _plugin.show(id, title, body, _details);
    } catch (_) {}
  }

  static Future<void> cancelAll() async {
    if (kIsWeb) return;
    try {
      await _plugin.cancelAll();
    } catch (_) {}
  }
}
