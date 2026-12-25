import 'dart:convert';

import 'package:earnjoy/data/local/objectbox_database.dart';
import 'package:earnjoy/data/local/repositories/season_event_repository.dart';
import 'package:earnjoy/data/models/season.dart';
import 'package:earnjoy/data/models/season_progress.dart';

class SeasonMilestone {
  final int index;
  final double xpRequired;
  final String title;
  final double bonusPoints;

  const SeasonMilestone({
    required this.index,
    required this.xpRequired,
    required this.title,
    required this.bonusPoints,
  });

  factory SeasonMilestone.fromJson(Map<String, dynamic> json) {
    return SeasonMilestone(
      index: (json['index'] as num?)?.toInt() ?? 0,
      xpRequired: (json['xpRequired'] as num?)?.toDouble() ?? 100.0,
      title: json['title'] as String? ?? 'Milestone',
      bonusPoints: (json['bonusPoints'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class SeasonService {
  final SeasonEventRepository _repo;

  SeasonService(this._repo);

  Season ensureActiveSeason() {
    final active = _repo.getActiveSeason();
    if (active != null) {
      if (parseMilestones(active).isEmpty) {
        active.milestonesJson = ObjectBoxDatabase.defaultSeasonMilestonesJson();
        _repo.saveSeason(active);
      }
      return active;
    }

    final existingCount = _repo.getAllSeasons().length;
    final now = DateTime.now();
    final season = Season(
      name: 'Musim ${existingCount + 1}: Kebangkitan',
      themeKey: 'cosmic',
      startAt: now.subtract(const Duration(minutes: 1)),
      endAt: now.add(const Duration(days: 90)),
      isActive: true,
      milestonesJson: ObjectBoxDatabase.defaultSeasonMilestonesJson(),
    );
    final id = _repo.saveSeason(season);
    return season.copyWith(id: id);
  }

  Season? getActiveSeason() => _repo.getActiveSeason();

  SeasonProgress? getProgressForUser(int userId, int seasonId) =>
      _repo.getSeasonProgress(userId, seasonId);

  List<SeasonMilestone> parseMilestones(Season season) {
    try {
      final decoded = jsonDecode(season.milestonesJson);
      if (decoded is List && decoded.isNotEmpty) {
        return decoded
            .whereType<Map>()
            .map((e) => SeasonMilestone.fromJson(Map<String, dynamic>.from(e)))
            .toList()
          ..sort((a, b) => a.index.compareTo(b.index));
      }
    } catch (_) {}
    return const [
      SeasonMilestone(index: 0, xpRequired: 100, title: 'Pemula Musim', bonusPoints: 50),
      SeasonMilestone(index: 1, xpRequired: 500, title: 'Penjelajah Aktif', bonusPoints: 100),
      SeasonMilestone(index: 2, xpRequired: 1200, title: 'Pejuang Konsisten', bonusPoints: 200),
      SeasonMilestone(index: 3, xpRequired: 2500, title: 'Bintang Musim', bonusPoints: 350),
      SeasonMilestone(index: 4, xpRequired: 5000, title: 'Juara Musim', bonusPoints: 600),
    ];
  }

  /// Menambahkan XP ke musim aktif dan mengembalikan daftar milestone yang baru terbuka.
  List<SeasonMilestone> addXpToActiveSeason(int userId, double xp) {
    if (xp <= 0 || userId == 0) return const [];

    final season = ensureActiveSeason();
    final milestones = parseMilestones(season);

    var progress = _repo.getSeasonProgress(userId, season.id);
    if (progress == null) {
      progress = SeasonProgress(xpEarned: xp, rank: 0, milestoneReached: -1);
      progress.user.targetId = userId;
      progress.season.targetId = season.id;
    } else {
      progress.xpEarned += xp;
    }

    final newlyUnlocked = <SeasonMilestone>[];
    for (final m in milestones) {
      if (m.index > progress.milestoneReached && progress.xpEarned >= m.xpRequired) {
        progress.milestoneReached = m.index;
        newlyUnlocked.add(m);
      }
    }

    _repo.saveSeasonProgress(progress);
    return newlyUnlocked;
  }
}
