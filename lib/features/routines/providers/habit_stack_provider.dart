import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:earnjoy/app/app_coordinator.dart';
import 'package:earnjoy/core/utils/date_utils.dart';
import 'package:earnjoy/core/utils/to_one_helpers.dart';
import 'package:earnjoy/data/models/habit_stack.dart';
import 'package:earnjoy/data/models/stack_item.dart';

/// Provider rutinitas yang hidup sepanjang umur app (TIDAK pernah di-recreate
/// oleh ProxyProvider saat aktivitas dicatat).
class HabitStackProvider extends ChangeNotifier {
  final AppCoordinator _coordinator;
  StreamSubscription<AppDomainEvent>? _sub;

  List<HabitStack> _habitStacks = [];
  HabitStack? _activeStack;
  int _activeItemIndex = 0;

  HabitStackProvider(this._coordinator) {
    _load();
    _sub = _coordinator.domainEvents.listen((event) {
      if (event is FullRefreshEvent) {
        _habitStacks = _coordinator.habitStackRepo.getAllStacks();
        if (_activeStack != null) {
          final updated =
              _coordinator.habitStackRepo.getStack(_activeStack!.id);
          if (updated != null) {
            _activeStack = updated;
          }
        }
        notifyListeners();
      }
    });
  }

  List<HabitStack> get habitStacks => List.unmodifiable(_habitStacks);
  HabitStack? get activeStack => _activeStack;
  int get activeItemIndex => _activeItemIndex;

  int get bestStreak {
    if (_habitStacks.isEmpty) return 0;
    return _habitStacks
        .map((s) => s.streakDays)
        .reduce((a, b) => a > b ? a : b);
  }

  List<StackItem> sortedItemsFor(HabitStack stack) {
    return stack.items.toList()..sort((a, b) => a.order.compareTo(b.order));
  }

  StackItem? get currentActiveItem {
    final stack = _activeStack;
    if (stack == null) return null;
    final items = sortedItemsFor(stack);
    if (_activeItemIndex < 0 || _activeItemIndex >= items.length) return null;
    return items[_activeItemIndex];
  }

  void _load() {
    _habitStacks = _coordinator.habitStackRepo.getAllStacks();
  }

  void startStack(HabitStack stack) {
    _activeStack = _coordinator.habitStackRepo.getStack(stack.id) ?? stack;
    _activeItemIndex = 0;
    for (final item in _activeStack!.items) {
      item.isCompleted = false;
      _coordinator.habitStackRepo.saveStackItem(item);
    }
    notifyListeners();
  }

  /// Menyelesaikan langkah saat ini. Mengembalikan `true` bila seluruh rutinitas selesai.
  bool completeCurrentItem({bool logActivityRecord = true}) {
    final stack = _activeStack;
    final item = currentActiveItem;
    if (stack == null || item == null) return false;

    final totalSteps = sortedItemsFor(stack).length;

    item.isCompleted = true;
    _coordinator.habitStackRepo.saveStackItem(item);

    final categoryId = item.category.safeTargetId((c) => c.id);
    if (logActivityRecord && categoryId != 0) {
      _coordinator.logActivity(
        title: item.activityTitle,
        categoryId: categoryId,
        durationMinutes: item.durationMinutes,
      );
    }

    _activeItemIndex++;

    if (_activeItemIndex >= totalSteps) {
      _finishStack(stack);
      return true;
    }

    notifyListeners();
    return false;
  }

  void _finishStack(HabitStack stack) {
    final fresh = _coordinator.habitStackRepo.getStack(stack.id) ?? stack;
    final now = DateTime.now();

    if (fresh.lastCompletedAt == null) {
      fresh.streakDays = 1;
    } else {
      final daysDiff =
          AppDateUtils.calendarDaysBetween(fresh.lastCompletedAt!, now);
      if (daysDiff == 1) {
        fresh.streakDays += 1;
      } else if (daysDiff > 1) {
        fresh.streakDays = 1;
      }
      // daysDiff == 0: sudah selesai hari ini, streak tidak digandakan.
    }

    fresh.lastCompletedAt = now;
    _coordinator.habitStackRepo.saveStack(fresh);

    _activeStack = null;
    _activeItemIndex = 0;
    _load();

    _coordinator.completeRoutine(fresh);
    notifyListeners();
  }

  void cancelStack() {
    _activeStack = null;
    _activeItemIndex = 0;
    notifyListeners();
  }

  HabitStack createCustomStack({
    required String name,
    required String description,
    required List<({String title, int categoryId, int durationMinutes})> steps,
  }) {
    final totalMinutes =
        steps.fold<int>(0, (sum, s) => sum + s.durationMinutes);
    final bonusPoints = (totalMinutes * 0.8).round().clamp(20, 200);

    final stack = HabitStack(
      name: name.trim(),
      description: description.trim(),
      isTemplate: false,
      bonusPoints: bonusPoints,
    );

    for (int i = 0; i < steps.length; i++) {
      final s = steps[i];
      final item = StackItem(
        activityTitle: s.title.trim(),
        durationMinutes: s.durationMinutes,
        order: i + 1,
      );
      final category = _coordinator.activityRepo.getCategory(s.categoryId);
      if (category != null) {
        item.category.target = category;
      } else {
        item.category.targetId = s.categoryId;
      }
      stack.items.add(item);
    }

    final id = _coordinator.habitStackRepo.saveStack(stack);
    _load();
    notifyListeners();
    return _coordinator.habitStackRepo.getStack(id) ?? stack;
  }

  bool deleteHabitStack(int id) {
    final ok = _coordinator.habitStackRepo.deleteStack(id);
    if (ok) {
      if (_activeStack?.id == id) {
        _activeStack = null;
        _activeItemIndex = 0;
      }
      _load();
      notifyListeners();
    }
    return ok;
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
