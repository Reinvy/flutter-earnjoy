import 'package:earnjoy/data/local/transaction_runner.dart';
import 'package:earnjoy/data/models/reward.dart';
import 'package:earnjoy/data/models/transaction.dart';
import 'package:earnjoy/data/models/user.dart';
import 'package:earnjoy/domain/services/reward_service.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes/fake_repositories.dart';

void main() {
  late FakeUserRepository userRepo;
  late FakeRewardRepository rewardRepo;
  late FakeTransactionRepository txRepo;
  late RewardService service;

  setUp(() {
    userRepo = FakeUserRepository(
      initial: User(id: 1, pointBalance: 1000, monthlyBudget: 500),
    );
    rewardRepo = FakeRewardRepository();
    txRepo = FakeTransactionRepository();
    service = RewardService(
      txRunner: const PassthroughTransactionRunner(),
      rewardRepo: rewardRepo,
      txRepo: txRepo,
      userRepo: userRepo,
    );
  });

  group('RewardService', () {
    test('blocks redeem when redeemedThisMonth + cost exceeds monthlyBudget', () {
      txRepo.saveTransaction(
        Transaction(type: TransactionType.redeem, amount: 300, label: 'Kopi'),
      );
      final reward = service.addReward(name: 'Bioskop', pointCost: 250);

      expect(
        service.getRedeemBlockReason(reward, userRepo.getUser()),
        RewardRedeemBlockReason.monthlyBudgetExceeded,
      );
      expect(service.redeemReward(reward.id), isNull);
    });

    test('blocks limited reward once monthlyLimit is reached', () {
      userRepo.saveUser(userRepo.getUser().copyWith(monthlyBudget: 0));
      final reward = service.addReward(
        name: 'Bioskop',
        pointCost: 200,
        recurrenceType: RecurrenceType.limited,
        monthlyLimit: 1,
      );

      expect(service.redeemReward(reward.id), isNotNull);
      final refreshed = rewardRepo.getReward(reward.id)!;
      expect(
        service.getRedeemBlockReason(refreshed, userRepo.getUser()),
        RewardRedeemBlockReason.monthlyLimitReached,
      );
    });

    test('blocks recurring reward during cooldown', () {
      userRepo.saveUser(userRepo.getUser().copyWith(monthlyBudget: 0));
      final reward = service.addReward(
        name: 'Kopi',
        pointCost: 100,
        recurrenceType: RecurrenceType.recurring,
        recurrenceIntervalDays: 7,
      );

      expect(service.redeemReward(reward.id), isNotNull);
      final refreshed = rewardRepo.getReward(reward.id)!;
      expect(
        service.getRedeemBlockReason(refreshed, userRepo.getUser()),
        RewardRedeemBlockReason.recurringCooldown,
      );
    });

    test('blocks scheduled reward until target date arrives', () {
      userRepo.saveUser(userRepo.getUser().copyWith(monthlyBudget: 0));
      final reward = service.addReward(
        name: 'Hadiah Ultah',
        pointCost: 100,
        scheduledFor: DateTime.now().add(const Duration(days: 5)),
      );
      expect(
        service.getRedeemBlockReason(reward, userRepo.getUser()),
        RewardRedeemBlockReason.scheduledInFuture,
      );
    });

    test('rename updates historical redeem transaction labels and unarchive restores reward', () {
      final reward = service.addReward(name: 'Kopi Lama', pointCost: 100);
      txRepo.saveTransaction(
        Transaction(
          type: TransactionType.redeem,
          amount: 100,
          label: 'Kopi Lama',
        ),
      );
      service.updateReward(
        reward.copyWith(name: 'Kopi Baru'),
        previousName: 'Kopi Lama',
      );
      expect(txRepo.getMonthlyRedeemCountByLabel('Kopi Baru'), 1);

      service.archiveReward(reward.id);
      expect(service.getArchivedRewards().length, 1);
      service.unarchiveReward(reward.id);
      expect(service.getArchivedRewards(), isEmpty);
      expect(service.getRewards().length, 1);
    });
  });
}
