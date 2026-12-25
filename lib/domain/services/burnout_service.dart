import 'package:earnjoy/core/constants.dart';
import 'package:earnjoy/core/utils/to_one_helpers.dart';
import 'package:earnjoy/data/models/activity.dart';

/// Level status kelelahan berdasarkan skor 0–100.
enum BurnoutStatus { healthy, attention, fatigue, burnout }

/// Pure-logic service untuk menghitung skor kelelahan (overwork/fatigue) 0–100
/// dari aktivitas 7 hari terakhir menggunakan 5 faktor berbobot.
class BurnoutService {
  const BurnoutService();

  double computeBurnoutScore(List<Activity> activities) {
    final valid = activities.where((a) {
      final cat = a.category.safeTarget();
      return cat != null && !cat.isNegative;
    }).toList();
    if (valid.isEmpty) return 0.0;

    final score =
        _varietyScore(valid) * 0.20 +
        _workRatioScore(valid) * 0.30 +
        _dailyCapScore(valid) * 0.20 +
        _durationScore(valid) * 0.15 +
        _trendScore(valid) * 0.15;

    return score.clamp(0.0, 100.0);
  }

  BurnoutStatus getStatus(double score) {
    if (score <= 30) return BurnoutStatus.healthy;
    if (score <= 60) return BurnoutStatus.attention;
    if (score <= 80) return BurnoutStatus.fatigue;
    return BurnoutStatus.burnout;
  }

  String getBalanceInsight(Map<String, double> categoryDistribution) {
    if (categoryDistribution.isEmpty) {
      return 'Belum ada aktivitas minggu ini. Mulai catat aktivitas pertamamu hari ini!';
    }

    const productiveKeys = {'Work', 'Study'};
    const restKeys = {'Health', 'Hobby', 'Fun'};

    final productiveMinutes = categoryDistribution.entries
        .where((e) => productiveKeys.contains(e.key))
        .fold(0.0, (s, e) => s + e.value);

    final restMinutes = categoryDistribution.entries
        .where((e) => restKeys.contains(e.key))
        .fold(0.0, (s, e) => s + e.value);

    final productiveHours = (productiveMinutes / 60).toStringAsFixed(1);
    final restHours = (restMinutes / 60).toStringAsFixed(1);
    final total = productiveMinutes + restMinutes;

    if (total == 0) {
      return 'Belum ada aktivitas positif minggu ini. Yuk mulai satu sesi ringan!';
    }

    final productiveRatio = productiveMinutes / total;

    if (productiveRatio > 0.75) {
      return 'Minggu ini kamu mencatat ${productiveHours}j Kerja & Belajar, tapi hanya '
          '${restHours}j Kesehatan/Hobi. Tambahkan waktu olahraga atau istirahat agar '
          'performamu tetap berkelanjutan.';
    } else if (productiveRatio < 0.30 && total > 60) {
      return 'Minggu ini lebih banyak waktu santai (${restHours}j) dibanding produktif '
          '(${productiveHours}j). Coba mulai satu sesi Kerja atau Belajar 30 menit hari ini!';
    } else {
      return 'Keseimbangan minggu ini sangat baik! ${productiveHours}j produktif dan '
          '${restHours}j istirahat/hobi. Pertahankan ritme sehat ini.';
    }
  }

  double _varietyScore(List<Activity> acts) {
    final uniqueIds = acts
        .map((a) => a.category.safeTargetId((c) => c.id))
        .where((id) => id != 0)
        .toSet();
    const totalCategories = 5;
    final uniqueCount = uniqueIds.length.clamp(1, totalCategories);
    return ((totalCategories - uniqueCount) / (totalCategories - 1) * 100)
        .clamp(0.0, 100.0);
  }

  double _workRatioScore(List<Activity> acts) {
    const productiveNames = {'Work', 'Study'};
    double productive = 0;
    double total = 0;

    for (final a in acts) {
      final cat = a.category.safeTarget();
      if (cat == null || cat.isNegative) continue;
      total += a.durationMinutes;
      if (productiveNames.contains(cat.name)) {
        productive += a.durationMinutes;
      }
    }

    if (total == 0) return 0;
    final ratio = productive / total;
    if (ratio <= 0.60) return 0;
    if (ratio >= 0.90) return 100;
    return ((ratio - 0.60) / 0.30 * 100).clamp(0.0, 100.0);
  }

  double _dailyCapScore(List<Activity> acts) {
    final byDay = _groupByDay(acts);
    if (byDay.isEmpty) return 0;
    int overDays = 0;
    for (final dayActs in byDay.values) {
      final total = dayActs.fold(0.0, (s, a) => s + a.points.abs());
      if (total > maxPointsPerDay * 0.80) overDays++;
    }
    return (overDays / byDay.length * 100).clamp(0.0, 100.0);
  }

  double _durationScore(List<Activity> acts) {
    final byDay = _groupByDay(acts);
    if (byDay.isEmpty) return 0;
    int overloadDays = 0;
    for (final dayActs in byDay.values) {
      final totalMinutes = dayActs.fold(0, (s, a) => s + a.durationMinutes);
      if (totalMinutes > 480) overloadDays++;
    }
    return (overloadDays / byDay.length * 100).clamp(0.0, 100.0);
  }

  double _trendScore(List<Activity> acts) {
    final sorted = List<Activity>.from(acts)
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    if (sorted.length < 4) return 0;

    final half = sorted.length ~/ 2;
    final firstPts = sorted
        .take(half)
        .fold(0.0, (s, a) => s + a.points.abs());
    final secondPts = sorted
        .skip(sorted.length - half)
        .fold(0.0, (s, a) => s + a.points.abs());

    if (firstPts == 0) return 0;
    final ratio = secondPts / firstPts;
    if (ratio >= 0.70) return 0;
    if (ratio <= 0.30) return 100;
    return ((0.70 - ratio) / 0.40 * 100).clamp(0.0, 100.0);
  }

  Map<String, List<Activity>> _groupByDay(List<Activity> acts) {
    final Map<String, List<Activity>> result = {};
    for (final a in acts) {
      final key = '${a.createdAt.year}-${a.createdAt.month}-${a.createdAt.day}';
      result.putIfAbsent(key, () => []).add(a);
    }
    return result;
  }
}
