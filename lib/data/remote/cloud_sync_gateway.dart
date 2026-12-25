import 'package:earnjoy/data/models/activity.dart';
import 'package:earnjoy/data/models/badge.dart';
import 'package:earnjoy/data/models/quest.dart';
import 'package:earnjoy/data/models/reward.dart';
import 'package:earnjoy/data/models/user.dart' as ej_user;

/// Antarmuka gateway cloud sync agar [SyncService] dapat diuji tanpa jaringan.
abstract class CloudSyncGateway {
  bool get isSignedIn;

  Future<void> upsertUser(ej_user.User user);
  Future<Map<String, dynamic>?> fetchUser();

  Future<void> upsertActivities(List<Activity> activities);
  Future<List<Map<String, dynamic>>> fetchActivities();

  Future<void> upsertRewards(List<Reward> rewards);
  Future<List<Map<String, dynamic>>> fetchRewards();

  Future<void> upsertQuests(List<Quest> quests);
  Future<List<Map<String, dynamic>>> fetchQuests();

  Future<void> upsertBadges(List<Badge> badges);
  Future<List<Map<String, dynamic>>> fetchBadges();
}
