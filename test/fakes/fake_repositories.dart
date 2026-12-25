import 'package:earnjoy/core/utils/date_utils.dart';
import 'package:earnjoy/core/utils/to_one_helpers.dart';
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
import 'package:earnjoy/data/remote/cloud_sync_gateway.dart';

class FakeUserRepository implements UserRepository {
  User user;

  FakeUserRepository({User? initial}) : user = initial ?? User(id: 1);

  @override
  User getUser() => user;

  @override
  int saveUser(User updated, {bool touchUpdatedAt = true}) {
    user = touchUpdatedAt ? updated.copyWith(updatedAt: DateTime.now()) : updated;
    if (user.id == 0) user = user.copyWith(id: 1);
    return user.id;
  }
}

class FakeActivityRepository implements ActivityRepository {
  final List<Activity> activities = [];
  final List<ActivityPreset> presets = [];
  final List<Category> categories = [];
  int _nextActivityId = 1;
  int _nextPresetId = 1;
  int _nextCatId = 1;

  @override
  int saveActivity(Activity activity) {
    if (activity.id == 0) {
      activity.id = _nextActivityId++;
      activities.add(activity);
    } else {
      final idx = activities.indexWhere((a) => a.id == activity.id);
      if (idx >= 0) {
        activities[idx] = activity;
      } else {
        activities.add(activity);
      }
    }
    return activity.id;
  }

  @override
  Activity? getActivity(int id) =>
      activities.where((a) => a.id == id).firstOrNull;

  @override
  bool deleteActivity(int id) {
    final before = activities.length;
    activities.removeWhere((a) => a.id == id);
    return activities.length < before;
  }

  @override
  List<Activity> getAllActivities() =>
      List.of(activities)..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  @override
  List<Activity> getActivitiesInRange(DateTime start, DateTime end) =>
      getAllActivities()
          .where(
            (a) =>
                !a.createdAt.isBefore(start) && !a.createdAt.isAfter(end),
          )
          .toList();

  @override
  List<Activity> getTodayActivities() =>
      getAllActivities().where((a) => AppDateUtils.isToday(a.createdAt)).toList();

  @override
  List<Activity> getRecentActivities(int limit) =>
      getAllActivities().take(limit).toList();

  @override
  Activity? getLastActivityByCategory(int categoryId) =>
      getAllActivities()
          .where((a) => a.category.safeTargetId((c) => c.id) == categoryId)
          .firstOrNull;

  @override
  int countTodayByCategory(int categoryId) => getTodayActivities()
      .where((a) => a.category.safeTargetId((c) => c.id) == categoryId)
      .length;

  @override
  bool hasActivitiesForCategory(int categoryId) => activities
      .any((a) => a.category.safeTargetId((c) => c.id) == categoryId);

  @override
  List<ActivityPreset> getAllPresets() => List.of(presets);

  @override
  ActivityPreset? getPreset(int id) =>
      presets.where((p) => p.id == id).firstOrNull;

  @override
  int savePreset(ActivityPreset preset) {
    if (preset.id == 0) {
      preset.id = _nextPresetId++;
      presets.add(preset);
    } else {
      final idx = presets.indexWhere((p) => p.id == preset.id);
      if (idx >= 0) {
        presets[idx] = preset;
      } else {
        presets.add(preset);
      }
    }
    return preset.id;
  }

  @override
  bool deletePreset(int id) {
    final before = presets.length;
    presets.removeWhere((p) => p.id == id);
    return presets.length < before;
  }

  @override
  List<Category> getAllCategories() => List.of(categories);

  @override
  Category? getCategory(int id) =>
      categories.where((c) => c.id == id).firstOrNull;

  @override
  int saveCategory(Category category) {
    if (category.id == 0) {
      category.id = _nextCatId++;
      categories.add(category);
    } else {
      final idx = categories.indexWhere((c) => c.id == category.id);
      if (idx >= 0) {
        categories[idx] = category;
      } else {
        categories.add(category);
      }
    }
    return category.id;
  }

  @override
  bool deleteCategory(int id) {
    final before = categories.length;
    categories.removeWhere((c) => c.id == id);
    return categories.length < before;
  }
}

class FakeRewardRepository implements RewardRepository {
  final List<Reward> rewards = [];
  int _nextId = 1;

  @override
  List<Reward> getAllRewards() => List.of(rewards);

  @override
  List<Reward> getActiveRewards() =>
      rewards.where((r) => !r.isTemplate && !r.isArchived).toList();

  @override
  List<Reward> getArchivedRewards() =>
      rewards.where((r) => !r.isTemplate && r.isArchived).toList();

  @override
  List<Reward> getTemplateRewards() =>
      rewards.where((r) => r.isTemplate).toList();

  @override
  Reward? getReward(int id) => rewards.where((r) => r.id == id).firstOrNull;

  @override
  int saveReward(Reward reward) {
    if (reward.id == 0) {
      reward.id = _nextId++;
      rewards.add(reward);
    } else {
      final idx = rewards.indexWhere((r) => r.id == reward.id);
      if (idx >= 0) {
        rewards[idx] = reward;
      } else {
        rewards.add(reward);
      }
    }
    return reward.id;
  }

  @override
  bool deleteReward(int id) {
    final before = rewards.length;
    rewards.removeWhere((r) => r.id == id);
    return rewards.length < before;
  }
}

class FakeTransactionRepository implements TransactionRepository {
  final List<Transaction> transactions = [];
  int _nextId = 1;

  @override
  int saveTransaction(Transaction tx) {
    if (tx.id == 0) {
      tx.id = _nextId++;
      transactions.add(tx);
    } else {
      final idx = transactions.indexWhere((t) => t.id == tx.id);
      if (idx >= 0) {
        transactions[idx] = tx;
      } else {
        transactions.add(tx);
      }
    }
    return tx.id;
  }

  @override
  bool deleteTransaction(int id) {
    final before = transactions.length;
    transactions.removeWhere((t) => t.id == id);
    return transactions.length < before;
  }

  @override
  List<Transaction> getAllTransactions() =>
      List.of(transactions)..sort((a, b) => b.date.compareTo(a.date));

  @override
  List<Transaction> getTransactionsInRange(DateTime start, DateTime end) =>
      getAllTransactions()
          .where((t) => !t.date.isBefore(start) && !t.date.isAfter(end))
          .toList();

  @override
  double getTodayEarnedPoints() => getAllTransactions()
      .where((t) => t.isEarn && AppDateUtils.isToday(t.date))
      .fold(0.0, (s, t) => s + t.amount);

  @override
  double getMonthlyRedeemedPoints() {
    final now = DateTime.now();
    return getAllTransactions()
        .where(
          (t) =>
              t.isRedeem &&
              t.date.year == now.year &&
              t.date.month == now.month,
        )
        .fold(0.0, (s, t) => s + t.amount);
  }

  @override
  int getMonthlyRedeemCountByLabel(String label) {
    final now = DateTime.now();
    return getAllTransactions()
        .where(
          (t) =>
              t.isRedeem &&
              t.label == label &&
              t.date.year == now.year &&
              t.date.month == now.month,
        )
        .length;
  }

  @override
  double getWeeklyEarnedPoints() =>
      getEarnedSince(DateTime.now().subtract(const Duration(days: 7)));

  @override
  int getWeeklyRedeemedCount() {
    final cutoff = DateTime.now().subtract(const Duration(days: 7));
    return getAllTransactions()
        .where((t) => t.isRedeem && t.date.isAfter(cutoff))
        .length;
  }

  @override
  double getTotalEarnedPoints() => getAllTransactions()
      .where((t) => t.isEarn)
      .fold(0.0, (s, t) => s + t.amount);

  @override
  int getTotalRedeemCount() =>
      transactions.where((t) => t.isRedeem).length;

  @override
  double getEarnedSince(DateTime since) => getAllTransactions()
      .where((t) => t.isEarn && !t.date.isBefore(since))
      .fold(0.0, (s, t) => s + t.amount);

  @override
  void renameRedeemTransactions(String oldLabel, String newLabel) {
    for (final tx in transactions) {
      if (tx.isRedeem && tx.label == oldLabel) {
        tx.label = newLabel;
      }
    }
  }

  @override
  Transaction? findLatestMatchingTransaction(
    String type,
    String label,
    double amount,
  ) =>
      getAllTransactions()
          .where(
            (t) =>
                t.type == type &&
                t.label == label &&
                (t.amount - amount).abs() < 0.01,
          )
          .firstOrNull;
}

class FakeQuestRepository implements QuestRepository {
  final List<Quest> quests = [];
  int _nextId = 1;

  @override
  List<Quest> getAllQuests() => List.of(quests);

  @override
  Quest? getQuest(int id) => quests.where((q) => q.id == id).firstOrNull;

  @override
  int saveQuest(Quest quest) {
    if (quest.id == 0) {
      quest.id = _nextId++;
      quests.add(quest);
    } else {
      final idx = quests.indexWhere((q) => q.id == quest.id);
      if (idx >= 0) {
        quests[idx] = quest;
      } else {
        quests.add(quest);
      }
    }
    return quest.id;
  }

  @override
  bool deleteQuest(int id) {
    final before = quests.length;
    quests.removeWhere((q) => q.id == id);
    return quests.length < before;
  }
}

class FakeBadgeRepository implements BadgeRepository {
  final List<Badge> badges = [];
  int _nextId = 1;

  @override
  List<Badge> getAllBadges() => List.of(badges);

  @override
  Badge? getBadgeByKey(String key) =>
      badges.where((b) => b.badgeKey == key).firstOrNull;

  @override
  int saveBadge(Badge badge) {
    if (badge.id == 0) {
      badge.id = _nextId++;
      badges.add(badge);
    } else {
      final idx = badges.indexWhere((b) => b.id == badge.id);
      if (idx >= 0) {
        badges[idx] = badge;
      } else {
        badges.add(badge);
      }
    }
    return badge.id;
  }
}

class FakeHabitStackRepository implements HabitStackRepository {
  final List<HabitStack> stacks = [];
  int _nextId = 1;

  @override
  List<HabitStack> getAllStacks() => List.of(stacks);

  @override
  HabitStack? getStack(int id) => stacks.where((s) => s.id == id).firstOrNull;

  @override
  int saveStack(HabitStack stack) {
    if (stack.id == 0) {
      stack.id = _nextId++;
      stacks.add(stack);
    } else {
      final idx = stacks.indexWhere((s) => s.id == stack.id);
      if (idx >= 0) {
        stacks[idx] = stack;
      } else {
        stacks.add(stack);
      }
    }
    return stack.id;
  }

  @override
  bool deleteStack(int id) {
    final before = stacks.length;
    stacks.removeWhere((s) => s.id == id);
    return stacks.length < before;
  }

  @override
  int saveStackItem(StackItem item) => item.id;
}

class FakeSeasonEventRepository implements SeasonEventRepository {
  final List<Season> seasons = [];
  final List<SeasonProgress> progresses = [];
  final List<GameEvent> events = [];
  int _nextSeasonId = 1;
  int _nextProgressId = 1;
  int _nextEventId = 1;

  @override
  Season? getActiveSeason() {
    final now = DateTime.now();
    return seasons
        .where(
          (s) => s.isActive && !s.startAt.isAfter(now) && !s.endAt.isBefore(now),
        )
        .firstOrNull;
  }

  @override
  List<Season> getAllSeasons() => List.of(seasons);

  @override
  int saveSeason(Season season) {
    if (season.id == 0) {
      season.id = _nextSeasonId++;
      seasons.add(season);
    } else {
      final idx = seasons.indexWhere((s) => s.id == season.id);
      if (idx >= 0) {
        seasons[idx] = season;
      } else {
        seasons.add(season);
      }
    }
    return season.id;
  }

  @override
  SeasonProgress? getSeasonProgress(int userId, int seasonId) => progresses
      .where(
        (p) =>
            p.user.safeTargetId((u) => u.id) == userId &&
            p.season.safeTargetId((s) => s.id) == seasonId,
      )
      .firstOrNull;

  @override
  int saveSeasonProgress(SeasonProgress progress) {
    if (progress.id == 0) {
      progress.id = _nextProgressId++;
      progresses.add(progress);
    } else {
      final idx = progresses.indexWhere((p) => p.id == progress.id);
      if (idx >= 0) {
        progresses[idx] = progress;
      } else {
        progresses.add(progress);
      }
    }
    return progress.id;
  }

  @override
  List<GameEvent> getActiveEvents() {
    final now = DateTime.now();
    return events
        .where(
          (e) => e.isActive && !e.startAt.isAfter(now) && !e.endAt.isBefore(now),
        )
        .toList();
  }

  @override
  List<GameEvent> getAllEvents() => List.of(events);

  @override
  int saveGameEvent(GameEvent event) {
    if (event.id == 0) {
      event.id = _nextEventId++;
      events.add(event);
    } else {
      final idx = events.indexWhere((e) => e.id == event.id);
      if (idx >= 0) {
        events[idx] = event;
      } else {
        events.add(event);
      }
    }
    return event.id;
  }
}

class FakeSocialRepository implements SocialRepository {
  final List<AccountabilityPartner> partners = [];
  final List<Duel> duels = [];
  final List<GroupChallenge> challenges = [];
  int _nextId = 1;

  @override
  List<AccountabilityPartner> getAllPartners() => List.of(partners);

  @override
  int savePartner(AccountabilityPartner partner) {
    if (partner.id == 0) {
      partner.id = _nextId++;
      partners.add(partner);
    } else {
      final idx = partners.indexWhere((p) => p.id == partner.id);
      if (idx >= 0) partners[idx] = partner;
    }
    return partner.id;
  }

  @override
  bool deletePartner(int id) {
    final before = partners.length;
    partners.removeWhere((p) => p.id == id);
    return partners.length < before;
  }

  @override
  List<Duel> getAllDuels() => List.of(duels);

  @override
  Duel? getActiveDuel() =>
      duels.where((d) => d.status == DuelStatus.active).firstOrNull;

  @override
  List<Duel> getCompletedDuels() =>
      duels.where((d) => d.status != DuelStatus.active).toList();

  @override
  int saveDuel(Duel duel) {
    if (duel.id == 0) {
      duel.id = _nextId++;
      duels.add(duel);
    } else {
      final idx = duels.indexWhere((d) => d.id == duel.id);
      if (idx >= 0) duels[idx] = duel;
    }
    return duel.id;
  }

  @override
  bool deleteDuel(int id) {
    final before = duels.length;
    duels.removeWhere((d) => d.id == id);
    return duels.length < before;
  }

  @override
  List<GroupChallenge> getAllGroupChallenges() => List.of(challenges);

  @override
  GroupChallenge? getActiveGroupChallenge() => challenges
      .where((c) => c.status == GroupChallengeStatus.active)
      .firstOrNull;

  @override
  int saveGroupChallenge(GroupChallenge challenge) {
    if (challenge.id == 0) {
      challenge.id = _nextId++;
      challenges.add(challenge);
    } else {
      final idx = challenges.indexWhere((c) => c.id == challenge.id);
      if (idx >= 0) challenges[idx] = challenge;
    }
    return challenge.id;
  }

  @override
  bool deleteGroupChallenge(int id) {
    final before = challenges.length;
    challenges.removeWhere((c) => c.id == id);
    return challenges.length < before;
  }
}

class FakeCloudSyncGateway implements CloudSyncGateway {
  @override
  bool isSignedIn = true;

  Map<String, dynamic>? remoteUser;
  final Map<String, Map<String, dynamic>> remoteActivities = {};
  final Map<String, Map<String, dynamic>> remoteRewards = {};
  final Map<String, Map<String, dynamic>> remoteQuests = {};
  final Map<String, Map<String, dynamic>> remoteBadges = {};

  @override
  Future<void> upsertUser(User user) async {
    remoteUser = {
      'id': user.cloudId,
      'name': user.name,
      'point_balance': user.pointBalance,
      'streak': user.streak,
      'xp': user.xp,
      'updated_at': user.updatedAt.toIso8601String(),
    };
  }

  @override
  Future<Map<String, dynamic>?> fetchUser() async => remoteUser;

  @override
  Future<void> upsertActivities(List<Activity> activities) async {
    for (final a in activities) {
      remoteActivities[a.cloudId!] = {
        'id': a.cloudId,
        'title': a.title,
        'category_name': a.category.target?.name ?? 'Other',
        'duration_minutes': a.durationMinutes,
        'points': a.points,
        'created_at': a.createdAt.toIso8601String(),
        'updated_at': a.updatedAt.toIso8601String(),
      };
    }
  }

  @override
  Future<List<Map<String, dynamic>>> fetchActivities() async =>
      remoteActivities.values.toList();

  @override
  Future<void> upsertRewards(List<Reward> rewards) async {
    for (final r in rewards.where((r) => !r.isTemplate)) {
      remoteRewards[r.cloudId!] = {
        'id': r.cloudId,
        'name': r.name,
        'point_cost': r.pointCost,
        'status': r.status,
        'category': r.category,
        'icon_emoji': r.iconEmoji,
        'recurrence_type': r.recurrenceType,
        'times_redeemed': r.timesRedeemed,
        'is_archived': r.isArchived,
        'updated_at': r.updatedAt.toIso8601String(),
      };
    }
  }

  @override
  Future<List<Map<String, dynamic>>> fetchRewards() async =>
      remoteRewards.values.toList();

  @override
  Future<void> upsertQuests(List<Quest> quests) async {
    for (final q in quests) {
      remoteQuests[q.cloudId!] = {
        'id': q.cloudId,
        'title': q.title,
        'type': q.type,
        'is_completed': q.isCompleted,
        'progress': q.progress,
        'expires_at': q.expiresAt.toIso8601String(),
        'updated_at': q.updatedAt.toIso8601String(),
      };
    }
  }

  @override
  Future<List<Map<String, dynamic>>> fetchQuests() async =>
      remoteQuests.values.toList();

  @override
  Future<void> upsertBadges(List<Badge> badges) async {
    for (final b in badges) {
      remoteBadges[b.cloudId!] = {
        'id': b.cloudId,
        'badge_key': b.badgeKey,
        'is_unlocked': b.isUnlocked,
        'unlocked_at': b.unlockedAt?.toIso8601String(),
        'updated_at': b.updatedAt.toIso8601String(),
      };
    }
  }

  @override
  Future<List<Map<String, dynamic>>> fetchBadges() async =>
      remoteBadges.values.toList();
}

/// Membuat [AnalyticsRepository] berbasis fake repo di atas.
DefaultAnalyticsRepository createFakeAnalytics({
  required FakeUserRepository userRepo,
  required FakeActivityRepository activityRepo,
  required FakeRewardRepository rewardRepo,
  required FakeTransactionRepository txRepo,
}) {
  return DefaultAnalyticsRepository(
    userRepo: userRepo,
    activityRepo: activityRepo,
    rewardRepo: rewardRepo,
    txRepo: txRepo,
  );
}
