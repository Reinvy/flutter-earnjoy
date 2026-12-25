import 'dart:convert';

import 'package:earnjoy/core/utils/date_utils.dart';
import 'package:earnjoy/data/local/repositories/activity_repository.dart';
import 'package:earnjoy/data/local/repositories/reward_repository.dart';
import 'package:earnjoy/data/local/repositories/transaction_repository.dart';
import 'package:earnjoy/data/local/repositories/user_repository.dart';
import 'package:earnjoy/data/models/streak_record.dart';

abstract class AnalyticsRepository {
  Map<DateTime, double> getHeatmapData({int days = 365});
  List<Map<String, dynamic>> getPointTrendByDay(int days);
  Map<String, double> getCategoryDistribution(String period);
  Map<int, double> getHourlyProductivity();
  List<StreakRecord> getStreakHistory();
  Map<DateTime, Map<String, double>> getGoalVsActual({int days = 28});
  void setDailyPointTarget(double target);
  String exportJson();
}

class DefaultAnalyticsRepository implements AnalyticsRepository {
  final UserRepository _userRepo;
  final ActivityRepository _activityRepo;
  final RewardRepository _rewardRepo;
  final TransactionRepository _txRepo;

  DefaultAnalyticsRepository({
    required UserRepository userRepo,
    required ActivityRepository activityRepo,
    required RewardRepository rewardRepo,
    required TransactionRepository txRepo,
  })  : _userRepo = userRepo,
        _activityRepo = activityRepo,
        _rewardRepo = rewardRepo,
        _txRepo = txRepo;

  @override
  Map<DateTime, double> getHeatmapData({int days = 365}) {
    final now = DateTime.now();
    final start = AppDateUtils.startOfDay(now.subtract(Duration(days: days)));
    final txs = _txRepo.getTransactionsInRange(start, now);

    final Map<DateTime, double> result = {};
    for (final t in txs) {
      if (!t.isEarn) continue;
      final day = AppDateUtils.dateOnly(t.date);
      result[day] = (result[day] ?? 0.0) + t.amount;
    }
    return result;
  }

  /// Single-pass O(N): heatmap dihitung SEKALI di luar loop.
  @override
  List<Map<String, dynamic>> getPointTrendByDay(int days) {
    final now = DateTime.now();
    final heatmap = getHeatmapData(days: days + 1);
    final List<Map<String, dynamic>> result = [];

    for (int i = days - 1; i >= 0; i--) {
      final dayKey = AppDateUtils.dateOnly(now.subtract(Duration(days: i)));
      final points = (heatmap[dayKey] ?? 0.0).clamp(0.0, double.infinity);
      result.add({'day': dayKey, 'points': points, 'index': days - 1 - i});
    }
    return result;
  }

  @override
  Map<String, double> getCategoryDistribution(String period) {
    final now = DateTime.now();
    final start = switch (period) {
      'week' => AppDateUtils.startOfDay(now.subtract(const Duration(days: 6))),
      'month' => AppDateUtils.startOfDay(now.subtract(const Duration(days: 29))),
      _ => DateTime(2000),
    };

    final activities = _activityRepo.getActivitiesInRange(start, now);
    final Map<String, double> result = {};
    for (final a in activities) {
      final catName = a.category.target?.name ?? 'Other';
      result[catName] = (result[catName] ?? 0.0) + a.durationMinutes;
    }
    return result;
  }

  @override
  Map<int, double> getHourlyProductivity() {
    final activities = _activityRepo.getAllActivities();
    final Map<int, List<double>> hourPoints = {};

    for (final a in activities) {
      if (a.points <= 0) continue;
      final hour = a.createdAt.hour;
      hourPoints.putIfAbsent(hour, () => []).add(a.points);
    }

    return hourPoints.map(
      (hour, pts) => MapEntry(
        hour,
        pts.isEmpty ? 0.0 : pts.reduce((a, b) => a + b) / pts.length,
      ),
    );
  }

  @override
  List<StreakRecord> getStreakHistory() {
    final activities = _activityRepo
        .getAllActivities()
        .where((a) => a.points > 0)
        .toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

    if (activities.isEmpty) return [];

    final uniqueDays = <DateTime>{};
    for (final a in activities) {
      uniqueDays.add(AppDateUtils.dateOnly(a.createdAt));
    }
    final sortedDays = uniqueDays.toList()..sort();
    if (sortedDays.isEmpty) return [];

    final List<StreakRecord> records = [];
    DateTime streakStart = sortedDays.first;
    DateTime streakEnd = sortedDays.first;
    DateTime? prevStreakEnd;

    for (int i = 1; i < sortedDays.length; i++) {
      final diff = AppDateUtils.calendarDaysBetween(streakEnd, sortedDays[i]);
      if (diff == 1) {
        streakEnd = sortedDays[i];
      } else {
        final days =
            AppDateUtils.calendarDaysBetween(streakStart, streakEnd) + 1;
        final isComeback = prevStreakEnd != null &&
            AppDateUtils.calendarDaysBetween(prevStreakEnd, streakStart) >= 7;
        records.add(
          StreakRecord(
            days: days,
            startDate: streakStart,
            endDate: streakEnd,
            isComeback: isComeback,
          ),
        );
        prevStreakEnd = streakEnd;
        streakStart = sortedDays[i];
        streakEnd = sortedDays[i];
      }
    }

    final days = AppDateUtils.calendarDaysBetween(streakStart, streakEnd) + 1;
    final isComeback = prevStreakEnd != null &&
        AppDateUtils.calendarDaysBetween(prevStreakEnd, streakStart) >= 7;
    records.add(
      StreakRecord(
        days: days,
        startDate: streakStart,
        endDate: streakEnd,
        isComeback: isComeback,
      ),
    );

    return records.reversed.toList();
  }

  @override
  Map<DateTime, Map<String, double>> getGoalVsActual({int days = 28}) {
    final target = _userRepo.getUser().dailyPointTarget;
    final heatmap = getHeatmapData(days: days + 1);
    final now = DateTime.now();
    final Map<DateTime, Map<String, double>> result = {};

    for (int i = days - 1; i >= 0; i--) {
      final dayKey = AppDateUtils.dateOnly(now.subtract(Duration(days: i)));
      result[dayKey] = {
        'actual': (heatmap[dayKey] ?? 0.0).clamp(0.0, double.infinity),
        'target': target,
      };
    }
    return result;
  }

  @override
  void setDailyPointTarget(double target) {
    final user = _userRepo.getUser();
    _userRepo.saveUser(user.copyWith(dailyPointTarget: target.clamp(50.0, 1000.0)));
  }

  @override
  String exportJson() {
    final user = _userRepo.getUser();
    final activities = _activityRepo.getAllActivities();
    final rewards = _rewardRepo.getAllRewards().where((r) => !r.isTemplate).toList();
    final transactions = _txRepo.getAllTransactions();

    final data = {
      'exportedAt': DateTime.now().toIso8601String(),
      'user': {
        'name': user.name,
        'pointBalance': user.pointBalance,
        'streak': user.streak,
        'xp': user.xp,
        'monthlyBudget': user.monthlyBudget,
        'dailyPointTarget': user.dailyPointTarget,
        'burnoutScore': user.burnoutScore,
        'adjustmentFactor': user.adjustmentFactor,
        'disciplineScore': user.disciplineScore,
        'income': user.income,
        'rewardPercentage': user.rewardPercentage,
        'onboardingDone': user.onboardingDone,
      },
      'activities': activities
          .map(
            (a) => {
              'title': a.title,
              'category': a.category.target?.name ?? 'Unknown',
              'durationMinutes': a.durationMinutes,
              'points': a.points,
              'createdAt': a.createdAt.toIso8601String(),
            },
          )
          .toList(),
      'rewards': rewards
          .map(
            (r) => {
              'name': r.name,
              'pointCost': r.pointCost,
              'category': r.category,
              'status': r.status,
              'recurrenceType': r.recurrenceType,
              'timesRedeemed': r.timesRedeemed,
              'isArchived': r.isArchived,
            },
          )
          .toList(),
      'transactions': transactions
          .map(
            (t) => {
              'type': t.type,
              'amount': t.amount,
              'label': t.label,
              'date': t.date.toIso8601String(),
            },
          )
          .toList(),
    };

    return const JsonEncoder.withIndent('  ').convert(data);
  }
}
