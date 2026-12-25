import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:earnjoy/app/app_coordinator.dart';
import 'package:earnjoy/app/app_router.dart';
import 'package:earnjoy/core/theme.dart';
import 'package:earnjoy/data/remote/supabase_service.dart';
import 'package:earnjoy/features/home/providers/activity_provider.dart';
import 'package:earnjoy/features/home/providers/event_provider.dart';
import 'package:earnjoy/features/home/providers/quest_provider.dart';
import 'package:earnjoy/features/home/providers/user_provider.dart';
import 'package:earnjoy/features/insights/providers/insights_provider.dart';
import 'package:earnjoy/features/insights/providers/wellbeing_provider.dart';
import 'package:earnjoy/features/profile/providers/auth_provider.dart';
import 'package:earnjoy/features/profile/providers/badge_provider.dart';
import 'package:earnjoy/features/profile/providers/notification_provider.dart';
import 'package:earnjoy/features/profile/providers/sync_provider.dart';
import 'package:earnjoy/features/rewards/providers/reward_provider.dart';
import 'package:earnjoy/features/routines/providers/habit_stack_provider.dart';
import 'package:earnjoy/features/seasons/providers/season_provider.dart';
import 'package:earnjoy/features/social/providers/social_provider.dart';

class EarnJoyApp extends StatelessWidget {
  final AppCoordinator coordinator;
  final SupabaseService supabaseService;

  const EarnJoyApp({
    super.key,
    required this.coordinator,
    required this.supabaseService,
  });

  @override
  Widget build(BuildContext context) {
    // 100% ChangeNotifierProvider murni — NOL ProxyProvider!
    return MultiProvider(
      providers: [
        Provider<AppCoordinator>.value(value: coordinator),
        Provider<SupabaseService>.value(value: supabaseService),
        ChangeNotifierProvider(create: (_) => AuthProvider(supabaseService)),
        ChangeNotifierProvider(create: (_) => SyncProvider(coordinator)),
        ChangeNotifierProvider(create: (_) => UserProvider(coordinator)),
        ChangeNotifierProvider(create: (_) => EventProvider(coordinator)),
        ChangeNotifierProvider(create: (_) => SeasonProvider(coordinator)),
        ChangeNotifierProvider(create: (_) => BadgeProvider(coordinator)),
        ChangeNotifierProvider(create: (_) => QuestProvider(coordinator)),
        ChangeNotifierProvider(create: (_) => RewardProvider(coordinator)),
        ChangeNotifierProvider(create: (_) => ActivityProvider(coordinator)),
        ChangeNotifierProvider(create: (_) => HabitStackProvider(coordinator)),
        ChangeNotifierProvider(create: (_) => InsightsProvider(coordinator)),
        ChangeNotifierProvider(create: (_) => WellbeingProvider(coordinator)),
        ChangeNotifierProvider(
          create: (_) => NotificationProvider(coordinator),
        ),
        ChangeNotifierProvider(create: (_) => SocialProvider(coordinator)),
      ],
      child: MaterialApp(
        title: 'EarnJoy',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        home: const RootRouter(),
      ),
    );
  }
}
