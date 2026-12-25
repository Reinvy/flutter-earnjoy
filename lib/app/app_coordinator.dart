import 'dart:async';
import 'dart:convert';

import 'package:earnjoy/core/constants.dart';
import 'package:earnjoy/core/utils/date_utils.dart';
import 'package:earnjoy/core/utils/level_system.dart';
import 'package:earnjoy/data/local/objectbox_database.dart';
import 'package:earnjoy/data/local/repositories/activity_repository.dart';
import 'package:earnjoy/data/local/repositories/analytics_repository.dart';
import 'package:earnjoy/data/local/repositories/badge_repository.dart';
import 'package:earnjoy/data/local/repositories/habit_stack_repository.dart';
import 'package:earnjoy/data/local/repositories/quest_repository.dart';
import 'package:earnjoy/data/local/repositories/reward_repository.dart';
import 'package:earnjoy/data/local/repositories/season_event_repository.dart';
import 'package:earnjoy/data/local/repositories/social_repository.dart';
import 'package:earnjoy/data/local/repositories/transaction_repository.dart';
import 'package:earnjoy/data/local/repositories/user_repository.dart';
import 'package:earnjoy/data/models/badge.dart' as ej_badge;
import 'package:earnjoy/data/models/group_challenge.dart';
import 'package:earnjoy/data/models/habit_stack.dart';
import 'package:earnjoy/data/models/quest.dart';
import 'package:earnjoy/data/models/reward.dart';
import 'package:earnjoy/data/models/transaction.dart';
import 'package:earnjoy/domain/services/activity_service.dart';
import 'package:earnjoy/domain/services/badge_service.dart';
import 'package:earnjoy/domain/services/burnout_service.dart';
import 'package:earnjoy/domain/services/event_service.dart';
import 'package:earnjoy/domain/services/notification_service.dart';
import 'package:earnjoy/domain/services/quest_service.dart';
import 'package:earnjoy/domain/services/reward_service.dart';
import 'package:earnjoy/domain/services/season_service.dart';
import 'package:earnjoy/domain/services/sync_service.dart';
import 'package:earnjoy/domain/services/widget_sync_service.dart';

// ─── Domain Refresh Events ───────────────────────────────────────────────────

sealed class AppDomainEvent {
  const AppDomainEvent();
}

final class UserChangedEvent extends AppDomainEvent {
  const UserChangedEvent();
}

final class ActivityChangedEvent extends AppDomainEvent {
  const ActivityChangedEvent();
}

final class RewardChangedEvent extends AppDomainEvent {
  const RewardChangedEvent();
}

final class QuestChangedEvent extends AppDomainEvent {
  const QuestChangedEvent();
}

final class BadgeChangedEvent extends AppDomainEvent {
  const BadgeChangedEvent();
}

final class SeasonChangedEvent extends AppDomainEvent {
  const SeasonChangedEvent();
}

final class SocialChangedEvent extends AppDomainEvent {
  const SocialChangedEvent();
}

final class FullRefreshEvent extends AppDomainEvent {
  const FullRefreshEvent();
}

// ─── Global UI Feedback Events (Didengarkan tunggal oleh MainShell) ──────────

sealed class AppUiEvent {
  const AppUiEvent();
}

final class LevelUpUiEvent extends AppUiEvent {
  final int newLevel;
  final String tierName;
  const LevelUpUiEvent(this.newLevel, this.tierName);
}

final class BadgeUnlockedUiEvent extends AppUiEvent {
  final ej_badge.Badge badge;
  const BadgeUnlockedUiEvent(this.badge);
}

final class QuestsCompletedUiEvent extends AppUiEvent {
  final List<Quest> quests;
  final double totalBonus;
  const QuestsCompletedUiEvent(this.quests, this.totalBonus);
}

final class SeasonMilestonesUiEvent extends AppUiEvent {
  final List<SeasonMilestone> milestones;
  final double totalBonus;
  const SeasonMilestonesUiEvent(this.milestones, this.totalBonus);
}

// ─── AppCoordinator ──────────────────────────────────────────────────────────

/// Pusat orkestrasi lintas-fitur yang menggantikan rantai `ChangeNotifierProxyProvider`.
/// Semua provider mendengarkan `domainEvents`, sementara `MainShell` mendengarkan `uiEvents`.
class AppCoordinator {
  final ObjectBoxDatabase database;
  final UserRepository userRepo;
  final ActivityRepository activityRepo;
  final RewardRepository rewardRepo;
  final TransactionRepository txRepo;
  final QuestRepository questRepo;
  final BadgeRepository badgeRepo;
  final HabitStackRepository habitStackRepo;
  final SeasonEventRepository seasonEventRepo;
  final SocialRepository socialRepo;
  final AnalyticsRepository analyticsRepo;

  final ActivityService activityService;
  final RewardService rewardService;
  final QuestService questService;
  final BadgeService badgeService;
  final BurnoutService burnoutService;
  final SeasonService seasonService;
  final EventService eventService;
  final SmartNotificationService notificationService;
  final SyncService syncService;

  final _domainController = StreamController<AppDomainEvent>.broadcast();
  final _uiController = StreamController<AppUiEvent>.broadcast();

  Stream<AppDomainEvent> get domainEvents => _domainController.stream;
  Stream<AppUiEvent> get uiEvents => _uiController.stream;

  AppCoordinator({
    required this.database,
    required this.userRepo,
    required this.activityRepo,
    required this.rewardRepo,
    required this.txRepo,
    required this.questRepo,
    required this.badgeRepo,
    required this.habitStackRepo,
    required this.seasonEventRepo,
    required this.socialRepo,
    required this.analyticsRepo,
    required this.activityService,
    required this.rewardService,
    required this.questService,
    required this.badgeService,
    required this.burnoutService,
    required this.seasonService,
    required this.eventService,
    required this.notificationService,
    required this.syncService,
  });

  // ─── Startup ───────────────────────────────────────────────────────────────

  Future<void> initializeStartupTasks() async {
    _checkStreakAndWeeklyAdjustment();
    final user = userRepo.getUser();
    badgeService.ensureDefaultBadges();
    questService.ensureQuests(user: user);
    seasonService.ensureActiveSeason();
    eventService.ensureWeekendEventIfNeeded();

    await syncHomeWidget();
    if (user.notificationsEnabled) {
      await rescheduleNotifications();
    }
  }

  void _checkStreakAndWeeklyAdjustment() {
    var user = userRepo.getUser();
    final now = DateTime.now();
    bool changed = false;

    // 1. Cek streak putus (jika tidak ada log positif kemarin maupun hari ini)
    if (user.lastActivityDate.year >= 2001 && user.streak > 0) {
      final isToday = AppDateUtils.isToday(user.lastActivityDate, now: now);
      final wasYesterday =
          AppDateUtils.isYesterday(user.lastActivityDate, now: now);
      if (!isToday && !wasYesterday) {
        final newBurnout = (user.burnoutScore + 1).clamp(0.0, 10.0);
        final newDiscipline = (user.disciplineScore - 0.5).clamp(0.0, 10.0);
        final factor =
            (1.0 - newBurnout * 0.1 + newDiscipline * 0.05).clamp(0.5, 1.5);
        user = user.copyWith(
          streak: 0,
          burnoutScore: newBurnout,
          disciplineScore: newDiscipline,
          adjustmentFactor: factor,
        );
        changed = true;
      }
    }

    // 2. Penyesuaian kesulitan mingguan (setiap 7 hari sekali)
    final lastAdj = user.lastWeeklyAdjustmentDate;
    if (lastAdj.year < 2001) {
      user = user.copyWith(lastWeeklyAdjustmentDate: now);
      changed = true;
    } else if (now.difference(lastAdj).inDays >= 7) {
      final cutoff = now.subtract(const Duration(days: 7));
      final activeDays = txRepo
          .getTransactionsInRange(cutoff, now)
          .where((t) => t.isEarn && t.amount > 0)
          .map((t) => AppDateUtils.dateOnly(t.date))
          .toSet()
          .length;

      double newDiscipline = user.disciplineScore;
      double newBurnout = user.burnoutScore;
      if (activeDays >= 5) {
        newDiscipline = (newDiscipline + 1).clamp(0.0, 10.0);
      } else if (activeDays <= 2) {
        newDiscipline = (newDiscipline - 1).clamp(0.0, 10.0);
        newBurnout = (newBurnout + 0.5).clamp(0.0, 10.0);
      } else {
        newDiscipline = (newDiscipline + 0.5).clamp(0.0, 10.0);
      }
      final factor =
          (1.0 - newBurnout * 0.1 + newDiscipline * 0.05).clamp(0.5, 1.5);
      user = user.copyWith(
        disciplineScore: newDiscipline,
        burnoutScore: newBurnout,
        adjustmentFactor: factor,
        lastWeeklyAdjustmentDate: now,
      );
      changed = true;
    }

    if (changed) {
      userRepo.saveUser(user, touchUpdatedAt: false);
    }
  }

  // ─── Onboarding Completion ─────────────────────────────────────────────────

  Future<void> completeOnboarding({
    required String name,
    required double income,
    required double rewardPercentage,
    required double monthlyBudget,
    required List<String> selectedGoals,
    required String dreamReward,
    required String dreamRewardEmoji,
    required int preferredActiveHour,
  }) async {
    final user = userRepo.getUser();
    final hasProductiveGoal =
        selectedGoals.any((g) => g == 'Work' || g == 'Study');
    final dailyTarget = hasProductiveGoal ? 400.0 : 300.0;
    final effectiveBudget =
        monthlyBudget > 0 ? monthlyBudget : defaultMonthlyBudget;

    final updated = user.copyWith(
      name: name.trim().isEmpty ? 'Pengguna' : name.trim(),
      income: income.clamp(0.0, double.infinity),
      rewardPercentage: rewardPercentage.clamp(0.0, 1.0),
      monthlyBudget: effectiveBudget,
      onboardingDone: true,
      selectedGoalsJson: jsonEncode(selectedGoals),
      dreamReward: dreamReward.trim(),
      dreamRewardEmoji: dreamRewardEmoji,
      preferredActiveHour: preferredActiveHour,
      preferredReminderHour: preferredActiveHour >= 0
          ? preferredActiveHour
          : user.preferredReminderHour,
      dailyPointTarget: dailyTarget,
    );
    userRepo.saveUser(updated);

    // Otomatis masukkan Reward Impian ke Wishlist bila diisi saat onboarding
    final trimmedDream = dreamReward.trim();
    if (trimmedDream.isNotEmpty) {
      final exists = rewardRepo
          .getActiveRewards()
          .any((r) => r.name.toLowerCase() == trimmedDream.toLowerCase());
      if (!exists) {
        rewardService.addReward(
          name: trimmedDream,
          pointCost: 500,
          category: _rewardCategoryFromEmoji(dreamRewardEmoji),
          iconEmoji: dreamRewardEmoji,
        );
      }
    }

    // Regenerasi misi sesuai tujuan yang baru dipilih
    final now = DateTime.now();
    for (final q in questRepo.getAllQuests()) {
      if (q.type == 'daily' && q.progress == 0 && q.expiresAt.isAfter(now)) {
        questRepo.deleteQuest(q.id);
      }
    }
    questService.ensureQuests(user: updated);

    emitFullRefresh();
    await syncHomeWidget();
    if (updated.notificationsEnabled) {
      await rescheduleNotifications();
    }
  }

  String _rewardCategoryFromEmoji(String emoji) {
    return switch (emoji) {
      '🍔' || '🍜' || '☕' => RewardCategory.food,
      '🎮' || '🎬' || '🎵' => RewardCategory.entertainment,
      '🛍️' || '👗' || '👟' => RewardCategory.shopping,
      '✈️' || '🏖️' || '🎭' => RewardCategory.experience,
      '📚' || '🎓' || '💻' => RewardCategory.selfGrowth,
      '💤' || '💆' || '🛁' => RewardCategory.rest,
      _ => RewardCategory.food,
    };
  }

  // ─── Activity Orchestration ────────────────────────────────────────────────

  ActivityLogResult? logActivity({
    required String title,
    required int categoryId,
    required int durationMinutes,
  }) {
    final result = activityService.logActivity(
      title: title,
      categoryId: categoryId,
      durationMinutes: durationMinutes,
    );
    if (result == null) return null;

    int initialLevel = result.oldLevel;

    if (!result.isNegative) {
      final userAfterLog = userRepo.getUser();

      // 1. Evaluasi Misi Harian & Mingguan
      final questEval = questService.evaluateAll(userAfterLog);
      if (questEval.hasCompletions) {
        double questBonus = 0;
        for (final q in questEval.justCompleted) {
          questBonus += q.bonusPoints;
          questService.markClaimed(q);
        }
        if (questBonus > 0) {
          _grantBonusPoints(questBonus, 'Bonus Misi');
        }
        _uiController.add(
          QuestsCompletedUiEvent(questEval.justCompleted, questBonus),
        );
      }

      // 2. Tambahkan XP ke Musim Aktif & evaluasi milestone
      final unlockedMilestones = seasonService.addXpToActiveSeason(
        userAfterLog.id,
        result.points,
      );
      if (unlockedMilestones.isNotEmpty) {
        final milestoneBonus = unlockedMilestones.fold<double>(
          0.0,
          (sum, m) => sum + m.bonusPoints,
        );
        if (milestoneBonus > 0) {
          _grantBonusPoints(milestoneBonus, 'Bonus Milestone Musim');
        }
        _uiController.add(
          SeasonMilestonesUiEvent(unlockedMilestones, milestoneBonus),
        );
      }

      // 3. Evaluasi Badge (Volume, Streak, Level)
      final refreshedUser = userRepo.getUser();
      final finalLevel = LevelSystem.currentLevel(refreshedUser.xp);
      final unlockedBadges = <ej_badge.Badge>[
        ...badgeService.evaluateActivity(),
        ...badgeService.evaluateStreak(refreshedUser.streak),
        ...badgeService.evaluateLevel(finalLevel),
      ];
      for (final b in unlockedBadges) {
        _uiController.add(BadgeUnlockedUiEvent(b));
      }

      // 4. Cek Level Up dari seluruh sumber XP (aktivitas + misi + musim)
      if (finalLevel > initialLevel) {
        _uiController.add(
          LevelUpUiEvent(finalLevel, LevelSystem.getTierName(finalLevel)),
        );
      }

      // 5. Auto-sync progres Social (Duel & Group Challenge)
      _syncActiveSocialProgress();
    }

    emitFullRefresh();
    unawaited(syncHomeWidget());
    unawaited(rescheduleNotifications());
    return result;
  }

  bool deleteActivity(int activityId) {
    final deleted = activityService.deleteActivity(activityId);
    if (!deleted) return false;
    emitFullRefresh();
    unawaited(syncHomeWidget());
    unawaited(rescheduleNotifications());
    return true;
  }

  // ─── Reward Orchestration ──────────────────────────────────────────────────

  Reward? redeemReward(int rewardId) {
    final redeemed = rewardService.redeemReward(rewardId);
    if (redeemed == null) return null;

    final unlockedBadges = badgeService.evaluateRedeem(redeemed.pointCost);
    for (final b in unlockedBadges) {
      _uiController.add(BadgeUnlockedUiEvent(b));
    }

    emitDomain(const RewardChangedEvent());
    emitDomain(const UserChangedEvent());
    emitDomain(const BadgeChangedEvent());
    unawaited(syncHomeWidget());
    return redeemed;
  }

  // ─── Routine Completion Orchestration ──────────────────────────────────────

  void completeRoutine(HabitStack stack) {
    final userBefore = userRepo.getUser();
    final oldLevel = LevelSystem.currentLevel(userBefore.xp);

    if (stack.bonusPoints > 0) {
      final bonus = stack.bonusPoints.toDouble();
      _grantBonusPoints(bonus, 'Bonus Rutinitas: ${stack.name}');

      final unlockedMilestones =
          seasonService.addXpToActiveSeason(userBefore.id, bonus);
      if (unlockedMilestones.isNotEmpty) {
        final milestoneBonus = unlockedMilestones.fold<double>(
          0.0,
          (sum, m) => sum + m.bonusPoints,
        );
        if (milestoneBonus > 0) {
          _grantBonusPoints(milestoneBonus, 'Bonus Milestone Musim');
        }
        _uiController.add(
          SeasonMilestonesUiEvent(unlockedMilestones, milestoneBonus),
        );
      }
    }

    final routineBadge = badgeService.tryUnlockByKey('routine_starter');
    if (routineBadge != null) {
      _uiController.add(BadgeUnlockedUiEvent(routineBadge));
    }

    final userAfter = userRepo.getUser();
    final finalLevel = LevelSystem.currentLevel(userAfter.xp);
    final levelBadges = badgeService.evaluateLevel(finalLevel);
    for (final b in levelBadges) {
      _uiController.add(BadgeUnlockedUiEvent(b));
    }
    if (finalLevel > oldLevel) {
      _uiController.add(
        LevelUpUiEvent(finalLevel, LevelSystem.getTierName(finalLevel)),
      );
    }

    emitFullRefresh();
    unawaited(syncHomeWidget());
  }

  // ─── Rest Day Orchestration ────────────────────────────────────────────────

  bool declareRestDay() {
    final user = userRepo.getUser();
    final last = user.lastRestDayDate;
    final canDeclare =
        last.year < 2001 || AppDateUtils.calendarDaysBetween(last, DateTime.now()) >= 7;
    if (!canDeclare) return false;

    final oldLevel = LevelSystem.currentLevel(user.xp);
    final now = DateTime.now();

    database.runInTransaction(() {
      userRepo.saveUser(
        user.copyWith(
          pointBalance: user.pointBalance + 10,
          xp: user.xp + 10,
          lastActivityDate: now,
          restDayCount: user.restDayCount + 1,
          lastRestDayDate: now,
          updatedAt: now,
        ),
        touchUpdatedAt: false,
      );
      txRepo.saveTransaction(
        Transaction(
          type: TransactionType.earn,
          amount: 10,
          label: 'Bonus Hari Istirahat',
          date: now,
        ),
      );
    });

    final selfCareBadge = badgeService.tryUnlockByKey('self_care');
    if (selfCareBadge != null) {
      _uiController.add(BadgeUnlockedUiEvent(selfCareBadge));
    }

    final updated = userRepo.getUser();
    final newLevel = LevelSystem.currentLevel(updated.xp);
    if (newLevel > oldLevel) {
      _uiController.add(
        LevelUpUiEvent(newLevel, LevelSystem.getTierName(newLevel)),
      );
    }

    emitFullRefresh();
    unawaited(syncHomeWidget());
    return true;
  }

  // ─── Social Duel / Challenge Auto-Sync ─────────────────────────────────────

  void _syncActiveSocialProgress() {
    final duel = socialRepo.getActiveDuel();
    if (duel != null && duel.isActive) {
      final weeklyPts = txRepo.getWeeklyEarnedPoints();
      socialRepo.saveDuel(duel.copyWith(myPoints: weeklyPts));
    }

    final challenge = socialRepo.getActiveGroupChallenge();
    if (challenge != null && challenge.isActive) {
      final earned = txRepo.getEarnedSince(challenge.startAt);
      final updated = challenge.copyWith(
        currentPoints: earned,
        status: earned >= challenge.targetPoints
            ? GroupChallengeStatus.completed
            : GroupChallengeStatus.active,
      );
      socialRepo.saveGroupChallenge(updated);
    }
  }

  void notifyDuelWon() {
    final badge = badgeService.tryUnlockByKey('duel_champion');
    if (badge != null) {
      _uiController.add(BadgeUnlockedUiEvent(badge));
      emitDomain(const BadgeChangedEvent());
    }
  }

  // ─── Sync & Reset ──────────────────────────────────────────────────────────

  Future<bool> triggerSync() async {
    final success = await syncService.fullSync();
    if (success) {
      emitFullRefresh();
      await syncHomeWidget();
    }
    return success;
  }

  Future<void> resetAllData() async {
    database.resetUserData();
    final user = userRepo.getUser();
    badgeService.ensureDefaultBadges();
    questService.ensureQuests(user: user);
    seasonService.ensureActiveSeason();
    eventService.ensureWeekendEventIfNeeded();

    emitFullRefresh();
    await syncHomeWidget();
    if (user.notificationsEnabled) {
      await rescheduleNotifications();
    }
  }

  // ─── Widget & Notifications ────────────────────────────────────────────────

  Future<void> syncHomeWidget() async {
    final user = userRepo.getUser();
    final todayPts = txRepo.getTodayEarnedPoints().clamp(0.0, double.infinity);
    await WidgetSyncService.updateWidget(user, todayPoints: todayPts);
  }

  Future<void> rescheduleNotifications() async {
    final user = userRepo.getUser();
    if (!user.notificationsEnabled) {
      await notificationService.cancelAll();
      return;
    }
    final recent = activityRepo.getRecentActivities(30);
    final quests = questRepo
        .getAllQuests()
        .where((q) => !q.isCompleted && !q.isClaimed)
        .toList();
    final rewards = rewardRepo.getActiveRewards();
    final hasLoggedToday =
        activityRepo.getTodayActivities().any((a) => a.points > 0);

    await notificationService.rescheduleAll(
      user: user,
      recentActivities: recent,
      quests: quests,
      rewards: rewards,
      hasLoggedToday: hasLoggedToday,
    );
  }

  // ─── Helpers ───────────────────────────────────────────────────────────────

  void _grantBonusPoints(double amount, String label) {
    if (amount <= 0) return;
    database.runInTransaction(() {
      final now = DateTime.now();
      final user = userRepo.getUser();
      userRepo.saveUser(
        user.copyWith(
          pointBalance: user.pointBalance + amount,
          xp: user.xp + amount,
          updatedAt: now,
        ),
        touchUpdatedAt: false,
      );
      txRepo.saveTransaction(
        Transaction(
          type: TransactionType.earn,
          amount: amount,
          label: label,
          date: now,
        ),
      );
    });
  }

  void emitDomain(AppDomainEvent event) {
    if (!_domainController.isClosed) {
      _domainController.add(event);
    }
  }

  void emitFullRefresh() => emitDomain(const FullRefreshEvent());

  void dispose() {
    _domainController.close();
    _uiController.close();
  }
}
