import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:earnjoy/app/app_coordinator.dart';
import 'package:earnjoy/core/constants.dart';
import 'package:earnjoy/core/utils/date_utils.dart';
import 'package:earnjoy/data/models/streak_record.dart';

enum InsightsPeriod { week, month, allTime }

class InsightsProvider extends ChangeNotifier {
  final AppCoordinator _coordinator;
  StreamSubscription<AppDomainEvent>? _sub;

  InsightsPeriod _period = InsightsPeriod.month;
  int _trendDays = 30;

  Map<DateTime, double> _heatmapData = {};
  List<Map<String, dynamic>> _trendData = [];
  Map<String, double> _categoryDistribution = {};
  Map<int, double> _hourlyProductivity = {};
  List<StreakRecord> _streakHistory = [];
  Map<DateTime, Map<String, double>> _goalVsActual = {};
  double _dailyPointTarget = 300.0;

  InsightsProvider(this._coordinator) {
    _load();
    _sub = _coordinator.domainEvents.listen((event) {
      if (event is ActivityChangedEvent ||
          event is UserChangedEvent ||
          event is FullRefreshEvent) {
        _load();
        notifyListeners();
      }
    });
  }

  InsightsPeriod get period => _period;
  int get trendDays => _trendDays;
  Map<DateTime, double> get heatmapData => _heatmapData;
  List<Map<String, dynamic>> get trendData => _trendData;
  Map<String, double> get categoryDistribution => _categoryDistribution;
  Map<int, double> get hourlyProductivity => _hourlyProductivity;
  List<StreakRecord> get streakHistory => _streakHistory;
  Map<DateTime, Map<String, double>> get goalVsActual => _goalVsActual;
  double get dailyPointTarget => _dailyPointTarget;

  StreakRecord? get personalRecord {
    if (_streakHistory.isEmpty) return null;
    return _streakHistory.reduce((a, b) => a.days >= b.days ? a : b);
  }

  StreakRecord? get currentStreak {
    if (_streakHistory.isEmpty) return null;
    final latest = _streakHistory.first;
    if (AppDateUtils.isToday(latest.endDate) ||
        AppDateUtils.isYesterday(latest.endDate)) {
      return latest;
    }
    return null;
  }

  double get goalAchievementRate {
    if (_goalVsActual.isEmpty) return 0.0;
    final achieved = _goalVsActual.values
        .where((v) => (v['actual'] ?? 0) >= (v['target'] ?? 1))
        .length;
    return achieved / _goalVsActual.length;
  }

  double get totalHoursLogged {
    final total = _categoryDistribution.values.fold(0.0, (sum, v) => sum + v);
    return total / 60.0;
  }

  int? get goldenHour {
    if (_hourlyProductivity.isEmpty) return null;
    return _hourlyProductivity.entries
        .reduce((a, b) => a.value >= b.value ? a : b)
        .key;
  }

  void setPeriod(InsightsPeriod p) {
    _period = p;
    _trendDays = switch (p) {
      InsightsPeriod.week => 7,
      InsightsPeriod.month => 30,
      InsightsPeriod.allTime => 90,
    };
    _load();
    notifyListeners();
  }

  void setDailyTarget(double target) {
    final clamped = target.clamp(minDailyPointTarget, maxDailyPointTarget);
    _coordinator.analyticsRepo.setDailyPointTarget(clamped);
    _dailyPointTarget = clamped;
    _goalVsActual = _coordinator.analyticsRepo.getGoalVsActual(days: 28);
    _coordinator.emitDomain(const UserChangedEvent());
    unawaited(_coordinator.syncHomeWidget());
    notifyListeners();
  }

  void refresh() {
    _load();
    notifyListeners();
  }

  void _load() {
    final periodKey = switch (_period) {
      InsightsPeriod.week => 'week',
      InsightsPeriod.month => 'month',
      InsightsPeriod.allTime => 'all',
    };

    _heatmapData = _coordinator.analyticsRepo.getHeatmapData();
    _trendData = _coordinator.analyticsRepo.getPointTrendByDay(_trendDays);
    _categoryDistribution =
        _coordinator.analyticsRepo.getCategoryDistribution(periodKey);
    _hourlyProductivity = _coordinator.analyticsRepo.getHourlyProductivity();
    _streakHistory = _coordinator.analyticsRepo.getStreakHistory();
    _goalVsActual = _coordinator.analyticsRepo.getGoalVsActual(days: 28);
    _dailyPointTarget = _coordinator.userRepo
        .getUser()
        .dailyPointTarget
        .clamp(minDailyPointTarget, maxDailyPointTarget);
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
