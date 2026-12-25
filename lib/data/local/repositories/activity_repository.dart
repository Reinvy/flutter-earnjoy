import 'package:earnjoy/core/utils/date_utils.dart';
import 'package:earnjoy/data/local/objectbox_database.dart';
import 'package:earnjoy/data/models/activity.dart';
import 'package:earnjoy/data/models/activity_preset.dart';
import 'package:earnjoy/data/models/category.dart';
import 'package:earnjoy/objectbox.g.dart';

abstract class ActivityRepository {
  int saveActivity(Activity activity);
  Activity? getActivity(int id);
  bool deleteActivity(int id);
  List<Activity> getAllActivities();
  List<Activity> getActivitiesInRange(DateTime start, DateTime end);
  List<Activity> getTodayActivities();
  List<Activity> getRecentActivities(int limit);
  Activity? getLastActivityByCategory(int categoryId);
  int countTodayByCategory(int categoryId);
  bool hasActivitiesForCategory(int categoryId);

  // Presets
  List<ActivityPreset> getAllPresets();
  ActivityPreset? getPreset(int id);
  int savePreset(ActivityPreset preset);
  bool deletePreset(int id);

  // Categories
  List<Category> getAllCategories();
  Category? getCategory(int id);
  int saveCategory(Category category);
  bool deleteCategory(int id);
}

class ObjectBoxActivityRepository implements ActivityRepository {
  final ObjectBoxDatabase _db;

  ObjectBoxActivityRepository(this._db);

  Box<Activity> get _activityBox => _db.store.box<Activity>();
  Box<ActivityPreset> get _presetBox => _db.store.box<ActivityPreset>();
  Box<Category> get _categoryBox => _db.store.box<Category>();

  @override
  int saveActivity(Activity activity) => _activityBox.put(activity);

  @override
  Activity? getActivity(int id) => _activityBox.get(id);

  @override
  bool deleteActivity(int id) => _activityBox.remove(id);

  @override
  List<Activity> getAllActivities() {
    final query = _activityBox
        .query()
        .order(Activity_.createdAt, flags: Order.descending)
        .build();
    try {
      return query.find();
    } finally {
      query.close();
    }
  }

  @override
  List<Activity> getActivitiesInRange(DateTime start, DateTime end) {
    final query = _activityBox
        .query(
          Activity_.createdAt.between(
            start.millisecondsSinceEpoch,
            end.millisecondsSinceEpoch,
          ),
        )
        .order(Activity_.createdAt, flags: Order.descending)
        .build();
    try {
      return query.find();
    } finally {
      query.close();
    }
  }

  @override
  List<Activity> getTodayActivities() {
    final now = DateTime.now();
    return getActivitiesInRange(
      AppDateUtils.startOfDay(now),
      AppDateUtils.endOfDay(now),
    );
  }

  @override
  List<Activity> getRecentActivities(int limit) {
    final query = _activityBox
        .query()
        .order(Activity_.createdAt, flags: Order.descending)
        .build();
    try {
      query.limit = limit;
      return query.find();
    } finally {
      query.close();
    }
  }

  @override
  Activity? getLastActivityByCategory(int categoryId) {
    final query = _activityBox
        .query(Activity_.category.equals(categoryId))
        .order(Activity_.createdAt, flags: Order.descending)
        .build();
    try {
      query.limit = 1;
      return query.findFirst();
    } finally {
      query.close();
    }
  }

  @override
  int countTodayByCategory(int categoryId) {
    final now = DateTime.now();
    final query = _activityBox
        .query(
          Activity_.category.equals(categoryId).and(
                Activity_.createdAt.between(
                  AppDateUtils.startOfDay(now).millisecondsSinceEpoch,
                  AppDateUtils.endOfDay(now).millisecondsSinceEpoch,
                ),
              ),
        )
        .build();
    try {
      return query.count();
    } finally {
      query.close();
    }
  }

  @override
  bool hasActivitiesForCategory(int categoryId) {
    final query =
        _activityBox.query(Activity_.category.equals(categoryId)).build();
    try {
      return query.count() > 0;
    } finally {
      query.close();
    }
  }

  @override
  List<ActivityPreset> getAllPresets() => _presetBox.getAll();

  @override
  ActivityPreset? getPreset(int id) => _presetBox.get(id);

  @override
  int savePreset(ActivityPreset preset) => _presetBox.put(preset);

  @override
  bool deletePreset(int id) => _presetBox.remove(id);

  @override
  List<Category> getAllCategories() => _categoryBox.getAll();

  @override
  Category? getCategory(int id) => _categoryBox.get(id);

  @override
  int saveCategory(Category category) => _categoryBox.put(category);

  @override
  bool deleteCategory(int id) => _categoryBox.remove(id);
}
