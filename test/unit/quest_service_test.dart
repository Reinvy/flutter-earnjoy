import 'package:earnjoy/data/models/activity.dart';
import 'package:earnjoy/data/models/category.dart';
import 'package:earnjoy/data/models/user.dart';
import 'package:earnjoy/domain/services/quest_service.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes/fake_repositories.dart';

void main() {
  test('QuestService generates 3 daily + 2 weekly quests and evaluates all conditions', () {
    final questRepo = FakeQuestRepository();
    final activityRepo = FakeActivityRepository();
    final service = QuestService(
      questRepo: questRepo,
      activityRepo: activityRepo,
    );

    final user = User(
      id: 1,
      streak: 3,
      selectedGoalsJson: '["Work"]',
    );
    service.ensureQuests(user: user);

    expect(service.getActiveDailyQuests().length, 3);
    expect(service.getActiveWeeklyQuests().length, 2);

    final work = Category(id: 1, name: 'Work', weight: 1.3, icon: 'work');
    final health = Category(id: 2, name: 'Health', weight: 1.1, icon: 'fitness_center');

    final a1 = Activity(title: 'Coding', durationMinutes: 60, points: 150)
      ..category.targetId = 1
      ..category.target = work;
    final a2 = Activity(title: 'Gym', durationMinutes: 45, points: 100)
      ..category.targetId = 2
      ..category.target = health;
    activityRepo.saveActivity(a1);
    activityRepo.saveActivity(a2);

    final eval = service.evaluateAll(user);
    // Semua 3 daily quests (log_count=1, point_target=200, category_combo=2)
    // + weekly streak quest (target=3) harus selesai!
    expect(eval.justCompleted.length, 4);

    for (final q in eval.justCompleted) {
      service.markClaimed(q);
      expect(q.isClaimed, isTrue);
      expect(q.displayProgress, 1.0);
    }

    expect(service.getActiveDailyQuests(), isEmpty);
    expect(service.getActiveWeeklyQuests().length, 1);
  });
}
