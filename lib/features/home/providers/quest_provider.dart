import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:earnjoy/app/app_coordinator.dart';
import 'package:earnjoy/data/models/quest.dart';

class QuestProvider extends ChangeNotifier {
  final AppCoordinator _coordinator;
  StreamSubscription<AppDomainEvent>? _sub;

  List<Quest> _dailyQuests = [];
  List<Quest> _weeklyQuests = [];

  QuestProvider(this._coordinator) {
    _load();
    _sub = _coordinator.domainEvents.listen((event) {
      if (event is QuestChangedEvent || event is FullRefreshEvent) {
        _load();
        notifyListeners();
      }
    });
  }

  List<Quest> get dailyQuests => List.unmodifiable(_dailyQuests);
  List<Quest> get weeklyQuests => List.unmodifiable(_weeklyQuests);
  int get totalActiveCount => _dailyQuests.length + _weeklyQuests.length;

  void _load() {
    _coordinator.questService.ensureQuests(
      user: _coordinator.userRepo.getUser(),
    );
    _dailyQuests = _coordinator.questService.getActiveDailyQuests();
    _weeklyQuests = _coordinator.questService.getActiveWeeklyQuests();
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
