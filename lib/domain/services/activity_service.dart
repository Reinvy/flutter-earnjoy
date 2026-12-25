import 'package:earnjoy/core/constants.dart';
import 'package:earnjoy/core/utils/date_utils.dart';
import 'package:earnjoy/core/utils/level_system.dart';
import 'package:earnjoy/data/local/repositories/activity_repository.dart';
import 'package:earnjoy/data/local/repositories/transaction_repository.dart';
import 'package:earnjoy/data/local/repositories/user_repository.dart';
import 'package:earnjoy/data/local/transaction_runner.dart';
import 'package:earnjoy/data/models/activity.dart';
import 'package:earnjoy/data/models/transaction.dart';
import 'package:earnjoy/data/models/user.dart';
import 'package:earnjoy/domain/services/event_service.dart';
import 'package:earnjoy/domain/services/point_engine.dart';

class ActivityLogResult {
  final Activity activity;
  final double points;
  final int oldLevel;
  final int newLevel;
  final bool isNegative;

  const ActivityLogResult({
    required this.activity,
    required this.points,
    required this.oldLevel,
    required this.newLevel,
    required this.isNegative,
  });
}

class ActivityService {
  final TransactionRunner _txRunner;
  final ActivityRepository _activityRepo;
  final TransactionRepository _txRepo;
  final UserRepository _userRepo;
  final EventService _eventService;

  ActivityService({
    required TransactionRunner txRunner,
    required ActivityRepository activityRepo,
    required TransactionRepository txRepo,
    required UserRepository userRepo,
    required EventService eventService,
  })  : _txRunner = txRunner,
        _activityRepo = activityRepo,
        _txRepo = txRepo,
        _userRepo = userRepo,
        _eventService = eventService;

  /// Mencatat aktivitas secara atomik (Activity + Transaction + User).
  ///
  /// - Aktivitas **positif**: kena batas harian, streak bonus, diminishing return,
  ///   menambah saldo, XP, dan memperbarui streak.
  /// - Aktivitas **negatif** (mis. Doomscroll): TIDAK diblokir batas harian,
  ///   mengurangi saldo poin (clamp >= 0), serta TIDAK menambah streak maupun
  ///   mengurangi XP.
  ActivityLogResult? logActivity({
    required String title,
    required int categoryId,
    required int durationMinutes,
  }) {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty || durationMinutes <= 0) return null;

    final category = _activityRepo.getCategory(categoryId);
    if (category == null) return null;

    final user = _userRepo.getUser();
    final todayEarned = _getTodayPositivePoints();
    final countToday = _activityRepo.countTodayByCategory(categoryId);
    final oldLevel = LevelSystem.currentLevel(user.xp);
    final levelMultiplier = LevelSystem.getPointMultiplier(oldLevel);
    final eventMultiplier =
        _eventService.getActiveMultiplierForCategory(categoryId);

    final double points = PointEngine.estimateActivityPoints(
      category: category,
      durationMinutes: durationMinutes,
      streakDays: user.streak,
      adjustmentFactor: user.adjustmentFactor,
      levelMultiplier: levelMultiplier,
      eventMultiplier: eventMultiplier,
      categoryCountToday: countToday,
      todayEarnedPoints: todayEarned,
    );

    if (!category.isNegative && points <= 0) return null;
    if (category.isNegative && points == 0) return null;

    return _txRunner.runInTransaction(() {
      final now = DateTime.now();
      final activity = Activity(
        title: trimmedTitle,
        durationMinutes: durationMinutes,
        points: points,
        createdAt: now,
        updatedAt: now,
      );
      activity.category.targetId = categoryId;
      activity.category.target = category;

      final savedId = _activityRepo.saveActivity(activity);
      final savedActivity = activity.copyWith(id: savedId);

      _txRepo.saveTransaction(
        Transaction(
          type: TransactionType.earn,
          amount: points,
          label: trimmedTitle,
          date: now,
        ),
      );

      final updatedUser = category.isNegative
          ? user.copyWith(
              pointBalance:
                  (user.pointBalance + points).clamp(0.0, double.infinity),
              updatedAt: now,
            )
          : _applyPositiveUserUpdate(user, points, now);

      _userRepo.saveUser(updatedUser, touchUpdatedAt: false);

      return ActivityLogResult(
        activity: savedActivity,
        points: points,
        oldLevel: oldLevel,
        newLevel: LevelSystem.currentLevel(updatedUser.xp),
        isNegative: category.isNegative,
      );
    });
  }

  /// Menghapus aktivitas (Undo) dan mengembalikan saldo / XP secara atomik.
  bool deleteActivity(int activityId) {
    final activity = _activityRepo.getActivity(activityId);
    if (activity == null) return false;

    return _txRunner.runInTransaction(() {
      final deleted = _activityRepo.deleteActivity(activityId);
      if (!deleted) return false;

      final matchingTx = _txRepo.findLatestMatchingTransaction(
        TransactionType.earn,
        activity.title,
        activity.points,
      );
      if (matchingTx != null) {
        _txRepo.deleteTransaction(matchingTx.id);
      }

      final user = _userRepo.getUser();
      final newBalance =
          (user.pointBalance - activity.points).clamp(0.0, double.infinity);
      final newXp = activity.points > 0
          ? (user.xp - activity.points).clamp(0.0, double.infinity)
          : user.xp;

      _userRepo.saveUser(
        user.copyWith(pointBalance: newBalance, xp: newXp),
      );
      return true;
    });
  }

  User _applyPositiveUserUpdate(User user, double pointsDelta, DateTime now) {
    final last = user.lastActivityDate;
    final isToday = AppDateUtils.isToday(last, now: now);
    final wasYesterday = AppDateUtils.isYesterday(last, now: now);

    final int newStreak;
    if (isToday) {
      newStreak = user.streak <= 0 ? 1 : user.streak;
    } else if (wasYesterday) {
      newStreak = user.streak + 1;
    } else {
      newStreak = 1;
    }

    double newBurnout = user.burnoutScore;
    double newDiscipline = user.disciplineScore;

    if (wasYesterday) {
      if (newBurnout > 0) newBurnout = (newBurnout - 1).clamp(0.0, 10.0);
      newDiscipline = (newDiscipline + 0.1).clamp(0.0, 10.0);
    } else if (!isToday && last.year >= 2001) {
      newDiscipline = (newDiscipline - 0.5).clamp(0.0, 10.0);
    }

    final factor =
        (1.0 - newBurnout * 0.1 + newDiscipline * 0.05).clamp(0.5, 1.5);

    return user.copyWith(
      pointBalance: (user.pointBalance + pointsDelta).clamp(0.0, double.infinity),
      xp: user.xp + pointsDelta,
      streak: newStreak,
      lastActivityDate: now,
      burnoutScore: newBurnout,
      disciplineScore: newDiscipline,
      adjustmentFactor: factor,
      updatedAt: now,
    );
  }

  double _getTodayPositivePoints() {
    final todayActivities = _activityRepo.getTodayActivities();
    return todayActivities
        .where((a) => a.points > 0)
        .fold(0.0, (sum, a) => sum + a.points);
  }

  List<Activity> getTodayActivities() => _activityRepo.getTodayActivities();

  List<Activity> getAllActivities() => _activityRepo.getAllActivities();

  bool isCooldownActive(int categoryId) {
    final last = _activityRepo.getLastActivityByCategory(categoryId);
    if (last == null) return false;
    final elapsed = DateTime.now().difference(last.createdAt);
    return elapsed.inMinutes < cooldownMinutes;
  }

  int cooldownRemainingMinutes(int categoryId) {
    final last = _activityRepo.getLastActivityByCategory(categoryId);
    if (last == null) return 0;
    final elapsed = DateTime.now().difference(last.createdAt).inMinutes;
    final remaining = cooldownMinutes - elapsed;
    return remaining > 0 ? remaining : 0;
  }

  int categoryCountToday(int categoryId) =>
      _activityRepo.countTodayByCategory(categoryId);
}
