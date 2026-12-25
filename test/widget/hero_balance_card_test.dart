import 'package:earnjoy/core/theme.dart';
import 'package:earnjoy/features/home/widgets/hero_balance_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('HeroBalanceCard renders balance, tier, daily target, and XP', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(useGoogleFonts: false),
        home: const Scaffold(
          body: HeroBalanceCard(
            balance: 1250,
            level: 3,
            tierLabel: 'Praktisi',
            tierKey: 'Practitioner',
            xp: 1800,
            xpForNext: 3000,
            xpProgress: 0.2,
            todayEarned: 250,
            dailyTarget: 500,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('1.250'), findsOneWidget);
    expect(find.text('Lv.3 · Praktisi'), findsOneWidget);
    expect(find.text('250 / 500 pts'), findsOneWidget);
    expect(find.text('1.800 / 3.000 XP'), findsOneWidget);
  });
}
