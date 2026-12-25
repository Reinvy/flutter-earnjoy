import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:earnjoy/app/app_coordinator.dart';
import 'package:earnjoy/core/utils/date_utils.dart';
import 'package:earnjoy/domain/services/burnout_service.dart';

class WellbeingProvider extends ChangeNotifier {
  final AppCoordinator _coordinator;
  StreamSubscription<AppDomainEvent>? _sub;

  double _burnoutScore = 0.0;
  BurnoutStatus _status = BurnoutStatus.healthy;
  String _balanceInsight = '';
  bool _canDeclareRestDay = true;
  int _restDayCount = 0;

  WellbeingProvider(this._coordinator) {
    _load();
    _sub = _coordinator.domainEvents.listen((event) {
      if (event is ActivityChangedEvent ||
          event is UserChangedEvent ||
          event is FullRefreshEvent) {
        _load();
        notifyListeners();
      }
    });
  }

  double get burnoutScore => _burnoutScore;
  BurnoutStatus get status => _status;
  String get balanceInsight => _balanceInsight;
  bool get canDeclareRestDay => _canDeclareRestDay;
  int get restDayCount => _restDayCount;

  void _load() {
    final now = DateTime.now();
    final cutoff = now.subtract(const Duration(days: 7));
    final recent = _coordinator.activityRepo.getActivitiesInRange(cutoff, now);

    _burnoutScore = _coordinator.burnoutService.computeBurnoutScore(recent);
    _status = _coordinator.burnoutService.getStatus(_burnoutScore);

    final dist = _coordinator.analyticsRepo.getCategoryDistribution('week');
    _balanceInsight = _coordinator.burnoutService.getBalanceInsight(dist);

    final user = _coordinator.userRepo.getUser();
    _restDayCount = user.restDayCount;
    final last = user.lastRestDayDate;
    _canDeclareRestDay = last.year < 2001 ||
        AppDateUtils.calendarDaysBetween(last, now) >= 7;
  }

  void refresh() {
    _load();
    notifyListeners();
  }

  bool declareRestDay() => _coordinator.declareRestDay();

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
