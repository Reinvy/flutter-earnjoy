import 'dart:convert';

import 'package:earnjoy/core/utils/date_utils.dart';
import 'package:earnjoy/core/utils/to_one_helpers.dart';
import 'package:earnjoy/data/local/repositories/activity_repository.dart';
import 'package:earnjoy/data/local/repositories/quest_repository.dart';
import 'package:earnjoy/data/models/activity.dart';
import 'package:earnjoy/data/models/quest.dart';
import 'package:earnjoy/data/models/user.dart';

class QuestEvaluationResult {
  final List<Quest> justCompleted;

  const QuestEvaluationResult(this.justCompleted);

  bool get hasCompletions => justCompleted.isNotEmpty;
}

class QuestService {
  final QuestRepository _questRepo;
  final ActivityRepository _activityRepo;

  QuestService({
    required QuestRepository questRepo,
    required ActivityRepository activityRepo,
  })  : _questRepo = questRepo,
        _activityRepo = activityRepo;

  List<Quest> getActiveDailyQuests() {
    final now = DateTime.now();
    return _questRepo
        .getAllQuests()
        .where((q) => q.type == 'daily' && q.expiresAt.isAfter(now) && !q.isClaimed)
        .toList();
  }

  List<Quest> getActiveWeeklyQuests() {
    final now = DateTime.now();
    return _questRepo
        .getAllQuests()
        .where((q) => q.type == 'weekly' && q.expiresAt.isAfter(now) && !q.isClaimed)
        .toList();
  }

  /// Pastikan ada 3 misi harian & 2 misi mingguan yang aktif.
  void ensureQuests({User? user}) {
    final now = DateTime.now();
    _ensureDailyQuests(now, user?.selectedGoals ?? const []);
    _ensureWeeklyQuests(now);
  }

  void _ensureDailyQuests(DateTime now, List<String> goals) {
    final existingActive = _questRepo
        .getAllQuests()
        .where((q) => q.type == 'daily' && q.expiresAt.isAfter(now))
        .toList();
    if (existingActive.isNotEmpty) return;

    final endOfDay = AppDateUtils.endOfDay(now);
    final hasProductiveGoal = goals.any((g) => g == 'Work' || g == 'Study');
    final pointTarget = hasProductiveGoal ? 200 : 120;

    final templates = [
      Quest(
        title: 'Langkah Pertama Hari Ini',
        description: 'Catat minimal 1 aktivitas positif hari ini',
        type: 'daily',
        conditionType: 'log_count',
        conditionJson: jsonEncode({'count': 1}),
        bonusPoints: 40,
        createdAt: now,
        expiresAt: endOfDay,
      ),
      Quest(
        title: 'Target Poin Harian',
        description: 'Kumpulkan $pointTarget poin positif hari ini',
        type: 'daily',
        conditionType: 'point_target',
        conditionJson: jsonEncode({'target': pointTarget}),
        bonusPoints: 75,
        createdAt: now,
        expiresAt: endOfDay,
      ),
      Quest(
        title: 'Variasi Seimbang',
        description: 'Catat aktivitas dari 2 kategori berbeda hari ini',
        type: 'daily',
        conditionType: 'category_combo',
        conditionJson: jsonEncode({'categories': 2}),
        bonusPoints: 90,
        createdAt: now,
        expiresAt: endOfDay,
      ),
    ];

    for (final q in templates) {
      _questRepo.saveQuest(q);
    }
  }

  void _ensureWeeklyQuests(DateTime now) {
    final existingActive = _questRepo
        .getAllQuests()
        .where((q) => q.type == 'weekly' && q.expiresAt.isAfter(now))
        .toList();
    if (existingActive.isNotEmpty) return;

    final endOfWeek = AppDateUtils.endOfWeek(now);
    final templates = [
      Quest(
        title: 'Maraton Produktif Mingguan',
        description: 'Catat 10 aktivitas positif minggu ini',
        type: 'weekly',
        conditionType: 'log_count',
        conditionJson: jsonEncode({'count': 10}),
        bonusPoints: 200,
        createdAt: now,
        expiresAt: endOfWeek,
      ),
      Quest(
        title: 'Penjaga Api Streak',
        description: 'Capai atau pertahankan streak minimal 3 hari',
        type: 'weekly',
        conditionType: 'streak',
        conditionJson: jsonEncode({'target': 3}),
        bonusPoints: 180,
        createdAt: now,
        expiresAt: endOfWeek,
      ),
    ];

    for (final q in templates) {
      _questRepo.saveQuest(q);
    }
  }

  /// Mengevaluasi seluruh misi harian & mingguan aktif.
  QuestEvaluationResult evaluateAll(User user) {
    final now = DateTime.now();
    final activeQuests = _questRepo
        .getAllQuests()
        .where((q) => q.expiresAt.isAfter(now) && !q.isCompleted && !q.isClaimed)
        .toList();

    if (activeQuests.isEmpty) return const QuestEvaluationResult([]);

    final todayPositive = _activityRepo
        .getTodayActivities()
        .where((a) => a.points > 0)
        .toList();
    final weekPositive = _activityRepo
        .getActivitiesInRange(AppDateUtils.startOfWeek(now), AppDateUtils.endOfWeek(now))
        .where((a) => a.points > 0)
        .toList();

    final justCompleted = <Quest>[];

    for (final quest in activeQuests) {
      final scopeActivities =
          quest.type == 'weekly' ? weekPositive : todayPositive;
      final newProgress = _computeProgress(quest, scopeActivities, user.streak);

      quest.progress = newProgress;
      quest.updatedAt = now;
      if (newProgress >= 1.0) {
        quest.isCompleted = true;
        justCompleted.add(quest);
      }
      _questRepo.saveQuest(quest);
    }

    return QuestEvaluationResult(justCompleted);
  }

  double _computeProgress(
    Quest quest,
    List<Activity> scopedActivities,
    int currentStreak,
  ) {
    Map<String, dynamic> condition;
    try {
      condition = jsonDecode(quest.conditionJson) as Map<String, dynamic>;
    } catch (_) {
      return quest.progress;
    }

    return switch (quest.conditionType) {
      'log_count' => () {
          final target = (condition['count'] as num?)?.toInt() ?? 1;
          return target <= 0
              ? 1.0
              : (scopedActivities.length / target).clamp(0.0, 1.0);
        }(),
      'point_target' => () {
          final target = (condition['target'] as num?)?.toDouble() ?? 100.0;
          final earned = scopedActivities.fold<double>(
            0.0,
            (sum, a) => sum + a.points,
          );
          return target <= 0 ? 1.0 : (earned / target).clamp(0.0, 1.0);
        }(),
      'category_combo' => () {
          final target = (condition['categories'] as num?)?.toInt() ?? 2;
          final uniqueCats = scopedActivities
              .map((a) => a.category.safeTargetId((c) => c.id))
              .where((id) => id != 0)
              .toSet()
              .length;
          return target <= 0 ? 1.0 : (uniqueCats / target).clamp(0.0, 1.0);
        }(),
      'streak' => () {
          final target = (condition['target'] as num?)?.toInt() ?? 3;
          return target <= 0 ? 1.0 : (currentStreak / target).clamp(0.0, 1.0);
        }(),
      _ => quest.progress,
    };
  }

  /// Menandai misi telah diklaim agar tidak pernah memberi bonus ganda.
  void markClaimed(Quest quest) {
    quest.progress = 2.0;
    quest.isCompleted = true;
    quest.updatedAt = DateTime.now();
    _questRepo.saveQuest(quest);
  }
}
