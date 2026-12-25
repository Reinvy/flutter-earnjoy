import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:earnjoy/app/app_coordinator.dart';
import 'package:earnjoy/data/models/badge.dart';

class BadgeProvider extends ChangeNotifier {
  final AppCoordinator _coordinator;
  StreamSubscription<AppDomainEvent>? _sub;

  List<Badge> _allBadges = [];

  BadgeProvider(this._coordinator) {
    _coordinator.badgeService.ensureDefaultBadges();
    _load();
    _sub = _coordinator.domainEvents.listen((event) {
      if (event is BadgeChangedEvent || event is FullRefreshEvent) {
        _load();
        notifyListeners();
      }
    });
  }

  List<Badge> get allBadges => List.unmodifiable(_allBadges);
  List<Badge> get unlockedBadges =>
      _allBadges.where((b) => b.isUnlocked).toList();
  List<Badge> get lockedBadges =>
      _allBadges.where((b) => !b.isUnlocked).toList();

  List<Badge> get recentUnlockedBadges {
    final sorted = unlockedBadges
      ..sort(
        (a, b) => (b.unlockedAt ?? DateTime(2000))
            .compareTo(a.unlockedAt ?? DateTime(2000)),
      );
    return sorted.take(5).toList();
  }

  void _load() {
    _allBadges = _coordinator.badgeRepo.getAllBadges()
      ..sort((a, b) {
        if (a.isUnlocked != b.isUnlocked) return a.isUnlocked ? -1 : 1;
        return a.rarity.compareTo(b.rarity);
      });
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
