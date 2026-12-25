import 'package:earnjoy/app/app_coordinator.dart';
import 'package:earnjoy/core/theme.dart';
import 'package:earnjoy/data/local/objectbox_database.dart';
import 'package:earnjoy/data/local/transaction_runner.dart';
import 'package:earnjoy/data/models/category.dart';
import 'package:earnjoy/domain/services/activity_service.dart';
import 'package:earnjoy/domain/services/badge_service.dart';
import 'package:earnjoy/domain/services/burnout_service.dart';
import 'package:earnjoy/domain/services/event_service.dart';
import 'package:earnjoy/domain/services/notification_service.dart';
import 'package:earnjoy/domain/services/quest_service.dart';
import 'package:earnjoy/domain/services/reward_service.dart';
import 'package:earnjoy/domain/services/season_service.dart';
import 'package:earnjoy/domain/services/sync_service.dart';
import 'package:earnjoy/features/home/providers/activity_provider.dart';
import 'package:earnjoy/features/home/providers/user_provider.dart';
import 'package:earnjoy/features/onboarding/onboarding_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../fakes/fake_repositories.dart';

AppCoordinator buildTestCoordinator() {
  final userRepo = FakeUserRepository();
  final activityRepo = FakeActivityRepository();
  activityRepo.saveCategory(
    Category(name: 'Study', weight: 1.2, icon: 'menu_book'),
  );
  final rewardRepo = FakeRewardRepository();
  final txRepo = FakeTransactionRepository();
  final questRepo = FakeQuestRepository();
  final badgeRepo = FakeBadgeRepository();
  final stackRepo = FakeHabitStackRepository();
  final seasonRepo = FakeSeasonEventRepository();
  final socialRepo = FakeSocialRepository();
  final analyticsRepo = createFakeAnalytics(
    userRepo: userRepo,
    activityRepo: activityRepo,
    rewardRepo: rewardRepo,
    txRepo: txRepo,
  );
  final eventService = EventService(seasonRepo);
  final seasonService = SeasonService(seasonRepo);
  final txRunner = const PassthroughTransactionRunner();

  return AppCoordinator(
    database: ObjectBoxDatabase(),
    userRepo: userRepo,
    activityRepo: activityRepo,
    rewardRepo: rewardRepo,
    txRepo: txRepo,
    questRepo: questRepo,
    badgeRepo: badgeRepo,
    habitStackRepo: stackRepo,
    seasonEventRepo: seasonRepo,
    socialRepo: socialRepo,
    analyticsRepo: analyticsRepo,
    activityService: ActivityService(
      txRunner: txRunner,
      activityRepo: activityRepo,
      txRepo: txRepo,
      userRepo: userRepo,
      eventService: eventService,
    ),
    rewardService: RewardService(
      txRunner: txRunner,
      rewardRepo: rewardRepo,
      txRepo: txRepo,
      userRepo: userRepo,
    ),
    questService: QuestService(
      questRepo: questRepo,
      activityRepo: activityRepo,
    ),
    badgeService: BadgeService(
      badgeRepo: badgeRepo,
      activityRepo: activityRepo,
      txRepo: txRepo,
    ),
    burnoutService: const BurnoutService(),
    seasonService: seasonService,
    eventService: eventService,
    notificationService: SmartNotificationService(),
    syncService: SyncService(
      gateway: FakeCloudSyncGateway(),
      userRepo: userRepo,
      activityRepo: activityRepo,
      rewardRepo: rewardRepo,
      questRepo: questRepo,
      badgeRepo: badgeRepo,
    ),
  );
}

void main() {
  testWidgets('Onboarding supports forward and back navigation cleanly', (tester) async {
    final coordinator = buildTestCoordinator();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<AppCoordinator>.value(value: coordinator),
          ChangeNotifierProvider(create: (_) => UserProvider(coordinator)),
          ChangeNotifierProvider(create: (_) => ActivityProvider(coordinator)),
        ],
        child: MaterialApp(
          theme: buildAppTheme(useGoogleFonts: false),
          home: const OnboardingScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Mulai Pengaturan'), findsOneWidget);
    await tester.tap(find.text('Mulai Pengaturan'));
    await tester.pumpAndSettle();

    expect(find.text('Siapa kamu?'), findsOneWidget);
    expect(find.byTooltip('Kembali'), findsOneWidget);

    await tester.tap(find.byTooltip('Kembali'));
    await tester.pumpAndSettle();
    expect(find.text('Mulai Pengaturan'), findsOneWidget);

    coordinator.dispose();
  });
}
