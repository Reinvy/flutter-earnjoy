import 'dart:convert';

import 'package:earnjoy/data/local/repositories/activity_repository.dart';
import 'package:earnjoy/data/local/repositories/badge_repository.dart';
import 'package:earnjoy/data/local/repositories/transaction_repository.dart';
import 'package:earnjoy/data/models/badge.dart';

class BadgeService {
  final BadgeRepository _badgeRepo;
  final ActivityRepository _activityRepo;
  final TransactionRepository _txRepo;

  BadgeService({
    required BadgeRepository badgeRepo,
    required ActivityRepository activityRepo,
    required TransactionRepository txRepo,
  })  : _badgeRepo = badgeRepo,
        _activityRepo = activityRepo,
        _txRepo = txRepo;

  /// Menjamin seluruh 14 badge default tersedia di database (idempoten).
  void ensureDefaultBadges() {
    final existing = _badgeRepo.getAllBadges().map((b) => b.badgeKey).toSet();

    final defaults = <Badge>[
      // ─── Streak ───────────────────────────────────────────────────────
      Badge(
        badgeKey: 'streak_3',
        name: 'Percikan Pertama',
        description: 'Pertahankan streak selama 3 hari berturut-turut',
        icon: 'local_fire_department',
        category: 'streak',
        rarity: 1,
        conditionJson: jsonEncode({'type': 'streak', 'target': 3}),
      ),
      Badge(
        badgeKey: 'streak_7',
        name: 'Pejuang Mingguan',
        description: 'Pertahankan streak selama 7 hari berturut-turut',
        icon: 'local_fire_department',
        category: 'streak',
        rarity: 2,
        conditionJson: jsonEncode({'type': 'streak', 'target': 7}),
      ),
      Badge(
        badgeKey: 'streak_30',
        name: 'Legenda Bulanan',
        description: 'Pertahankan streak selama 30 hari berturut-turut',
        icon: 'crown',
        category: 'streak',
        rarity: 4,
        conditionJson: jsonEncode({'type': 'streak', 'target': 30}),
      ),

      // ─── Volume ───────────────────────────────────────────────────────
      Badge(
        badgeKey: 'first_step',
        name: 'Langkah Pertama',
        description: 'Catat aktivitas pertamamu di EarnJoy',
        icon: 'emoji_events',
        category: 'volume',
        rarity: 1,
        conditionJson: jsonEncode({'type': 'log_count', 'target': 1}),
      ),
      Badge(
        badgeKey: 'consistent_25',
        name: 'Konsisten',
        description: 'Catat total 25 aktivitas',
        icon: 'bolt',
        category: 'volume',
        rarity: 2,
        conditionJson: jsonEncode({'type': 'log_count', 'target': 25}),
      ),
      Badge(
        badgeKey: 'centurion',
        name: 'Centurion',
        description: 'Catat total 100 aktivitas',
        icon: 'military_tech',
        category: 'volume',
        rarity: 3,
        conditionJson: jsonEncode({'type': 'log_count', 'target': 100}),
      ),

      // ─── Redeem ───────────────────────────────────────────────────────
      Badge(
        badgeKey: 'first_taste',
        name: 'Hadiah Pertama',
        description: 'Tukar reward pertamamu',
        icon: 'redeem',
        category: 'redeem',
        rarity: 1,
        conditionJson: jsonEncode({'type': 'redeem_count', 'target': 1}),
      ),
      Badge(
        badgeKey: 'collector',
        name: 'Kolektor',
        description: 'Tukar total 10 reward',
        icon: 'redeem',
        category: 'redeem',
        rarity: 2,
        conditionJson: jsonEncode({'type': 'redeem_count', 'target': 10}),
      ),
      Badge(
        badgeKey: 'big_spender',
        name: 'Hadiah Besar',
        description: 'Tukar 1 reward bernilai minimal 1.000 poin',
        icon: 'coins',
        category: 'redeem',
        rarity: 3,
        conditionJson: jsonEncode({'type': 'redeem_cost', 'target': 1000}),
      ),

      // ─── Level ────────────────────────────────────────────────────────
      Badge(
        badgeKey: 'level_5',
        name: 'Pencapai',
        description: 'Capai Level 5',
        icon: 'star',
        category: 'level',
        rarity: 2,
        conditionJson: jsonEncode({'type': 'level', 'target': 5}),
      ),
      Badge(
        badgeKey: 'level_10',
        name: 'Master Sejati',
        description: 'Capai Level 10',
        icon: 'crown',
        category: 'level',
        rarity: 3,
        conditionJson: jsonEncode({'type': 'level', 'target': 10}),
      ),

      // ─── Routine & Wellbeing ──────────────────────────────────────────
      Badge(
        badgeKey: 'routine_starter',
        name: 'Master Rutinitas',
        description: 'Selesaikan 1 sesi rutinitas sampai tuntas',
        icon: 'repeat',
        category: 'routine',
        rarity: 2,
        conditionJson: jsonEncode({'type': 'manual', 'key': 'routine_starter'}),
      ),
      Badge(
        badgeKey: 'self_care',
        name: 'Peduli Diri',
        description: 'Deklarasikan Hari Istirahat pertamamu',
        icon: 'heart',
        category: 'wellbeing',
        rarity: 1,
        conditionJson: jsonEncode({'type': 'manual', 'key': 'self_care'}),
      ),

      // ─── Social ───────────────────────────────────────────────────────
      Badge(
        badgeKey: 'duel_champion',
        name: 'Juara Duel',
        description: 'Menangkan Duel Mingguan melawan partner',
        icon: 'emoji_events',
        category: 'social',
        rarity: 3,
        conditionJson: jsonEncode({'type': 'manual', 'key': 'duel_champion'}),
      ),
    ];

    for (final badge in defaults) {
      if (!existing.contains(badge.badgeKey)) {
        _badgeRepo.saveBadge(badge);
      }
    }
  }

  List<Badge> evaluateActivity() {
    final totalActivities = _activityRepo.getAllActivities().length;
    return _evaluateByCondition(
      conditionType: 'log_count',
      currentValue: totalActivities.toDouble(),
    );
  }

  List<Badge> evaluateStreak(int currentStreak) {
    return _evaluateByCondition(
      conditionType: 'streak',
      currentValue: currentStreak.toDouble(),
    );
  }

  List<Badge> evaluateLevel(int currentLevel) {
    return _evaluateByCondition(
      conditionType: 'level',
      currentValue: currentLevel.toDouble(),
    );
  }

  List<Badge> evaluateRedeem(double rewardCost) {
    final unlocked = <Badge>[];
    final totalRedeems = _txRepo.getTotalRedeemCount();
    unlocked.addAll(
      _evaluateByCondition(
        conditionType: 'redeem_count',
        currentValue: totalRedeems.toDouble(),
      ),
    );
    unlocked.addAll(
      _evaluateByCondition(
        conditionType: 'redeem_cost',
        currentValue: rewardCost,
      ),
    );
    return unlocked;
  }

  Badge? tryUnlockByKey(String badgeKey) {
    final badge = _badgeRepo.getBadgeByKey(badgeKey);
    if (badge == null || badge.isUnlocked) return null;
    final now = DateTime.now();
    badge.isUnlocked = true;
    badge.unlockedAt = now;
    badge.updatedAt = now;
    _badgeRepo.saveBadge(badge);
    return badge;
  }

  List<Badge> _evaluateByCondition({
    required String conditionType,
    required double currentValue,
  }) {
    final newlyUnlocked = <Badge>[];
    final locked =
        _badgeRepo.getAllBadges().where((b) => !b.isUnlocked).toList();
    final now = DateTime.now();

    for (final badge in locked) {
      try {
        final condition = jsonDecode(badge.conditionJson) as Map<String, dynamic>;
        if (condition['type'] != conditionType) continue;
        final target = (condition['target'] as num?)?.toDouble() ?? 0.0;
        if (currentValue >= target) {
          badge.isUnlocked = true;
          badge.unlockedAt = now;
          badge.updatedAt = now;
          _badgeRepo.saveBadge(badge);
          newlyUnlocked.add(badge);
        }
      } catch (_) {
        continue;
      }
    }

    return newlyUnlocked;
  }
}
