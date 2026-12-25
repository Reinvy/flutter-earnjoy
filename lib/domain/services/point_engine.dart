import 'package:earnjoy/core/constants.dart';
import 'package:earnjoy/data/models/category.dart';

/// Pure Dart — berisi seluruh formula perhitungan poin & estimasi live.
class PointEngine {
  PointEngine._();

  /// Formula penuh:
  /// `points = durationMinutes * categoryWeight * streakBonus * adjustmentFactor`
  static double calculatePoints({
    required double categoryWeight,
    required int durationMinutes,
    required int streakDays,
    double adjustmentFactor = 1.0,
  }) {
    if (durationMinutes <= 0 || categoryWeight <= 0) return 0.0;
    final bonus = calculateStreakBonus(streakDays);
    return durationMinutes * categoryWeight * bonus * adjustmentFactor;
  }

  /// Bonus streak: `1 + (streakDays * 0.05)` (tanpa nilai negatif).
  static double calculateStreakBonus(int streakDays) {
    final safeStreak = streakDays < 0 ? 0 : streakDays;
    return 1.0 + (safeStreak * 0.05);
  }

  /// Diminishing return untuk aktivitas berulang di kategori sama hari ini.
  static double applyDiminishingReturn(double points, int countToday) {
    if (countToday <= 0) return points;
    return points * _pow(diminishingReturnFactor, countToday);
  }

  /// Penalti kategori negatif (tidak dibatasi daily cap & tidak terkena multiplier).
  static double calculateNegativePenalty({
    required double categoryWeight,
    required int durationMinutes,
  }) {
    if (durationMinutes <= 0 || categoryWeight <= 0) return 0.0;
    return (durationMinutes * categoryWeight).abs();
  }

  /// Apakah total poin positif hari ini sudah mencapai batas harian.
  static bool isOverDailyLimit(double currentDailyPoints) {
    return currentDailyPoints >= maxPointsPerDay;
  }

  /// Sisa kapasitas poin positif hari ini sebelum mencapai batas harian.
  static double remainingDailyCapacity(double currentDailyPoints) {
    final remaining = maxPointsPerDay - currentDailyPoints;
    return remaining < 0 ? 0.0 : remaining;
  }

  /// Membatasi poin agar tidak melampaui sisa batas harian.
  static double clampToDailyCap(double points, double currentDailyPoints) {
    final remaining = remainingDailyCapacity(currentDailyPoints);
    return points > remaining ? remaining : points;
  }

  /// Estimasi poin bertanda (+/-) untuk pratinjau langsung di UI.
  static double estimateActivityPoints({
    required Category category,
    required int durationMinutes,
    required int streakDays,
    required double adjustmentFactor,
    required double levelMultiplier,
    required double eventMultiplier,
    required int categoryCountToday,
    required double todayEarnedPoints,
  }) {
    if (durationMinutes <= 0) return 0.0;

    if (category.isNegative) {
      return -calculateNegativePenalty(
        categoryWeight: category.weight,
        durationMinutes: durationMinutes,
      );
    }

    if (isOverDailyLimit(todayEarnedPoints)) return 0.0;

    double points = calculatePoints(
      categoryWeight: category.weight,
      durationMinutes: durationMinutes,
      streakDays: streakDays,
      adjustmentFactor: adjustmentFactor,
    );
    points *= levelMultiplier;
    points *= eventMultiplier;
    points = applyDiminishingReturn(points, categoryCountToday);
    return clampToDailyCap(points, todayEarnedPoints);
  }

  static double _pow(double base, int exp) {
    double result = 1.0;
    for (int i = 0; i < exp; i++) {
      result *= base;
    }
    return result;
  }
}
