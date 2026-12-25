import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:earnjoy/app/app_coordinator.dart';
import 'package:earnjoy/core/constants/app_strings.dart';
import 'package:earnjoy/core/utils/level_system.dart';
import 'package:earnjoy/data/models/user.dart';

class UserProvider extends ChangeNotifier {
  final AppCoordinator _coordinator;
  StreamSubscription<AppDomainEvent>? _sub;

  late User _user;
  double _totalEarnedPoints = 0.0;
  double _todayEarnedPoints = 0.0;
  int _weeklyActivitiesCount = 0;
  double _weeklyEarnedPoints = 0.0;
  int _weeklyRedeemedCount = 0;

  UserProvider(this._coordinator) {
    _load();
    _sub = _coordinator.domainEvents.listen((event) {
      if (event is UserChangedEvent ||
          event is ActivityChangedEvent ||
          event is RewardChangedEvent ||
          event is FullRefreshEvent) {
        _load();
        notifyListeners();
      }
    });
  }

  User get user => _user;

  /// Indikator pemulihan momentum (berbeda dari Skor Kelelahan overwork).
  bool get needsMomentumRecovery => _user.burnoutScore >= 3;

  int get currentLevel => LevelSystem.currentLevel(_user.xp);
  String get currentTierKey => LevelSystem.getTierName(currentLevel);
  String get currentTierLabel => AppStrings.tierLabel(currentTierKey);
  double get xpProgress => LevelSystem.getProgress(_user.xp);
  double get xpForCurrentLevel => LevelSystem.xpForCurrentLevel(currentLevel);
  double get xpForNextLevel => LevelSystem.xpForNextLevel(currentLevel);
  double get pointMultiplier => LevelSystem.getPointMultiplier(currentLevel);

  // Statistik ter-cache (nol query database di ProfileScreen/HomeScreen build)
  double get totalEarnedPoints => _totalEarnedPoints;
  double get todayEarnedPoints => _todayEarnedPoints;
  int get weeklyActivitiesCount => _weeklyActivitiesCount;
  double get weeklyEarnedPoints => _weeklyEarnedPoints;
  int get weeklyRedeemedCount => _weeklyRedeemedCount;

  void _load() {
    _user = _coordinator.userRepo.getUser();
    _totalEarnedPoints = _coordinator.txRepo.getTotalEarnedPoints();
    _todayEarnedPoints =
        _coordinator.txRepo.getTodayEarnedPoints().clamp(0.0, double.infinity);

    final weekCutoff = DateTime.now().subtract(const Duration(days: 7));
    _weeklyActivitiesCount = _coordinator.activityRepo
        .getActivitiesInRange(weekCutoff, DateTime.now())
        .length;
    _weeklyEarnedPoints = _coordinator.txRepo.getWeeklyEarnedPoints();
    _weeklyRedeemedCount = _coordinator.txRepo.getWeeklyRedeemedCount();
  }

  void refresh() {
    _load();
    notifyListeners();
  }

  Future<void> completeOnboarding({
    required String name,
    required double income,
    required double rewardPercentage,
    required double monthlyBudget,
    List<String> selectedGoals = const [],
    String dreamReward = '',
    String dreamRewardEmoji = '🎁',
    int preferredActiveHour = -1,
  }) {
    return _coordinator.completeOnboarding(
      name: name,
      income: income,
      rewardPercentage: rewardPercentage,
      monthlyBudget: monthlyBudget,
      selectedGoals: selectedGoals,
      dreamReward: dreamReward,
      dreamRewardEmoji: dreamRewardEmoji,
      preferredActiveHour: preferredActiveHour,
    );
  }

  void dismissMomentumBanner() {
    if (_user.burnoutScore <= 0) return;
    final factor =
        (1.0 + _user.disciplineScore * 0.05).clamp(0.5, 1.5);
    _user = _user.copyWith(burnoutScore: 0, adjustmentFactor: factor);
    _coordinator.userRepo.saveUser(_user);
    _coordinator.emitDomain(const UserChangedEvent());
  }

  void updateName(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _user = _user.copyWith(name: trimmed);
    _coordinator.userRepo.saveUser(_user);
    _coordinator.emitDomain(const UserChangedEvent());
  }

  void updateMonthlyBudget(double budget) {
    _user = _user.copyWith(monthlyBudget: budget.clamp(0.0, double.infinity));
    _coordinator.userRepo.saveUser(_user);
    _coordinator.emitDomain(const UserChangedEvent());
    _coordinator.emitDomain(const RewardChangedEvent());
  }

  String exportDataJson() => _coordinator.analyticsRepo.exportJson();

  Future<void> resetAllData() => _coordinator.resetAllData();

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
