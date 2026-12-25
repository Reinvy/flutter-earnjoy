class LevelSystem {
  LevelSystem._();

  static const int maxLevel = 100;

  // Level 1  → 2   :     500 XP — Novice (Pemula)
  // Level 2  → 3   :   1.500 XP — Apprentice (Pelajar)
  // Level 3  → 4   :   3.000 XP — Practitioner (Praktisi)
  // Level 4  → 5   :   5.000 XP — Achiever (Pencapai)
  // Level 5  → 10  :  +3.000/lvl — Expert (Ahli)
  // Level 10 → 20  :  +8.000/lvl — Master
  // Level 20+      : +15.000/lvl — Legend (Legenda)

  static int currentLevel(double xp) {
    final safeXp = xp < 0 ? 0.0 : xp;
    if (safeXp < 500) return 1;
    if (safeXp < 1500) return 2;
    if (safeXp < 3000) return 3;
    if (safeXp < 5000) return 4;

    if (safeXp < 20000) {
      return 5 + ((safeXp - 5000) ~/ 3000);
    }

    if (safeXp < 100000) {
      return 10 + ((safeXp - 20000) ~/ 8000);
    }

    final int level = 20 + ((safeXp - 100000) ~/ 15000);
    return level > maxLevel ? maxLevel : level;
  }

  static String getTierName(int level) {
    if (level < 2) return 'Novice';
    if (level < 3) return 'Apprentice';
    if (level < 4) return 'Practitioner';
    if (level < 5) return 'Achiever';
    if (level < 10) return 'Expert';
    if (level < 20) return 'Master';
    return 'Legend';
  }

  static double xpForNextLevel(int currentLevel) {
    if (currentLevel <= 1) return 500;
    if (currentLevel >= maxLevel) return xpForCurrentLevel(maxLevel);
    if (currentLevel == 2) return 1500;
    if (currentLevel == 3) return 3000;
    if (currentLevel == 4) return 5000;

    if (currentLevel >= 5 && currentLevel < 10) {
      return 5000 + ((currentLevel - 4) * 3000).toDouble();
    }

    if (currentLevel >= 10 && currentLevel < 20) {
      return 20000 + ((currentLevel - 9) * 8000).toDouble();
    }

    return 100000 + ((currentLevel - 19) * 15000).toDouble();
  }

  static double xpForCurrentLevel(int currentLevel) {
    if (currentLevel <= 1) return 0;
    final prev = currentLevel - 1;
    if (prev == 1) return 500;
    if (prev == 2) return 1500;
    if (prev == 3) return 3000;
    if (prev == 4) return 5000;
    if (prev >= 5 && prev < 10) return 5000 + ((prev - 4) * 3000).toDouble();
    if (prev >= 10 && prev < 20) return 20000 + ((prev - 9) * 8000).toDouble();
    return 100000 + ((prev - 19) * 15000).toDouble();
  }

  static double getProgress(double xp) {
    final safeXp = xp < 0 ? 0.0 : xp;
    final int level = currentLevel(safeXp);
    if (level >= maxLevel) return 1.0;

    final double currentLevelXp = xpForCurrentLevel(level);
    final double nextLevelXp = xpForNextLevel(level);
    final double required = nextLevelXp - currentLevelXp;
    if (required <= 0) return 1.0;

    return ((safeXp - currentLevelXp) / required).clamp(0.0, 1.0);
  }

  static double getPointMultiplier(int level) {
    if (level >= 25) return 1.10;
    if (level >= 15) return 1.05;
    return 1.00;
  }
}
