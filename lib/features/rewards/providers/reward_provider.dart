import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:earnjoy/app/app_coordinator.dart';
import 'package:earnjoy/data/models/reward.dart';
import 'package:earnjoy/domain/services/reward_service.dart';

class RewardProvider extends ChangeNotifier {
  final AppCoordinator _coordinator;
  StreamSubscription<AppDomainEvent>? _sub;

  List<Reward> _rewards = [];
  List<Reward> _archivedRewards = [];
  List<Reward> _templateRewards = [];
  double _monthlyBudgetUsed = 0.0;
  double _monthlyBudget = 0.0;

  String? _wishlistCategoryFilter;
  String? _shopCategoryFilter;

  RewardProvider(this._coordinator) {
    _load();
    _sub = _coordinator.domainEvents.listen((event) {
      if (event is RewardChangedEvent ||
          event is UserChangedEvent ||
          event is FullRefreshEvent) {
        _load();
        notifyListeners();
      }
    });
  }

  List<Reward> get rewards => List.unmodifiable(_rewards);
  List<Reward> get archivedRewards => List.unmodifiable(_archivedRewards);
  List<Reward> get templateRewards => List.unmodifiable(_templateRewards);
  double get monthlyBudgetUsed => _monthlyBudgetUsed;
  double get monthlyBudget => _monthlyBudget;

  String? get wishlistCategoryFilter => _wishlistCategoryFilter;
  String? get shopCategoryFilter => _shopCategoryFilter;

  List<Reward> get filteredRewards {
    if (_wishlistCategoryFilter == null) return rewards;
    return rewards
        .where((r) => r.category == _wishlistCategoryFilter)
        .toList();
  }

  List<Reward> get filteredTemplates {
    if (_shopCategoryFilter == null) return templateRewards;
    return templateRewards
        .where((r) => r.category == _shopCategoryFilter)
        .toList();
  }

  Set<String> get addedTemplateNames =>
      _rewards.map((r) => r.name.toLowerCase()).toSet();

  int get readyCount {
    final user = _coordinator.userRepo.getUser();
    return _rewards
        .where((r) => _coordinator.rewardService.canRedeem(r, user))
        .length;
  }

  void _load() {
    _rewards = _coordinator.rewardService.getRewards();
    _archivedRewards = _coordinator.rewardService.getArchivedRewards();
    _templateRewards = _coordinator.rewardService.getTemplateRewards();
    _monthlyBudgetUsed = _coordinator.rewardService.monthlyBudgetUsed();
    _monthlyBudget = _coordinator.userRepo.getUser().monthlyBudget;
  }

  void setWishlistCategoryFilter(String? category) {
    _wishlistCategoryFilter = category;
    notifyListeners();
  }

  void setShopCategoryFilter(String? category) {
    _shopCategoryFilter = category;
    notifyListeners();
  }

  RewardRedeemBlockReason getBlockReason(Reward reward) {
    final user = _coordinator.userRepo.getUser();
    return _coordinator.rewardService.getRedeemBlockReason(reward, user);
  }

  bool canRedeem(Reward reward) =>
      getBlockReason(reward) == RewardRedeemBlockReason.none;

  int monthlyRedeemCount(Reward reward) =>
      _coordinator.rewardService.monthlyRedeemCountForReward(reward);

  Reward addReward({
    required String name,
    required double pointCost,
    String category = RewardCategory.food,
    String iconEmoji = '🎁',
    String recurrenceType = RecurrenceType.once,
    int? recurrenceIntervalDays,
    int? monthlyLimit,
    DateTime? scheduledFor,
  }) {
    final reward = _coordinator.rewardService.addReward(
      name: name,
      pointCost: pointCost,
      category: category,
      iconEmoji: iconEmoji,
      recurrenceType: recurrenceType,
      recurrenceIntervalDays: recurrenceIntervalDays,
      monthlyLimit: monthlyLimit,
      scheduledFor: scheduledFor,
    );
    _load();
    notifyListeners();
    return reward;
  }

  bool updateReward(Reward updated, {required String previousName}) {
    final ok = _coordinator.rewardService
        .updateReward(updated, previousName: previousName);
    if (ok) {
      _load();
      notifyListeners();
    }
    return ok;
  }

  Reward addFromTemplate(Reward template) {
    final reward = _coordinator.rewardService.addRewardFromTemplate(template);
    _load();
    notifyListeners();
    return reward;
  }

  Reward? redeem(int rewardId) => _coordinator.redeemReward(rewardId);

  bool deleteReward(int id) {
    final ok = _coordinator.rewardService.deleteReward(id);
    if (ok) {
      _load();
      notifyListeners();
    }
    return ok;
  }

  bool archiveReward(int id) {
    final ok = _coordinator.rewardService.archiveReward(id);
    if (ok) {
      _load();
      notifyListeners();
    }
    return ok;
  }

  bool unarchiveReward(int id) {
    final ok = _coordinator.rewardService.unarchiveReward(id);
    if (ok) {
      _load();
      notifyListeners();
    }
    return ok;
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
