import 'dart:async';

import 'package:flutter/foundation.dart' hide Category;

import 'package:earnjoy/app/app_coordinator.dart';
import 'package:earnjoy/core/utils/level_system.dart';
import 'package:earnjoy/core/utils/to_one_helpers.dart';
import 'package:earnjoy/data/models/activity.dart';
import 'package:earnjoy/data/models/activity_preset.dart';
import 'package:earnjoy/data/models/category.dart';
import 'package:earnjoy/domain/services/activity_service.dart';
import 'package:earnjoy/domain/services/point_engine.dart';

class ActivityProvider extends ChangeNotifier {
  final AppCoordinator _coordinator;
  StreamSubscription<AppDomainEvent>? _sub;

  List<Activity> _todayActivities = [];
  List<ActivityPreset> _presets = [];
  List<Category> _categories = [];

  ActivityProvider(this._coordinator) {
    _loadAll();
    _sub = _coordinator.domainEvents.listen((event) {
      if (event is ActivityChangedEvent || event is FullRefreshEvent) {
        _loadAll();
        notifyListeners();
      }
    });
  }

  List<Activity> get todayActivities => List.unmodifiable(_todayActivities);
  List<ActivityPreset> get presets => List.unmodifiable(_presets);
  List<Category> get categories => List.unmodifiable(_categories);

  void _loadAll() {
    _todayActivities = _coordinator.activityRepo.getTodayActivities();
    _presets = _coordinator.activityRepo.getAllPresets();
    _categories = _coordinator.activityRepo.getAllCategories();
  }

  // ─── Logging & Undo ────────────────────────────────────────────────────────

  ActivityLogResult? logActivity({
    required String title,
    required int categoryId,
    required int durationMinutes,
  }) {
    return _coordinator.logActivity(
      title: title,
      categoryId: categoryId,
      durationMinutes: durationMinutes,
    );
  }

  bool deleteActivity(int activityId) => _coordinator.deleteActivity(activityId);

  int penaltyCountForCategory(int categoryId) =>
      _coordinator.activityRepo.countTodayByCategory(categoryId);

  double estimatePoints({
    required Category category,
    required int durationMinutes,
  }) {
    final user = _coordinator.userRepo.getUser();
    final level = LevelSystem.currentLevel(user.xp);
    final todayEarned = _coordinator.txRepo
        .getTodayEarnedPoints()
        .clamp(0.0, double.infinity);

    return PointEngine.estimateActivityPoints(
      category: category,
      durationMinutes: durationMinutes,
      streakDays: user.streak,
      adjustmentFactor: user.adjustmentFactor,
      levelMultiplier: LevelSystem.getPointMultiplier(level),
      eventMultiplier:
          _coordinator.eventService.getActiveMultiplierForCategory(category.id),
      categoryCountToday: penaltyCountForCategory(category.id),
      todayEarnedPoints: todayEarned,
    );
  }

  /// Pencarian fuzzy untuk deep-link widget/shortcut (mis. "Study" → "Study Session").
  ActivityPreset? findPresetMatching(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return null;
    final exact = _presets.where((p) => p.title.toLowerCase() == q).firstOrNull;
    if (exact != null) return exact;
    return _presets
        .where(
          (p) =>
              p.title.toLowerCase().contains(q) ||
              (p.category.target?.name.toLowerCase() == q),
        )
        .firstOrNull;
  }

  // ─── Preset CRUD ───────────────────────────────────────────────────────────

  ActivityPreset addPreset({
    required String title,
    required int categoryId,
    required int durationMinutes,
  }) {
    final category = _coordinator.activityRepo.getCategory(categoryId);
    final preset = ActivityPreset(
      title: title.trim(),
      durationMinutes: durationMinutes,
      isDefault: false,
    );
    if (category != null) {
      preset.category.target = category;
    } else {
      preset.category.targetId = categoryId;
    }
    final id = _coordinator.activityRepo.savePreset(preset);
    _presets = _coordinator.activityRepo.getAllPresets();
    notifyListeners();
    return preset.copyWith(id: id);
  }

  bool deletePreset(int id) {
    final ok = _coordinator.activityRepo.deletePreset(id);
    if (ok) {
      _presets = _coordinator.activityRepo.getAllPresets();
      notifyListeners();
    }
    return ok;
  }

  // ─── Category CRUD (dengan proteksi histori) ───────────────────────────────

  bool hasActivitiesForCategory(int categoryId) =>
      _coordinator.activityRepo.hasActivitiesForCategory(categoryId);

  Category addCategory({
    required String name,
    required double weight,
    required bool isNegative,
    required String icon,
  }) {
    final category = Category(
      name: name.trim(),
      weight: weight,
      isNegative: isNegative,
      icon: icon,
    );
    final id = _coordinator.activityRepo.saveCategory(category);
    _categories = _coordinator.activityRepo.getAllCategories();
    notifyListeners();
    return category.copyWith(id: id);
  }

  void updateCategory(Category updated) {
    _coordinator.activityRepo.saveCategory(updated);
    _loadAll();
    _coordinator.emitDomain(const ActivityChangedEvent());
    notifyListeners();
  }

  /// Mengembalikan `false` jika kategori masih dipakai oleh riwayat aktivitas.
  bool deleteCategory(int id) {
    if (_coordinator.activityRepo.hasActivitiesForCategory(id)) {
      return false;
    }
    final linkedPresets = _presets
        .where((p) => p.category.safeTargetId((c) => c.id) == id)
        .toList();
    for (final p in linkedPresets) {
      _coordinator.activityRepo.deletePreset(p.id);
    }
    final ok = _coordinator.activityRepo.deleteCategory(id);
    if (ok) {
      _loadAll();
      notifyListeners();
    }
    return ok;
  }

  int? getCategoryIdByName(String name) {
    return _categories
        .where((c) => c.name.toLowerCase() == name.toLowerCase())
        .firstOrNull
        ?.id;
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
