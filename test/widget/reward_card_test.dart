import 'package:earnjoy/core/theme.dart';
import 'package:earnjoy/data/models/reward.dart';
import 'package:earnjoy/domain/services/reward_service.dart';
import 'package:earnjoy/features/rewards/widgets/reward_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget wrap(Widget child) => MaterialApp(
        theme: buildAppTheme(useGoogleFonts: false),
        home: Scaffold(body: Padding(padding: const EdgeInsets.all(16), child: child)),
      );

  testWidgets('RewardCard shows Tukar Reward when ready', (tester) async {
    final reward = Reward(name: 'Kopi Susu', pointCost: 150, iconEmoji: '☕');
    await tester.pumpWidget(
      wrap(
        RewardCard(
          reward: reward,
          userBalance: 300,
          blockReason: RewardRedeemBlockReason.none,
          onRedeem: () {},
        ),
      ),
    );
    expect(find.text('Kopi Susu'), findsOneWidget);
    expect(find.text('Tukar Reward'), findsOneWidget);
  });

  testWidgets('RewardCard displays monthly limit, cooldown, budget, and redeemed states', (tester) async {
    final limited = Reward(
      name: 'Nonton Bioskop',
      pointCost: 300,
      recurrenceType: RecurrenceType.limited,
      monthlyLimit: 2,
      timesRedeemed: 2,
    );
    await tester.pumpWidget(
      wrap(
        RewardCard(
          reward: limited,
          userBalance: 500,
          blockReason: RewardRedeemBlockReason.monthlyLimitReached,
          monthlyRedeemCount: 2,
        ),
      ),
    );
    expect(find.text('Batas bulan ini tercapai'), findsOneWidget);
    expect(find.text('Tukar Reward'), findsNothing);

    final recurring = Reward(
      name: 'Kopi Mingguan',
      pointCost: 100,
      recurrenceType: RecurrenceType.recurring,
      recurrenceIntervalDays: 7,
      lastRedeemedAt: DateTime.now().toIso8601String(),
    );
    await tester.pumpWidget(
      wrap(
        RewardCard(
          reward: recurring,
          userBalance: 500,
          blockReason: RewardRedeemBlockReason.recurringCooldown,
        ),
      ),
    );
    expect(find.textContaining('Jeda ulang:'), findsOneWidget);

    final budgetBlocked = Reward(name: 'Sepatu', pointCost: 800);
    await tester.pumpWidget(
      wrap(
        RewardCard(
          reward: budgetBlocked,
          userBalance: 1000,
          blockReason: RewardRedeemBlockReason.monthlyBudgetExceeded,
        ),
      ),
    );
    expect(find.text('Melebihi sisa budget bulanan'), findsOneWidget);

    final redeemed = Reward(
      name: 'Buku',
      pointCost: 200,
      status: RewardStatus.redeemed,
    );
    await tester.pumpWidget(
      wrap(
        RewardCard(
          reward: redeemed,
          userBalance: 200,
          blockReason: RewardRedeemBlockReason.alreadyRedeemed,
        ),
      ),
    );
    expect(find.text('Sudah Ditukar'), findsOneWidget);
  });
}
