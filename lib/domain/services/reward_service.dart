import 'package:earnjoy/data/local/repositories/reward_repository.dart';
import 'package:earnjoy/data/local/repositories/transaction_repository.dart';
import 'package:earnjoy/data/local/repositories/user_repository.dart';
import 'package:earnjoy/data/local/transaction_runner.dart';
import 'package:earnjoy/data/models/reward.dart';
import 'package:earnjoy/data/models/transaction.dart';
import 'package:earnjoy/data/models/user.dart';

enum RewardRedeemBlockReason {
  none,
  alreadyRedeemed,
  insufficientBalance,
  monthlyBudgetExceeded,
  recurringCooldown,
  monthlyLimitReached,
  scheduledInFuture,
}

class RewardService {
  final TransactionRunner _txRunner;
  final RewardRepository _rewardRepo;
  final TransactionRepository _txRepo;
  final UserRepository _userRepo;

  RewardService({
    required TransactionRunner txRunner,
    required RewardRepository rewardRepo,
    required TransactionRepository txRepo,
    required UserRepository userRepo,
  })  : _txRunner = txRunner,
        _rewardRepo = rewardRepo,
        _txRepo = txRepo,
        _userRepo = userRepo;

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
    final now = DateTime.now();
    final reward = Reward(
      name: name.trim(),
      pointCost: pointCost,
      category: category,
      iconEmoji: iconEmoji,
      recurrenceType: recurrenceType,
      recurrenceIntervalDays: recurrenceIntervalDays,
      monthlyLimit: monthlyLimit,
      scheduledFor: scheduledFor,
      isTemplate: false,
      isArchived: false,
      updatedAt: now,
    );
    final id = _rewardRepo.saveReward(reward);
    return reward.copyWith(id: id);
  }

  Reward addRewardFromTemplate(Reward template) {
    return addReward(
      name: template.name,
      pointCost: template.pointCost,
      category: template.category,
      iconEmoji: template.iconEmoji,
      recurrenceType: template.recurrenceType,
      recurrenceIntervalDays: template.recurrenceIntervalDays,
      monthlyLimit: template.monthlyLimit,
    );
  }

  bool updateReward(Reward updated, {String? previousName}) {
    final existing = _rewardRepo.getReward(updated.id);
    if (existing == null) return false;
    _txRunner.runInTransaction(() {
      if (previousName != null && previousName != updated.name) {
        _txRepo.renameRedeemTransactions(previousName, updated.name);
      }
      _rewardRepo.saveReward(updated.copyWith(updatedAt: DateTime.now()));
    });
    return true;
  }

  List<Reward> getRewards() => _rewardRepo.getActiveRewards();

  List<Reward> getArchivedRewards() => _rewardRepo.getArchivedRewards();

  List<Reward> getTemplateRewards() => _rewardRepo.getTemplateRewards();

  bool deleteReward(int id) => _rewardRepo.deleteReward(id);

  bool archiveReward(int id) {
    final reward = _rewardRepo.getReward(id);
    if (reward == null) return false;
    _rewardRepo.saveReward(
      reward.copyWith(isArchived: true, updatedAt: DateTime.now()),
    );
    return true;
  }

  bool unarchiveReward(int id) {
    final reward = _rewardRepo.getReward(id);
    if (reward == null) return false;
    _rewardRepo.saveReward(
      reward.copyWith(isArchived: false, updatedAt: DateTime.now()),
    );
    return true;
  }

  bool scheduleReward(int id, DateTime? date) {
    final reward = _rewardRepo.getReward(id);
    if (reward == null) return false;
    _rewardRepo.saveReward(
      date == null
          ? reward.copyWith(clearScheduledFor: true, updatedAt: DateTime.now())
          : reward.copyWith(scheduledFor: date, updatedAt: DateTime.now()),
    );
    return true;
  }

  /// Apakah penukaran dengan biaya [cost] akan melampaui budget bulanan user.
  /// `monthlyBudget <= 0` berarti tanpa batas (unlimited).
  bool wouldExceedMonthlyBudget(User user, double cost) {
    if (user.monthlyBudget <= 0) return false;
    final used = _txRepo.getMonthlyRedeemedPoints();
    return (used + cost) > user.monthlyBudget;
  }

  int monthlyRedeemCountForReward(Reward reward) =>
      _txRepo.getMonthlyRedeemCountByLabel(reward.name);

  double monthlyBudgetUsed() => _txRepo.getMonthlyRedeemedPoints();

  RewardRedeemBlockReason getRedeemBlockReason(Reward reward, User user) {
    if (reward.recurrenceType == RecurrenceType.once && reward.isRedeemed) {
      return RewardRedeemBlockReason.alreadyRedeemed;
    }
    if (reward.isScheduledInFuture) {
      return RewardRedeemBlockReason.scheduledInFuture;
    }
    if (reward.recurrenceType == RecurrenceType.recurring &&
        !reward.isRecurringReady) {
      return RewardRedeemBlockReason.recurringCooldown;
    }
    if (reward.recurrenceType == RecurrenceType.limited) {
      final count = monthlyRedeemCountForReward(reward);
      final limit = reward.monthlyLimit ?? 1;
      if (count >= limit) {
        return RewardRedeemBlockReason.monthlyLimitReached;
      }
    }
    if (user.pointBalance < reward.pointCost) {
      return RewardRedeemBlockReason.insufficientBalance;
    }
    if (wouldExceedMonthlyBudget(user, reward.pointCost)) {
      return RewardRedeemBlockReason.monthlyBudgetExceeded;
    }
    return RewardRedeemBlockReason.none;
  }

  bool canRedeem(Reward reward, User user) =>
      getRedeemBlockReason(reward, user) == RewardRedeemBlockReason.none;

  /// Menukar reward secara atomik. Mengembalikan reward terbarui jika sukses.
  Reward? redeemReward(int rewardId) {
    final reward = _rewardRepo.getReward(rewardId);
    if (reward == null) return null;

    final user = _userRepo.getUser();
    if (!canRedeem(reward, user)) return null;

    return _txRunner.runInTransaction(() {
      final now = DateTime.now();

      _userRepo.saveUser(
        user.copyWith(
          pointBalance:
              (user.pointBalance - reward.pointCost).clamp(0.0, double.infinity),
          updatedAt: now,
        ),
        touchUpdatedAt: false,
      );

      _txRepo.saveTransaction(
        Transaction(
          type: TransactionType.redeem,
          amount: reward.pointCost,
          label: reward.name,
          date: now,
        ),
      );

      final updatedReward = reward.copyWith(
        status: reward.recurrenceType == RecurrenceType.once
            ? RewardStatus.redeemed
            : RewardStatus.locked,
        timesRedeemed: reward.timesRedeemed + 1,
        lastRedeemedAt: now.toIso8601String(),
        updatedAt: now,
      );
      _rewardRepo.saveReward(updatedReward);
      return updatedReward;
    });
  }
}
