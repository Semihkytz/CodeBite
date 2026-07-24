import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'storage_service.dart';

/// Günlük streak hatırlatıcısı ve genel bildirim yöneticisi.
///
/// Kullanım:
///   final ns = NotificationService(storage);
///   await ns.initialize();
///   await ns.scheduleDailyStreakReminder(); // Her gün 20:00
///   await ns.cancelStreakReminder();        // İptal etmek için
class NotificationService {
  static const int _streakReminderId = 1;
  static const String _channelId = 'codebite_streak';
  static const String _channelName = 'Streak Hatırlatıcısı';
  static const String _channelDesc =
      'Günlük streak serisini kırmaman için hatırlatıcılar.';

  final StorageService storage;
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  NotificationService(this.storage);

  // ─── Initialization ──────────────────────────────────────────────────────

  Future<void> initialize() async {
    if (_initialized) return;

    // Timezone verilerini yükle
    tz.initializeTimeZones();

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false, // İzin sonradan istenir
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    await _plugin.initialize(
      const InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      ),
    );

    _initialized = true;
  }

  // ─── İzin İsteme ─────────────────────────────────────────────────────────

  /// iOS ve Android 13+ için bildirim izni ister.
  /// Dönen değer: kullanıcı izin verdi mi?
  Future<bool> requestPermission() async {
    // iOS
    final iosResult = await _plugin
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(alert: true, badge: true, sound: true);

    // Android 13+ (API 33+)
    final androidResult = await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    return (iosResult ?? false) || (androidResult ?? false);
  }

  // ─── Streak Hatırlatıcısı ─────────────────────────────────────────────────

  /// Her gün [hour]:[minute]'da streak hatırlatıcısı planlar.
  /// Varsayılan: 20:00 (akşam 8)
  Future<void> scheduleDailyStreakReminder({
    int hour = 20,
    int minute = 0,
  }) async {
    if (!storage.soundEnabled) return;
    if (!_initialized) await initialize();

    await _plugin.cancel(_streakReminderId);

    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    // Eğer bugünkü saat geçtiyse yarın için planla
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    const androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDesc,
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      styleInformation: BigTextStyleInformation(''),
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    await _plugin.zonedSchedule(
      _streakReminderId,
      '🔥 Streakini Koru!',
      _reminderBody(),
      scheduledDate,
      const NotificationDetails(android: androidDetails, iOS: iosDetails),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time, // Her gün tekrar et
    );

    debugPrint('[NotificationService] Streak reminder set for $hour:$minute');
  }

  /// Streak hatırlatıcısını iptal eder.
  Future<void> cancelStreakReminder() async {
    await _plugin.cancel(_streakReminderId);
  }

  /// Tüm bildirimleri iptal eder.
  Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }

  // ─── Anlık Test Bildirimi ─────────────────────────────────────────────────

  /// Bildirimin çalıştığını test etmek için hemen bir bildirim gönderir.
  Future<void> showTestNotification() async {
    if (!_initialized) await initialize();

    const androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDesc,
      importance: Importance.max,
      priority: Priority.max,
    );

    await _plugin.show(
      999,
      '✅ Bildirimler Aktif!',
      'CodeBite streak hatırlatıcıları çalışıyor.',
      const NotificationDetails(
        android: androidDetails,
        iOS: DarwinNotificationDetails(),
      ),
    );
  }

  // ─── Helpers ─────────────────────────────────────────────────────────────

  String get defaultReminderTime => '20:00';

  String _reminderBody() {
    final streak = storage.loadUserStats().streak;
    if (streak == 0) {
      return 'Bugün henüz ders yapmadın. Serisine başla! 🚀';
    }
    if (streak == 1) {
      return '1 günlük seriniz var. Devam et! 💪';
    }
    return '$streak günlük seriniz var! Bugün de devam et 🔥';
  }
}
