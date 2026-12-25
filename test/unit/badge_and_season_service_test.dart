import 'package:earnjoy/data/models/activity.dart';
import 'package:earnjoy/data/models/transaction.dart';
import 'package:earnjoy/domain/services/badge_service.dart';
import 'package:earnjoy/domain/services/season_service.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes/fake_repositories.dart';

void main() {
  test('BadgeService seeds 14 badges and unlocks volume, streak, redeem, level, and manual keys', () {
    final badgeRepo = FakeBadgeRepository();
    final activityRepo = FakeActivityRepository();
    final txRepo = FakeTransactionRepository();
    final service = BadgeService(
      badgeRepo: badgeRepo,
      activityRepo: activityRepo,
      txRepo: txRepo,
    );

    service.ensureDefaultBadges();
    expect(badgeRepo.getAllBadges().length, 14);

    activityRepo.saveActivity(
      Activity(title: 'Belajar', durationMinutes: 30, points: 36),
    );
    expect(service.evaluateActivity().map((b) => b.badgeKey), contains('first_step'));
    expect(service.evaluateStreak(3).map((b) => b.badgeKey), contains('streak_3'));

    txRepo.saveTransaction(
      Transaction(type: TransactionType.redeem, amount: 1200, label: 'Gadget'),
    );
    final redeemUnlocked =
        service.evaluateRedeem(1200).map((b) => b.badgeKey).toList();
    expect(redeemUnlocked, containsAll(['first_taste', 'big_spender']));

    expect(service.evaluateLevel(5).map((b) => b.badgeKey), contains('level_5'));
    expect(service.tryUnlockByKey('routine_starter')?.isUnlocked, isTrue);
    expect(service.tryUnlockByKey('routine_starter'), isNull); // idempotent
  });

  test('SeasonService adds XP and unlocks multiple milestones in order', () {
    final repo = FakeSeasonEventRepository();
    final service = SeasonService(repo);
    final season = service.ensureActiveSeason();

    expect(service.parseMilestones(season).length, 5);

    final unlocked = service.addXpToActiveSeason(1, 600);
    expect(unlocked.map((m) => m.index).toList(), [0, 1]);
    expect(unlocked.fold<double>(0, (s, m) => s + m.bonusPoints), 150.0);

    final unlockedAgain = service.addXpToActiveSeason(1, 100);
    expect(unlockedAgain, isEmpty);
  });
}
