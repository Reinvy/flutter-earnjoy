import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:earnjoy/app/app.dart';
import 'package:earnjoy/app/app_coordinator.dart';
import 'package:earnjoy/core/supabase_config.dart';
import 'package:earnjoy/data/local/objectbox_database.dart';
import 'package:earnjoy/data/local/repositories/activity_repository.dart';
import 'package:earnjoy/data/local/repositories/analytics_repository.dart';
import 'package:earnjoy/data/local/repositories/badge_repository.dart';
import 'package:earnjoy/data/local/repositories/habit_stack_repository.dart';
import 'package:earnjoy/data/local/repositories/quest_repository.dart';
import 'package:earnjoy/data/local/repositories/reward_repository.dart';
import 'package:earnjoy/data/local/repositories/season_event_repository.dart';
import 'package:earnjoy/data/local/repositories/social_repository.dart';
import 'package:earnjoy/data/local/repositories/transaction_repository.dart';
import 'package:earnjoy/data/local/repositories/user_repository.dart';
import 'package:earnjoy/data/remote/supabase_service.dart';
import 'package:earnjoy/domain/services/activity_service.dart';
import 'package:earnjoy/domain/services/badge_service.dart';
import 'package:earnjoy/domain/services/burnout_service.dart';
import 'package:earnjoy/domain/services/event_service.dart';
import 'package:earnjoy/domain/services/notification_service.dart';
import 'package:earnjoy/domain/services/quest_service.dart';
import 'package:earnjoy/domain/services/reward_service.dart';
import 'package:earnjoy/domain/services/season_service.dart';
import 'package:earnjoy/domain/services/sync_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi Supabase bila kredensial sudah dikonfigurasi
  if (SupabaseConfig.isConfigured) {
    await Supabase.initialize(
      url: SupabaseConfig.url,
      anonKey: SupabaseConfig.anonKey,
    );
  }

  // Inisialisasi database ObjectBox & seeder idempoten
  final database = ObjectBoxDatabase();
  await database.init();

  // Inisialisasi Repositories
  final userRepo = ObjectBoxUserRepository(database);
  final activityRepo = ObjectBoxActivityRepository(database);
  final rewardRepo = ObjectBoxRewardRepository(database);
  final txRepo = ObjectBoxTransactionRepository(database);
  final questRepo = ObjectBoxQuestRepository(database);
  final badgeRepo = ObjectBoxBadgeRepository(database);
  final habitStackRepo = ObjectBoxHabitStackRepository(database);
  final seasonEventRepo = ObjectBoxSeasonEventRepository(database);
  final socialRepo = ObjectBoxSocialRepository(database);
  final analyticsRepo = DefaultAnalyticsRepository(
    userRepo: userRepo,
    activityRepo: activityRepo,
    rewardRepo: rewardRepo,
    txRepo: txRepo,
  );

  // Inisialisasi Remote & Services
  final supabaseService = SupabaseService();
  final notificationService = SmartNotificationService();
  await notificationService.initialize();

  final eventService = EventService(seasonEventRepo);
  final seasonService = SeasonService(seasonEventRepo);
  const burnoutService = BurnoutService();
  final activityService = ActivityService(
    txRunner: database,
    activityRepo: activityRepo,
    txRepo: txRepo,
    userRepo: userRepo,
    eventService: eventService,
  );
  final rewardService = RewardService(
    txRunner: database,
    rewardRepo: rewardRepo,
    txRepo: txRepo,
    userRepo: userRepo,
  );
  final questService = QuestService(
    questRepo: questRepo,
    activityRepo: activityRepo,
  );
  final badgeService = BadgeService(
    badgeRepo: badgeRepo,
    activityRepo: activityRepo,
    txRepo: txRepo,
  );
  final syncService = SyncService(
    gateway: supabaseService,
    userRepo: userRepo,
    activityRepo: activityRepo,
    rewardRepo: rewardRepo,
    questRepo: questRepo,
    badgeRepo: badgeRepo,
  );

  final coordinator = AppCoordinator(
    database: database,
    userRepo: userRepo,
    activityRepo: activityRepo,
    rewardRepo: rewardRepo,
    txRepo: txRepo,
    questRepo: questRepo,
    badgeRepo: badgeRepo,
    habitStackRepo: habitStackRepo,
    seasonEventRepo: seasonEventRepo,
    socialRepo: socialRepo,
    analyticsRepo: analyticsRepo,
    activityService: activityService,
    rewardService: rewardService,
    questService: questService,
    badgeService: badgeService,
    burnoutService: burnoutService,
    seasonService: seasonService,
    eventService: eventService,
    notificationService: notificationService,
    syncService: syncService,
  );

  await coordinator.initializeStartupTasks();

  runApp(
    EarnJoyApp(
      coordinator: coordinator,
      supabaseService: supabaseService,
    ),
  );
}
