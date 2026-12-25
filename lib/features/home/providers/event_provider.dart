import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:earnjoy/app/app_coordinator.dart';
import 'package:earnjoy/data/models/game_event.dart';

class EventProvider extends ChangeNotifier {
  final AppCoordinator _coordinator;
  StreamSubscription<AppDomainEvent>? _sub;

  List<GameEvent> _activeEvents = [];

  EventProvider(this._coordinator) {
    _load();
    _sub = _coordinator.domainEvents.listen((event) {
      if (event is FullRefreshEvent) {
        _load();
        notifyListeners();
      }
    });
  }

  List<GameEvent> get activeEvents => List.unmodifiable(_activeEvents);

  void _load() {
    _activeEvents = _coordinator.eventService.getActiveEvents();
  }

  double getMultiplierForCategory(int categoryId) =>
      _coordinator.eventService.getActiveMultiplierForCategory(categoryId);

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
