import 'dart:convert';

import 'package:earnjoy/data/local/transaction_runner.dart';
import 'package:earnjoy/data/models/accountability_partner.dart';
import 'package:earnjoy/data/models/activity.dart';
import 'package:earnjoy/data/models/activity_preset.dart';
import 'package:earnjoy/data/models/badge.dart';
import 'package:earnjoy/data/models/category.dart';
import 'package:earnjoy/data/models/duel.dart';
import 'package:earnjoy/data/models/game_event.dart';
import 'package:earnjoy/data/models/group_challenge.dart';
import 'package:earnjoy/data/models/habit_stack.dart';
import 'package:earnjoy/data/models/quest.dart';
import 'package:earnjoy/data/models/reward.dart';
import 'package:earnjoy/data/models/season.dart';
import 'package:earnjoy/data/models/season_progress.dart';
import 'package:earnjoy/data/models/stack_item.dart';
import 'package:earnjoy/data/models/transaction.dart';
import 'package:earnjoy/data/models/user.dart';
import 'package:earnjoy/objectbox.g.dart';

/// Mengelola lifecycle ObjectBox [Store], transaksi atomik, seeding awal
/// yang idempoten, serta reset data pengguna yang aman.
class ObjectBoxDatabase implements TransactionRunner {
  late final Store _store;

  ObjectBoxDatabase();

  ObjectBoxDatabase.fromStore(Store store) {
    _store = store;
  }

  Store get store => _store;

  Future<void> init() async {
    _store = await openStore();
    seedIfNeeded();
  }

  void seedIfNeeded() {
    _seedUserIfEmpty();
    _seedCategoriesIfEmpty();
    _seedActivityPresetsIfEmpty();
    _seedHabitStacksIfEmpty();
    _seedSeasonAndEventsIfEmpty();
    _seedRewardTemplatesIfEmpty();
  }

  @override
  T runInTransaction<T>(T Function() action) {
    return _store.runInTransaction(TxMode.write, action);
  }

  void close() => _store.close();

  /// Menghapus seluruh data progres pengguna secara atomik, sambil:
  /// - Mempertahankan `existing.id` pada baris User
  /// - Mempertahankan pengaturan profil, notifikasi, kategori, preset, dan template reward Shop
  /// - Mereset badge & streak rutinitas ke kondisi awal
  void resetUserData() {
    runInTransaction(() {
      final userBox = _store.box<User>();
      final existing = userBox.getAll().firstOrNull ?? User(id: 0);

      _store.box<Activity>().removeAll();
      _store.box<Transaction>().removeAll();
      _store.box<Quest>().removeAll();
      _store.box<SeasonProgress>().removeAll();
      _store.box<AccountabilityPartner>().removeAll();
      _store.box<Duel>().removeAll();
      _store.box<GroupChallenge>().removeAll();

      // Hapus hanya reward milik user — biarkan template Shop tetap utuh.
      final rewardBox = _store.box<Reward>();
      final nonTemplateIds = rewardBox
          .getAll()
          .where((r) => !r.isTemplate)
          .map((r) => r.id)
          .toList();
      if (nonTemplateIds.isNotEmpty) {
        rewardBox.removeMany(nonTemplateIds);
      }

      // Reset badge tanpa menghapus definisinya.
      final badgeBox = _store.box<Badge>();
      final now = DateTime.now();
      for (final b in badgeBox.getAll()) {
        b.isUnlocked = false;
        b.unlockedAt = null;
        b.updatedAt = now;
        badgeBox.put(b);
      }

      // Reset progres rutinitas tanpa menghapus template bawaan.
      final stackBox = _store.box<HabitStack>();
      final itemBox = _store.box<StackItem>();
      for (final stack in stackBox.getAll()) {
        stack.streakDays = 0;
        stack.lastCompletedAt = null;
        for (final item in stack.items) {
          item.isCompleted = false;
          itemBox.put(item);
        }
        stackBox.put(stack);
      }

      // Perbarui baris user yang sama (mempertahankan existing.id).
      final resetUser = existing.copyWith(
        pointBalance: 0.0,
        streak: 0,
        xp: 0.0,
        burnoutScore: 0.0,
        adjustmentFactor: 1.0,
        disciplineScore: 0.0,
        restDayCount: 0,
        lastActivityDate: DateTime(2000),
        lastRestDayDate: DateTime(2000),
        lastWeeklyAdjustmentDate: DateTime(2000),
        updatedAt: now,
      );
      userBox.put(resetUser);

      // Pastikan template tetap lengkap.
      _seedRewardTemplatesIfEmpty();
      _seedSeasonAndEventsIfEmpty();
    });
  }

  // ─── Seeders (idempoten) ──────────────────────────────────────────────────

  void _seedUserIfEmpty() {
    final userBox = _store.box<User>();
    if (userBox.isEmpty()) {
      userBox.put(User(id: 0));
    }
  }

  void _seedCategoriesIfEmpty() {
    final box = _store.box<Category>();
    if (!box.isEmpty()) return;

    const defaults = [
      {'name': 'Work', 'weight': 1.3, 'isNegative': false, 'icon': 'work'},
      {'name': 'Study', 'weight': 1.2, 'isNegative': false, 'icon': 'menu_book'},
      {'name': 'Health', 'weight': 1.1, 'isNegative': false, 'icon': 'fitness_center'},
      {'name': 'Hobby', 'weight': 0.8, 'isNegative': false, 'icon': 'palette'},
      {'name': 'Fun', 'weight': 0.5, 'isNegative': false, 'icon': 'sports_esports'},
      {'name': 'Doomscroll', 'weight': 1.0, 'isNegative': true, 'icon': 'phone_android'},
    ];

    for (final d in defaults) {
      box.put(
        Category(
          name: d['name'] as String,
          weight: d['weight'] as double,
          isNegative: d['isNegative'] as bool,
          icon: d['icon'] as String,
        ),
      );
    }
  }

  void _seedActivityPresetsIfEmpty() {
    final presetBox = _store.box<ActivityPreset>();
    if (!presetBox.isEmpty()) return;

    const defaults = [
      {'title': 'Study Session', 'category': 'Study', 'duration': 30},
      {'title': 'Deep Work', 'category': 'Work', 'duration': 60},
      {'title': 'Workout / Gym', 'category': 'Health', 'duration': 45},
      {'title': 'Reading', 'category': 'Hobby', 'duration': 30},
      {'title': 'Morning Run', 'category': 'Health', 'duration': 30},
      {'title': 'Creative Project', 'category': 'Hobby', 'duration': 60},
      {'title': 'Online Course', 'category': 'Study', 'duration': 45},
      {'title': 'Game / Fun Time', 'category': 'Fun', 'duration': 30},
      {'title': 'Doomscrolling', 'category': 'Doomscroll', 'duration': 30},
    ];

    final categories = _store.box<Category>().getAll();
    for (final d in defaults) {
      final cat = categories.where((c) => c.name == d['category']).firstOrNull;
      if (cat == null) continue;
      final preset = ActivityPreset(
        title: d['title'] as String,
        durationMinutes: d['duration'] as int,
        isDefault: true,
      );
      preset.category.target = cat;
      presetBox.put(preset);
    }
  }

  void _seedHabitStacksIfEmpty() {
    final stackBox = _store.box<HabitStack>();
    if (!stackBox.isEmpty()) return;

    final categories = _store.box<Category>().getAll();
    Category? findCat(String name) =>
        categories.where((c) => c.name == name).firstOrNull;

    final health = findCat('Health');
    final hobby = findCat('Hobby');
    final work = findCat('Work');
    final study = findCat('Study');

    if (health != null && hobby != null) {
      final stack = HabitStack(
        name: 'Awal Pagi Produktif',
        description: 'Mulai hari dengan energi, refleksi, dan fokus.',
        isTemplate: true,
        bonusPoints: 50,
      );
      final i1 = StackItem(activityTitle: 'Olahraga / Lari Pagi', durationMinutes: 20, order: 1)
        ..category.target = health;
      final i2 = StackItem(activityTitle: 'Menulis Jurnal', durationMinutes: 10, order: 2)
        ..category.target = hobby;
      final i3 = StackItem(activityTitle: 'Membaca & Rencana Hari', durationMinutes: 30, order: 3)
        ..category.target = hobby;
      stack.items.addAll([i1, i2, i3]);
      stackBox.put(stack);
    }

    if (work != null) {
      final stack = HabitStack(
        name: 'Sesi Kerja Mendalam',
        description: 'Fokus penuh tanpa distraksi dalam 2 blok.',
        isTemplate: true,
        bonusPoints: 75,
      );
      final i1 = StackItem(activityTitle: 'Blok Fokus 1', durationMinutes: 45, order: 1)
        ..category.target = work;
      final i2 = StackItem(activityTitle: 'Blok Fokus 2', durationMinutes: 45, order: 2)
        ..category.target = work;
      stack.items.addAll([i1, i2]);
      stackBox.put(stack);
    }

    if (study != null) {
      final stack = HabitStack(
        name: 'Blok Belajar Pomodoro',
        description: 'Maksimalkan efisiensi belajarmu dalam 3 sesi.',
        isTemplate: true,
        bonusPoints: 60,
      );
      final i1 = StackItem(activityTitle: 'Pomodoro Belajar 1', durationMinutes: 25, order: 1)
        ..category.target = study;
      final i2 = StackItem(activityTitle: 'Pomodoro Belajar 2', durationMinutes: 25, order: 2)
        ..category.target = study;
      final i3 = StackItem(activityTitle: 'Pomodoro Belajar 3', durationMinutes: 25, order: 3)
        ..category.target = study;
      stack.items.addAll([i1, i2, i3]);
      stackBox.put(stack);
    }
  }

  void _seedSeasonAndEventsIfEmpty() {
    final seasonBox = _store.box<Season>();
    if (seasonBox.isEmpty()) {
      final now = DateTime.now();
      seasonBox.put(
        Season(
          name: 'Musim 1: Kebangkitan',
          themeKey: 'cosmic',
          startAt: now.subtract(const Duration(days: 1)),
          endAt: now.add(const Duration(days: 89)),
          isActive: true,
          milestonesJson: defaultSeasonMilestonesJson(),
        ),
      );
    }

    final eventBox = _store.box<GameEvent>();
    if (eventBox.isEmpty()) {
      final now = DateTime.now();
      eventBox.put(
        GameEvent(
          name: 'Akhir Pekan XP Ganda',
          description: 'Semua aktivitas mendapatkan bonus poin & XP ×1,5!',
          type: 'double_xp',
          multiplier: 1.5,
          startAt: now.subtract(const Duration(hours: 2)),
          endAt: now.add(const Duration(days: 2)),
          isActive: true,
        ),
      );
    }
  }

  void _seedRewardTemplatesIfEmpty() {
    final rewardBox = _store.box<Reward>();
    if (rewardBox.getAll().any((r) => r.isTemplate)) return;

    final templates = [
      Reward(
        name: 'Makan di Restoran Favorit',
        pointCost: 500,
        category: RewardCategory.food,
        iconEmoji: '🍜',
        recurrenceType: RecurrenceType.once,
        isTemplate: true,
      ),
      Reward(
        name: 'Kopi Specialty',
        pointCost: 150,
        category: RewardCategory.food,
        iconEmoji: '☕',
        recurrenceType: RecurrenceType.recurring,
        recurrenceIntervalDays: 7,
        isTemplate: true,
      ),
      Reward(
        name: 'Nonton Bioskop',
        pointCost: 300,
        category: RewardCategory.entertainment,
        iconEmoji: '🎬',
        recurrenceType: RecurrenceType.limited,
        monthlyLimit: 2,
        isTemplate: true,
      ),
      Reward(
        name: 'Belanja Online Pilihan',
        pointCost: 800,
        category: RewardCategory.shopping,
        iconEmoji: '🛒',
        recurrenceType: RecurrenceType.once,
        isTemplate: true,
      ),
      Reward(
        name: 'Liburan Akhir Pekan',
        pointCost: 3000,
        category: RewardCategory.experience,
        iconEmoji: '🏖️',
        recurrenceType: RecurrenceType.once,
        isTemplate: true,
      ),
      Reward(
        name: 'Upgrade Gadget',
        pointCost: 10000,
        category: RewardCategory.shopping,
        iconEmoji: '📱',
        recurrenceType: RecurrenceType.once,
        isTemplate: true,
      ),
      Reward(
        name: 'Beli Game Baru',
        pointCost: 600,
        category: RewardCategory.entertainment,
        iconEmoji: '🎮',
        recurrenceType: RecurrenceType.once,
        isTemplate: true,
      ),
      Reward(
        name: 'Perawatan Salon / Barber',
        pointCost: 400,
        category: RewardCategory.rest,
        iconEmoji: '💆',
        recurrenceType: RecurrenceType.limited,
        monthlyLimit: 2,
        isTemplate: true,
      ),
    ];

    rewardBox.putMany(templates);
  }

  static String defaultSeasonMilestonesJson() {
    return jsonEncode([
      {'index': 0, 'xpRequired': 100.0, 'title': 'Pemula Musim', 'bonusPoints': 50.0},
      {'index': 1, 'xpRequired': 500.0, 'title': 'Penjelajah Aktif', 'bonusPoints': 100.0},
      {'index': 2, 'xpRequired': 1200.0, 'title': 'Pejuang Konsisten', 'bonusPoints': 200.0},
      {'index': 3, 'xpRequired': 2500.0, 'title': 'Bintang Musim', 'bonusPoints': 350.0},
      {'index': 4, 'xpRequired': 5000.0, 'title': 'Juara Musim', 'bonusPoints': 600.0},
    ]);
  }
}
