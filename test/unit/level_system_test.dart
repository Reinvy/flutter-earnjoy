import 'package:earnjoy/core/utils/level_system.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LevelSystem', () {
    test('handles negative and zero XP safely', () {
      expect(LevelSystem.currentLevel(-100), 1);
      expect(LevelSystem.currentLevel(0), 1);
      expect(LevelSystem.getProgress(-50), 0.0);
      expect(LevelSystem.getTierName(1), 'Novice');
    });

    test('maps thresholds across tiers accurately', () {
      expect(LevelSystem.currentLevel(499), 1);
      expect(LevelSystem.currentLevel(500), 2);
      expect(LevelSystem.getTierName(2), 'Apprentice');

      expect(LevelSystem.currentLevel(1500), 3);
      expect(LevelSystem.getTierName(3), 'Practitioner');

      expect(LevelSystem.currentLevel(3000), 4);
      expect(LevelSystem.getTierName(4), 'Achiever');

      expect(LevelSystem.currentLevel(5000), 5);
      expect(LevelSystem.getTierName(5), 'Expert');

      expect(LevelSystem.currentLevel(20000), 10);
      expect(LevelSystem.getTierName(10), 'Master');

      expect(LevelSystem.currentLevel(100000), 20);
      expect(LevelSystem.getTierName(20), 'Legend');
    });

    test('caps at maxLevel 100 and returns 1.0 progress', () {
      expect(LevelSystem.currentLevel(99999999), LevelSystem.maxLevel);
      expect(LevelSystem.getProgress(99999999), 1.0);
    });

    test('returns correct point multiplier', () {
      expect(LevelSystem.getPointMultiplier(1), 1.00);
      expect(LevelSystem.getPointMultiplier(15), 1.05);
      expect(LevelSystem.getPointMultiplier(25), 1.10);
    });
  });
}
