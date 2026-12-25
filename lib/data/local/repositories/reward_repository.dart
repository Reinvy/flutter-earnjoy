import 'package:earnjoy/data/local/objectbox_database.dart';
import 'package:earnjoy/data/models/reward.dart';
import 'package:earnjoy/objectbox.g.dart';

abstract class RewardRepository {
  List<Reward> getAllRewards();
  List<Reward> getActiveRewards();
  List<Reward> getArchivedRewards();
  List<Reward> getTemplateRewards();
  Reward? getReward(int id);
  int saveReward(Reward reward);
  bool deleteReward(int id);
}

class ObjectBoxRewardRepository implements RewardRepository {
  final ObjectBoxDatabase _db;

  ObjectBoxRewardRepository(this._db);

  Box<Reward> get _box => _db.store.box<Reward>();

  @override
  List<Reward> getAllRewards() => _box.getAll();

  @override
  List<Reward> getActiveRewards() {
    final query = _box
        .query(
          Reward_.isTemplate.equals(false).and(Reward_.isArchived.equals(false)),
        )
        .build();
    try {
      return query.find();
    } finally {
      query.close();
    }
  }

  @override
  List<Reward> getArchivedRewards() {
    final query = _box
        .query(
          Reward_.isTemplate.equals(false).and(Reward_.isArchived.equals(true)),
        )
        .build();
    try {
      return query.find();
    } finally {
      query.close();
    }
  }

  @override
  List<Reward> getTemplateRewards() {
    final query = _box.query(Reward_.isTemplate.equals(true)).build();
    try {
      return query.find();
    } finally {
      query.close();
    }
  }

  @override
  Reward? getReward(int id) => _box.get(id);

  @override
  int saveReward(Reward reward) => _box.put(reward);

  @override
  bool deleteReward(int id) => _box.remove(id);
}
