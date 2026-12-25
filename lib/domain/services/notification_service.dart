import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import 'package:earnjoy/data/models/activity.dart';
import 'package:earnjoy/data/models/quest.dart';
import 'package:earnjoy/data/models/reward.dart';
import 'package:earnjoy/data/models/user.dart';

class NotifId {
  NotifId._();

  static const int streakAlert = 1;
  static const int weeklyMotivation = 2;
  static const int inactivityNudge = 3;
  static const int dailyReminder = 4;
  static const int goalProximityBase = 100;
  static const int questDeadlineBase = 200;
}

/// Mesin notifikasi pintar (pure Dart — tanpa import `package:flutter/material.dart`).
class SmartNotificationService {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;
    tz_data.initializeTimeZones();
    _configureLocalTimeZone();

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _plugin.initialize(initSettings);
    _initialized = true;
  }

  /// Menyetel `tz.local` sesuai offset zona waktu perangkat (tidak terkunci UTC).
  void _configureLocalTimeZone() {
    final offsetMs = DateTime.now().timeZoneOffset.inMilliseconds;
    const preferredByOffset = {
      7 * 3600 * 1000: 'Asia/Jakarta',
      8 * 3600 * 1000: 'Asia/Makassar',
      9 * 3600 * 1000: 'Asia/Jayapura',
    };

    final preferred = preferredByOffset[offsetMs];
    if (preferred != null && tz.timeZoneDatabase.locations.containsKey(preferred)) {
      tz.setLocalLocation(tz.getLocation(preferred));
      return;
    }

    for (final entry in tz.timeZoneDatabase.locations.entries) {
      if (entry.value.currentTimeZone.offset == offsetMs) {
        tz.setLocalLocation(entry.value);
        return;
      }
    }
    tz.setLocalLocation(tz.UTC);
  }

  Future<bool> requestPermission() async {
    final androidImpl = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidImpl != null) {
      final granted = await androidImpl.requestNotificationsPermission();
      return granted ?? false;
    }
    final iosImpl = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    if (iosImpl != null) {
      final granted = await iosImpl.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      return granted ?? false;
    }
    return false;
  }

  int getBestReminderHour(User user, List<Activity> recentActivities) {
    if (user.preferredReminderHour >= 0) {
      return _respectQuietHours(user.preferredReminderHour, user);
    }

    final last30 = recentActivities.take(30).toList();
    if (last30.isEmpty) return _respectQuietHours(9, user);

    final Map<int, int> hourCount = {};
    for (final activity in last30) {
      final hour = activity.createdAt.hour;
      hourCount[hour] = (hourCount[hour] ?? 0) + 1;
    }

    int bestHour = 9;
    int bestCount = 0;
    for (final entry in hourCount.entries) {
      if (entry.value > bestCount) {
        bestCount = entry.value;
        bestHour = entry.key;
      }
    }

    return _respectQuietHours(bestHour, user);
  }

  ({int hour, int minute}) bestReminderHourMinute(
    User user,
    List<Activity> recentActivities,
  ) {
    return (hour: getBestReminderHour(user, recentActivities), minute: 0);
  }

  int _respectQuietHours(int hour, User user) {
    final start = user.quietHoursStart;
    final end = user.quietHoursEnd;
    final isQuiet = start <= end
        ? (hour >= start && hour < end)
        : (hour >= start || hour < end);
    return isQuiet ? end : hour;
  }

  Future<void> _safeZonedSchedule({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime scheduledDate,
    required NotificationDetails details,
    DateTimeComponents? matchDateTimeComponents,
  }) async {
    if (!_initialized) return;
    try {
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        scheduledDate,
        details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: matchDateTimeComponents,
      );
    } on PlatformException {
      // Fallback aman untuk Android 14+ ketika izin exact alarm tidak tersedia
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        scheduledDate,
        details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: matchDateTimeComponents,
      );
    }
  }

  Future<void> scheduleStreakAlert(
    int streak,
    User user, {
    required bool hasLoggedToday,
  }) async {
    await _plugin.cancel(NotifId.streakAlert);
    if (!user.notificationsEnabled || streak <= 0) return;

    final now = DateTime.now();
    var alertTime = DateTime(now.year, now.month, now.day, 21, 0);
    if (hasLoggedToday || alertTime.isBefore(now)) {
      alertTime = alertTime.add(const Duration(days: 1));
    }

    await _safeZonedSchedule(
      id: NotifId.streakAlert,
      title: 'Streak Terancam!',
      body:
          'Kamu belum mencatat aktivitas hari ini. Streak $streak harimu menunggu!',
      scheduledDate: tz.TZDateTime.from(alertTime, tz.local),
      details: _channelDetails(
        id: 'streak_channel',
        name: 'Pengingat Streak',
        desc: 'Peringatan agar streak harian tidak putus',
      ),
    );
  }

  Future<void> scheduleQuestDeadlineNotifications(
    List<Quest> quests,
    User user,
  ) async {
    for (var i = 0; i < 20; i++) {
      await _plugin.cancel(NotifId.questDeadlineBase + i);
    }
    if (!user.notificationsEnabled) return;

    final now = DateTime.now();
    int idx = 0;
    for (final quest in quests.where((q) => !q.isCompleted && !q.isClaimed)) {
      final deadline = quest.expiresAt.subtract(const Duration(hours: 1));
      if (deadline.isAfter(now)) {
        await _safeZonedSchedule(
          id: NotifId.questDeadlineBase + idx,
          title: 'Misi Hampir Berakhir',
          body:
              '"${quest.title}" berakhir 1 jam lagi. Raih +${quest.bonusPoints.toInt()} poin bonus!',
          scheduledDate: tz.TZDateTime.from(deadline, tz.local),
          details: _channelDetails(
            id: 'quest_channel',
            name: 'Batas Waktu Misi',
            desc: 'Pengingat misi harian dan mingguan yang hampir berakhir',
          ),
        );
        idx++;
        if (idx >= 20) break;
      }
    }
  }

  Future<void> scheduleGoalProximityNotification(
    List<Reward> rewards,
    double currentPoints,
    User user,
  ) async {
    for (var i = 0; i < 10; i++) {
      await _plugin.cancel(NotifId.goalProximityBase + i);
    }
    if (!user.notificationsEnabled) return;

    final now = DateTime.now();
    final nearRewards = rewards
        .where(
          (r) =>
              !r.isTemplate &&
              !r.isArchived &&
              !r.isRedeemed &&
              r.pointCost > 0 &&
              currentPoints / r.pointCost >= 0.85 &&
              currentPoints < r.pointCost,
        )
        .take(3)
        .toList();

    for (int i = 0; i < nearRewards.length; i++) {
      final reward = nearRewards[i];
      final remaining = (reward.pointCost - currentPoints).ceil();
      final notifTime = now.add(Duration(minutes: 10 + i * 5));
      await _safeZonedSchedule(
        id: NotifId.goalProximityBase + i,
        title: 'Hampir Tercapai!',
        body: 'Tinggal $remaining poin lagi untuk menukar "${reward.name}".',
        scheduledDate: tz.TZDateTime.from(notifTime, tz.local),
        details: _channelDetails(
          id: 'goal_channel',
          name: 'Progres Reward',
          desc: 'Pengingat saat saldo mendekati harga reward',
        ),
      );
    }
  }

  Future<void> scheduleDailySmartReminder(
    User user,
    List<Activity> recentActivities,
  ) async {
    await _plugin.cancel(NotifId.dailyReminder);
    if (!user.notificationsEnabled) return;

    final bestHour = getBestReminderHour(user, recentActivities);
    final now = DateTime.now();
    var reminderTime = DateTime(now.year, now.month, now.day, bestHour, 0);
    if (reminderTime.isBefore(now)) {
      reminderTime = reminderTime.add(const Duration(days: 1));
    }

    await _safeZonedSchedule(
      id: NotifId.dailyReminder,
      title: 'Waktunya Beraksi!',
      body: 'Catat aktivitas dan kumpulkan poin hari ini, ${user.name}.',
      scheduledDate: tz.TZDateTime.from(reminderTime, tz.local),
      details: _channelDetails(
        id: 'daily_channel',
        name: 'Pengingat Harian',
        desc: 'Pengingat harian sesuai pola aktivitasmu',
      ),
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> scheduleInactivityNudge(User user) async {
    await _plugin.cancel(NotifId.inactivityNudge);
    if (!user.notificationsEnabled) return;
    if (user.lastActivityDate.year < 2001) return;

    final nudgeTime = user.lastActivityDate.add(const Duration(hours: 36));
    if (nudgeTime.isBefore(DateTime.now())) return;

    await _safeZonedSchedule(
      id: NotifId.inactivityNudge,
      title: 'Sudah Lama Tidak Terlihat',
      body:
          'EarnJoy menunggu kamu, ${user.name}. Satu aktivitas kecil bisa menghidupkan momentummu lagi.',
      scheduledDate: tz.TZDateTime.from(nudgeTime, tz.local),
      details: _channelDetails(
        id: 'inactivity_channel',
        name: 'Pengingat Keaktifan',
        desc: 'Sapaan lembut setelah tidak aktif 36 jam',
      ),
    );
  }

  Future<void> scheduleWeeklyMotivation(User user) async {
    await _plugin.cancel(NotifId.weeklyMotivation);
    if (!user.notificationsEnabled) return;

    final now = DateTime.now();
    int daysUntilMonday = DateTime.monday - now.weekday;
    if (daysUntilMonday <= 0) daysUntilMonday += 7;
    final nextMonday =
        DateTime(now.year, now.month, now.day + daysUntilMonday, 8, 0);

    await _safeZonedSchedule(
      id: NotifId.weeklyMotivation,
      title: 'Minggu Baru, Semangat Baru!',
      body: 'Awali minggu ini dengan satu aktivitas kecil dan jaga streakmu.',
      scheduledDate: tz.TZDateTime.from(nextMonday, tz.local),
      details: _channelDetails(
        id: 'weekly_channel',
        name: 'Motivasi Mingguan',
        desc: 'Motivasi setiap Senin pagi',
      ),
      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
    );
  }

  Future<void> rescheduleAll({
    required User user,
    required List<Activity> recentActivities,
    required List<Quest> quests,
    required List<Reward> rewards,
    required bool hasLoggedToday,
  }) async {
    if (!_initialized) return;
    if (!user.notificationsEnabled) {
      await cancelAll();
      return;
    }
    await Future.wait([
      scheduleStreakAlert(user.streak, user, hasLoggedToday: hasLoggedToday),
      scheduleQuestDeadlineNotifications(quests, user),
      scheduleGoalProximityNotification(rewards, user.pointBalance, user),
      scheduleDailySmartReminder(user, recentActivities),
      scheduleInactivityNudge(user),
      scheduleWeeklyMotivation(user),
    ]);
  }

  Future<void> cancelAll() async {
    if (!_initialized) return;
    await _plugin.cancelAll();
  }

  NotificationDetails _channelDetails({
    required String id,
    required String name,
    required String desc,
  }) {
    return NotificationDetails(
      android: AndroidNotificationDetails(
        id,
        name,
        channelDescription: desc,
        importance: Importance.high,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
      ),
      iOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );
  }
}
