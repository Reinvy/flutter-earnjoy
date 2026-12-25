import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:earnjoy/app/app_coordinator.dart';
import 'package:earnjoy/data/models/season.dart';
import 'package:earnjoy/data/models/season_progress.dart';
import 'package:earnjoy/domain/services/season_service.dart';

class SeasonProvider extends ChangeNotifier {
  final AppCoordinator _coordinator;
  StreamSubscription<AppDomainEvent>? _sub;

  Season? _activeSeason;
  SeasonProgress? _userProgress;
  List<SeasonMilestone> _milestones = const [];

  SeasonProvider(this._coordinator) {
    _load();
    _sub = _coordinator.domainEvents.listen((event) {
      if (event is SeasonChangedEvent ||
          event is UserChangedEvent ||
          event is FullRefreshEvent) {
        _load();
        notifyListeners();
      }
    });
  }

  Season? get activeSeason => _activeSeason;
  SeasonProgress? get userProgress => _userProgress;
  List<SeasonMilestone> get milestones => List.unmodifiable(_milestones);
  double get xpEarned => _userProgress?.xpEarned ?? 0.0;
  int get milestoneReached => _userProgress?.milestoneReached ?? -1;

  int get daysRemaining {
    final season = _activeSeason;
    if (season == null) return 0;
    final diff = season.endAt.difference(DateTime.now()).inDays;
    return diff < 0 ? 0 : diff;
  }

  double get overallProgress {
    if (_milestones.isEmpty) return 0.0;
    final maxXp = _milestones.last.xpRequired;
    if (maxXp <= 0) return 0.0;
    return (xpEarned / maxXp).clamp(0.0, 1.0);
  }

  SeasonMilestone? get nextMilestone {
    for (final m in _milestones) {
      if (m.index > milestoneReached) return m;
    }
    return null;
  }

  void _load() {
    final user = _coordinator.userRepo.getUser();
    _activeSeason = _coordinator.seasonService.ensureActiveSeason();
    _milestones = _coordinator.seasonService.parseMilestones(_activeSeason!);
    _userProgress = _coordinator.seasonService
        .getProgressForUser(user.id, _activeSeason!.id);
  }

  void refresh() {
    _load();
    notifyListeners();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
