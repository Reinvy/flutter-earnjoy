import 'package:earnjoy/data/models/activity.dart';
import 'package:earnjoy/data/models/category.dart';
import 'package:earnjoy/data/models/reward.dart';
import 'package:earnjoy/data/models/user.dart';
import 'package:earnjoy/domain/services/sync_service.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes/fake_repositories.dart';

void main() {
  test('SyncService assigns cloudId locally before push and never duplicates data', () async {
    final gateway = FakeCloudSyncGateway();
    final userRepo = FakeUserRepository(initial: User(id: 1, name: 'Rizky'));
    final activityRepo = FakeActivityRepository();
    final rewardRepo = FakeRewardRepository();
    final questRepo = FakeQuestRepository();
    final badgeRepo = FakeBadgeRepository();

    final work = Category(id: 1, name: 'Work', weight: 1.3, icon: 'work');
    activityRepo.categories.add(work);
    final act = Activity(title: 'Coding', durationMinutes: 60, points: 78)
      ..category.targetId = 1
      ..category.target = work;
    activityRepo.saveActivity(act);

    final archivedReward = Reward(
      name: 'Kopi Arsip',
      pointCost: 150,
      isArchived: true,
    );
    rewardRepo.saveReward(archivedReward);

    final syncService = SyncService(
      gateway: gateway,
      userRepo: userRepo,
      activityRepo: activityRepo,
      rewardRepo: rewardRepo,
      questRepo: questRepo,
      badgeRepo: badgeRepo,
    );

    // Sync pertama
    expect(await syncService.fullSync(), isTrue);
    expect(userRepo.getUser().cloudId, isNotNull);
    expect(activityRepo.getAllActivities().first.cloudId, isNotNull);
    expect(rewardRepo.getAllRewards().first.cloudId, isNotNull);

    // Sync kedua & ketiga — TIDAK boleh menduplikasi aktivitas maupun reward arsip!
    expect(await syncService.fullSync(), isTrue);
    expect(await syncService.fullSync(), isTrue);

    expect(activityRepo.getAllActivities().length, 1);
    expect(activityRepo.getAllActivities().first.category.target?.name, 'Work');
    expect(rewardRepo.getAllRewards().length, 1);
    expect(rewardRepo.getAllRewards().first.isArchived, isTrue);
  });
}
