import 'package:earnjoy/core/utils/to_one_helpers.dart';
import 'package:earnjoy/data/local/transaction_runner.dart';
import 'package:earnjoy/data/models/category.dart';
import 'package:earnjoy/data/models/user.dart';
import 'package:earnjoy/domain/services/activity_service.dart';
import 'package:earnjoy/domain/services/event_service.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes/fake_repositories.dart';

void main() {
  late FakeUserRepository userRepo;
  late FakeActivityRepository activityRepo;
  late FakeTransactionRepository txRepo;
  late FakeSeasonEventRepository seasonEventRepo;
  late ActivityService service;
  late Category work;
  late Category doomscroll;

  setUp(() {
    userRepo = FakeUserRepository(initial: User(id: 1, pointBalance: 100, xp: 100, streak: 0));
    activityRepo = FakeActivityRepository();
    txRepo = FakeTransactionRepository();
    seasonEventRepo = FakeSeasonEventRepository();
    work = Category(id: 1, name: 'Work', weight: 1.3, isNegative: false, icon: 'work');
    doomscroll = Category(id: 2, name: 'Doomscroll', weight: 1.0, isNegative: true, icon: 'phone_android');
    activityRepo.categories.addAll([work, doomscroll]);

    service = ActivityService(
      txRunner: const PassthroughTransactionRunner(),
      activityRepo: activityRepo,
      txRepo: txRepo,
      userRepo: userRepo,
      eventService: EventService(seasonEventRepo),
    );
  });

  group('ActivityService', () {
    test('positive activity increments balance, XP, and starts streak', () {
      final result = service.logActivity(
        title: 'Deep Work',
        categoryId: work.id,
        durationMinutes: 60,
      );
      expect(result, isNotNull);
      expect(result!.isNegative, isFalse);
      expect(result.points, closeTo(78.0, 0.001));
      expect(userRepo.getUser().pointBalance, closeTo(178.0, 0.001));
      expect(userRepo.getUser().xp, closeTo(178.0, 0.001));
      expect(userRepo.getUser().streak, 1);
      expect(result.activity.category.safeTargetId((c) => c.id), work.id);
    });

    test('negative activity deducts balance WITHOUT incrementing streak or lowering XP', () {
      final result = service.logActivity(
        title: 'Scroll Sosmed',
        categoryId: doomscroll.id,
        durationMinutes: 30,
      );
      expect(result, isNotNull);
      expect(result!.isNegative, isTrue);
      expect(result.points, -30.0);
      expect(userRepo.getUser().pointBalance, 70.0);
      expect(userRepo.getUser().xp, 100.0);
      expect(userRepo.getUser().streak, 0);
    });

    test('deleteActivity rolls back balance and XP atomically', () {
      final logged = service.logActivity(
        title: 'Focus',
        categoryId: work.id,
        durationMinutes: 30,
      )!;
      expect(activityRepo.getAllActivities().length, 1);

      final deleted = service.deleteActivity(logged.activity.id);
      expect(deleted, isTrue);
      expect(activityRepo.getAllActivities(), isEmpty);
      expect(userRepo.getUser().pointBalance, closeTo(100.0, 0.001));
      expect(userRepo.getUser().xp, closeTo(100.0, 0.001));
    });
  });
}
