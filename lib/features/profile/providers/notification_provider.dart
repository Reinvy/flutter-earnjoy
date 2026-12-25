import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:earnjoy/app/app_coordinator.dart';
import 'package:earnjoy/data/models/user.dart';

class NotificationProvider extends ChangeNotifier {
  final AppCoordinator _coordinator;
  StreamSubscription<AppDomainEvent>? _sub;

  late User _user;
  ({int hour, int minute}) _bestReminder = (hour: 9, minute: 0);

  NotificationProvider(this._coordinator) {
    _load();
    _sub = _coordinator.domainEvents.listen((event) {
      if (event is UserChangedEvent ||
          event is ActivityChangedEvent ||
          event is FullRefreshEvent) {
        _load();
        notifyListeners();
      }
    });
  }

  bool get notificationsEnabled => _user.notificationsEnabled;
  int get quietHoursStart => _user.quietHoursStart;
  int get quietHoursEnd => _user.quietHoursEnd;
  int get preferredReminderHour => _user.preferredReminderHour;
  bool get isAutoMode => _user.preferredReminderHour < 0;
  ({int hour, int minute}) get bestReminderTime => _bestReminder;

  void _load() {
    _user = _coordinator.userRepo.getUser();
    final recent = _coordinator.activityRepo.getRecentActivities(30);
    _bestReminder =
        _coordinator.notificationService.bestReminderHourMinute(_user, recent);
  }

  Future<bool> toggleNotifications() async {
    final nextValue = !_user.notificationsEnabled;
    if (nextValue) {
      final granted =
          await _coordinator.notificationService.requestPermission();
      if (!granted) return false;
    }

    _user = _user.copyWith(notificationsEnabled: nextValue);
    _coordinator.userRepo.saveUser(_user);
    _coordinator.emitDomain(const UserChangedEvent());

    if (nextValue) {
      await _coordinator.rescheduleNotifications();
    } else {
      await _coordinator.notificationService.cancelAll();
    }
    _load();
    notifyListeners();
    return true;
  }

  Future<void> setQuietHours({
    required int startHour,
    required int endHour,
  }) async {
    _user = _user.copyWith(quietHoursStart: startHour, quietHoursEnd: endHour);
    _coordinator.userRepo.saveUser(_user);
    _coordinator.emitDomain(const UserChangedEvent());
    await _coordinator.rescheduleNotifications();
    _load();
    notifyListeners();
  }

  /// Set jam pengingat manual (0–23), atau `-1` untuk mode Otomatis.
  Future<void> setPreferredReminderHour(int hour) async {
    _user = _user.copyWith(preferredReminderHour: hour);
    _coordinator.userRepo.saveUser(_user);
    _coordinator.emitDomain(const UserChangedEvent());
    await _coordinator.rescheduleNotifications();
    _load();
    notifyListeners();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
