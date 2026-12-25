import 'package:earnjoy/core/utils/id_generator.dart';
import 'package:earnjoy/data/local/repositories/activity_repository.dart';
import 'package:earnjoy/data/local/repositories/badge_repository.dart';
import 'package:earnjoy/data/local/repositories/quest_repository.dart';
import 'package:earnjoy/data/local/repositories/reward_repository.dart';
import 'package:earnjoy/data/local/repositories/user_repository.dart';
import 'package:earnjoy/data/models/activity.dart';
import 'package:earnjoy/data/models/reward.dart';
import 'package:earnjoy/data/remote/cloud_sync_gateway.dart';

/// Orkestrator sinkronisasi offline-first dengan resolusi konflik last-write-wins.
///
/// Penting: setiap entitas lokal diberi UUID v4 `cloudId` dan disimpan ke lokal
/// **sebelum** dikirim ke cloud sehingga sync berulang tidak pernah menduplikasi data.
class SyncService {
  final CloudSyncGateway _gateway;
  final UserRepository _userRepo;
  final ActivityRepository _activityRepo;
  final RewardRepository _rewardRepo;
  final QuestRepository _questRepo;
  final BadgeRepository _badgeRepo;

  SyncService({
    required CloudSyncGateway gateway,
    required UserRepository userRepo,
    required ActivityRepository activityRepo,
    required RewardRepository rewardRepo,
    required QuestRepository questRepo,
    required BadgeRepository badgeRepo,
  })  : _gateway = gateway,
        _userRepo = userRepo,
        _activityRepo = activityRepo,
        _rewardRepo = rewardRepo,
        _questRepo = questRepo,
        _badgeRepo = badgeRepo;

  bool _isSyncing = false;
  DateTime? _lastSyncAt;
  String? _error;

  bool get isSyncing => _isSyncing;
  DateTime? get lastSyncAt => _lastSyncAt;
  String? get error => _error;

  Future<bool> fullSync() async {
    if (!_gateway.isSignedIn || _isSyncing) return false;

    _isSyncing = true;
    _error = null;

    try {
      await _pushLocalData();
      await _pullAndMerge();
      _lastSyncAt = DateTime.now();
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isSyncing = false;
    }
  }

  Future<void> _pushLocalData() async {
    // 1. Pastikan User memiliki cloudId persisten
    var user = _userRepo.getUser();
    if (user.cloudId == null) {
      user = user.copyWith(cloudId: IdGenerator.uuidV4());
      _userRepo.saveUser(user, touchUpdatedAt: false);
    }

    // 2. Pastikan seluruh Activity memiliki cloudId persisten
    final activities = _activityRepo.getAllActivities();
    for (final a in activities) {
      if (a.cloudId == null) {
        a.cloudId = IdGenerator.uuidV4();
        _activityRepo.saveActivity(a);
      }
    }

    // 3. Pastikan seluruh Reward non-template (termasuk arsip) memiliki cloudId
    final rewards =
        _rewardRepo.getAllRewards().where((r) => !r.isTemplate).toList();
    for (final r in rewards) {
      if (r.cloudId == null) {
        r.cloudId = IdGenerator.uuidV4();
        _rewardRepo.saveReward(r);
      }
    }

    // 4. Pastikan seluruh Quest memiliki cloudId
    final quests = _questRepo.getAllQuests();
    for (final q in quests) {
      if (q.cloudId == null) {
        q.cloudId = IdGenerator.uuidV4();
        _questRepo.saveQuest(q);
      }
    }

    // 5. Pastikan seluruh Badge memiliki cloudId
    final badges = _badgeRepo.getAllBadges();
    for (final b in badges) {
      if (b.cloudId == null) {
        b.cloudId = IdGenerator.uuidV4();
        _badgeRepo.saveBadge(b);
      }
    }

    await _gateway.upsertUser(user);
    await _gateway.upsertActivities(activities);
    await _gateway.upsertRewards(rewards);
    await _gateway.upsertQuests(quests);
    await _gateway.upsertBadges(badges);
  }

  Future<void> _pullAndMerge() async {
    await _mergeUser();
    await _mergeActivities();
    await _mergeRewards();
    await _mergeQuests();
    await _mergeBadges();
  }

  Future<void> _mergeUser() async {
    final remote = await _gateway.fetchUser();
    if (remote == null) return;

    final local = _userRepo.getUser();
    final remoteUpdatedAt =
        DateTime.tryParse(remote['updated_at']?.toString() ?? '') ??
            DateTime(2000);

    if (remoteUpdatedAt.isAfter(local.updatedAt)) {
      _userRepo.saveUser(
        local.copyWith(
          name: remote['name'] as String? ?? local.name,
          pointBalance:
              (remote['point_balance'] as num?)?.toDouble() ?? local.pointBalance,
          streak: (remote['streak'] as num?)?.toInt() ?? local.streak,
          xp: (remote['xp'] as num?)?.toDouble() ?? local.xp,
          cloudId: remote['id'] as String? ?? local.cloudId,
          updatedAt: remoteUpdatedAt,
        ),
        touchUpdatedAt: false,
      );
    } else if (local.cloudId == null && remote['id'] != null) {
      _userRepo.saveUser(
        local.copyWith(cloudId: remote['id'] as String),
        touchUpdatedAt: false,
      );
    }
  }

  Future<void> _mergeActivities() async {
    final remoteList = await _gateway.fetchActivities();
    final localList = _activityRepo.getAllActivities();
    final localByCloudId = {
      for (final a in localList.where((a) => a.cloudId != null)) a.cloudId!: a,
    };
    final categories = _activityRepo.getAllCategories();

    for (final remote in remoteList) {
      final remoteId = remote['id'] as String?;
      if (remoteId == null) continue;
      final remoteUpdatedAt =
          DateTime.tryParse(remote['updated_at']?.toString() ?? '') ??
              DateTime(2000);
      final local = localByCloudId[remoteId];

      if (local == null) {
        final catName = remote['category_name'] as String? ?? 'Other';
        final category =
            categories.where((c) => c.name == catName).firstOrNull;
        final newActivity = Activity(
          title: remote['title'] as String? ?? '',
          durationMinutes: (remote['duration_minutes'] as num?)?.toInt() ?? 0,
          points: (remote['points'] as num?)?.toDouble() ?? 0,
          createdAt: DateTime.tryParse(remote['created_at']?.toString() ?? '') ??
              DateTime.now(),
          cloudId: remoteId,
          updatedAt: remoteUpdatedAt,
        );
        if (category != null) newActivity.category.target = category;
        _activityRepo.saveActivity(newActivity);
      } else if (remoteUpdatedAt.isAfter(local.updatedAt)) {
        final updated = local.copyWith(
          title: remote['title'] as String? ?? local.title,
          durationMinutes: (remote['duration_minutes'] as num?)?.toInt() ??
              local.durationMinutes,
          points: (remote['points'] as num?)?.toDouble() ?? local.points,
          cloudId: remoteId,
          updatedAt: remoteUpdatedAt,
        );
        _activityRepo.saveActivity(updated);
      }
    }
  }

  Future<void> _mergeRewards() async {
    final remoteList = await _gateway.fetchRewards();
    // Sertakan SELURUH reward non-template (termasuk yang terarsip!) agar tidak terduplikasi.
    final localList =
        _rewardRepo.getAllRewards().where((r) => !r.isTemplate).toList();
    final localByCloudId = {
      for (final r in localList.where((r) => r.cloudId != null)) r.cloudId!: r,
    };

    for (final remote in remoteList) {
      final remoteId = remote['id'] as String?;
      if (remoteId == null) continue;
      final remoteUpdatedAt =
          DateTime.tryParse(remote['updated_at']?.toString() ?? '') ??
              DateTime(2000);
      final local = localByCloudId[remoteId];

      if (local == null) {
        final newReward = Reward(
          name: remote['name'] as String? ?? '',
          pointCost: (remote['point_cost'] as num?)?.toDouble() ?? 0,
          status: remote['status'] as String? ?? RewardStatus.locked,
          category: remote['category'] as String? ?? RewardCategory.food,
          iconEmoji: remote['icon_emoji'] as String? ?? '🎁',
          recurrenceType:
              remote['recurrence_type'] as String? ?? RecurrenceType.once,
          timesRedeemed: (remote['times_redeemed'] as num?)?.toInt() ?? 0,
          isArchived: remote['is_archived'] as bool? ?? false,
          cloudId: remoteId,
          updatedAt: remoteUpdatedAt,
        );
        _rewardRepo.saveReward(newReward);
      } else if (remoteUpdatedAt.isAfter(local.updatedAt)) {
        final updated = local.copyWith(
          name: remote['name'] as String? ?? local.name,
          pointCost: (remote['point_cost'] as num?)?.toDouble() ?? local.pointCost,
          status: remote['status'] as String? ?? local.status,
          timesRedeemed: (remote['times_redeemed'] as num?)?.toInt() ??
              local.timesRedeemed,
          isArchived: remote['is_archived'] as bool? ?? local.isArchived,
          cloudId: remoteId,
          updatedAt: remoteUpdatedAt,
        );
        _rewardRepo.saveReward(updated);
      }
    }
  }

  Future<void> _mergeQuests() async {
    final remoteList = await _gateway.fetchQuests();
    final localList = _questRepo.getAllQuests();
    final localByCloudId = {
      for (final q in localList.where((q) => q.cloudId != null)) q.cloudId!: q,
    };

    for (final remote in remoteList) {
      final remoteId = remote['id'] as String?;
      if (remoteId == null) continue;
      final remoteUpdatedAt =
          DateTime.tryParse(remote['updated_at']?.toString() ?? '') ??
              DateTime(2000);
      final local = localByCloudId[remoteId];

      if (local != null && remoteUpdatedAt.isAfter(local.updatedAt)) {
        final updated = local.copyWith(
          isCompleted: remote['is_completed'] as bool? ?? local.isCompleted,
          progress: (remote['progress'] as num?)?.toDouble() ?? local.progress,
          cloudId: remoteId,
          updatedAt: remoteUpdatedAt,
        );
        _questRepo.saveQuest(updated);
      }
    }
  }

  Future<void> _mergeBadges() async {
    final remoteList = await _gateway.fetchBadges();
    final localByKey = {
      for (final b in _badgeRepo.getAllBadges()) b.badgeKey: b,
    };

    for (final remote in remoteList) {
      final remoteKey = remote['badge_key'] as String?;
      if (remoteKey == null) continue;

      final remoteUpdatedAt =
          DateTime.tryParse(remote['updated_at']?.toString() ?? '') ??
              DateTime(2000);
      final local = localByKey[remoteKey];

      if (local != null && remoteUpdatedAt.isAfter(local.updatedAt)) {
        final unlockedAtStr = remote['unlocked_at'] as String?;
        final updated = local.copyWith(
          isUnlocked: remote['is_unlocked'] as bool? ?? local.isUnlocked,
          unlockedAt: unlockedAtStr != null
              ? DateTime.tryParse(unlockedAtStr)
              : local.unlockedAt,
          cloudId: remote['id'] as String? ?? local.cloudId,
          updatedAt: remoteUpdatedAt,
        );
        _badgeRepo.saveBadge(updated);
      }
    }
  }
}
