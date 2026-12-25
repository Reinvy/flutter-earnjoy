import 'package:earnjoy/core/constants.dart';
import 'package:earnjoy/data/models/category.dart';
import 'package:earnjoy/domain/services/point_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PointEngine', () {
    test('maxPointsPerDay is calibrated to 1000', () {
      expect(maxPointsPerDay, 1000.0);
    });

    test('calculatePoints computes duration * weight * streakBonus * adjustment', () {
      final pts = PointEngine.calculatePoints(
        categoryWeight: 1.2,
        durationMinutes: 60,
        streakDays: 2, // bonus = 1.10
        adjustmentFactor: 1.0,
      );
      expect(pts, closeTo(79.2, 0.001));
    });

    test('calculatePoints clamps negative streak and zero duration safely', () {
      expect(PointEngine.calculateStreakBonus(-5), 1.0);
      expect(
        PointEngine.calculatePoints(
          categoryWeight: 1.3,
          durationMinutes: 0,
          streakDays: 5,
        ),
        0.0,
      );
    });

    test('applyDiminishingReturn multiplies by factor^countToday', () {
      expect(PointEngine.applyDiminishingReturn(100, 0), 100);
      expect(PointEngine.applyDiminishingReturn(100, 1), closeTo(80, 0.001));
      expect(PointEngine.applyDiminishingReturn(100, 2), closeTo(64, 0.001));
    });

    test('clampToDailyCap respects 1000 daily cap', () {
      expect(PointEngine.isOverDailyLimit(999), isFalse);
      expect(PointEngine.isOverDailyLimit(1000), isTrue);
      expect(PointEngine.clampToDailyCap(200, 900), 100);
      expect(PointEngine.clampToDailyCap(200, 1000), 0);
    });

    test('negative penalty bypasses daily cap', () {
      final doomscroll = Category(
        id: 6,
        name: 'Doomscroll',
        weight: 1.0,
        isNegative: true,
        icon: 'phone_android',
      );
      final estimate = PointEngine.estimateActivityPoints(
        category: doomscroll,
        durationMinutes: 30,
        streakDays: 10,
        adjustmentFactor: 1.5,
        levelMultiplier: 1.1,
        eventMultiplier: 2.0,
        categoryCountToday: 3,
        todayEarnedPoints: 1000.0,
      );
      expect(estimate, -30.0);
    });
  });
}
