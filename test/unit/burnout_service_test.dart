import 'package:earnjoy/data/models/activity.dart';
import 'package:earnjoy/data/models/category.dart';
import 'package:earnjoy/domain/services/burnout_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const service = BurnoutService();

  group('BurnoutService', () {
    test('returns 0 and healthy for empty activities', () {
      expect(service.computeBurnoutScore([]), 0.0);
      expect(service.getStatus(0), BurnoutStatus.healthy);
    });

    test('does not crash when activity.category.target is null (regression)', () {
      final orphan = Activity(
        title: 'Tanpa Kategori',
        durationMinutes: 60,
        points: 50,
      );
      expect(() => service.computeBurnoutScore([orphan]), returnsNormally);
      expect(service.computeBurnoutScore([orphan]), 0.0);
    });

    test('detects high fatigue score on monotonous heavy workdays', () {
      final work = Category(
        id: 1,
        name: 'Work',
        weight: 1.3,
        isNegative: false,
        icon: 'work',
      );
      final now = DateTime.now();
      final acts = List.generate(3, (i) {
        final a = Activity(
          title: 'Overtime $i',
          durationMinutes: 540,
          points: 900,
          createdAt: now.subtract(Duration(days: i)),
        );
        a.category.targetId = 1;
        a.category.target = work;
        return a;
      });

      final score = service.computeBurnoutScore(acts);
      expect(score, greaterThan(60));
      expect(
        service.getStatus(score),
        anyOf(BurnoutStatus.fatigue, BurnoutStatus.burnout),
      );
    });
  });
}
