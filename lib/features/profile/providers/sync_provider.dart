import 'package:flutter/foundation.dart';

import 'package:earnjoy/app/app_coordinator.dart';

class SyncProvider extends ChangeNotifier {
  final AppCoordinator _coordinator;
  bool _isSyncing = false;

  SyncProvider(this._coordinator);

  bool get isSyncing => _isSyncing || _coordinator.syncService.isSyncing;
  DateTime? get lastSyncAt => _coordinator.syncService.lastSyncAt;
  String? get error => _coordinator.syncService.error;
  bool get hasSynced => lastSyncAt != null;
  bool get hasError => error != null;

  Future<bool> triggerSync() async {
    if (_isSyncing) return false;
    _isSyncing = true;
    notifyListeners();
    try {
      return await _coordinator.triggerSync();
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }
}
