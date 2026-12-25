import 'package:earnjoy/data/local/objectbox_database.dart';
import 'package:earnjoy/data/models/game_event.dart';
import 'package:earnjoy/data/models/season.dart';
import 'package:earnjoy/data/models/season_progress.dart';
import 'package:earnjoy/objectbox.g.dart';

abstract class SeasonEventRepository {
  Season? getActiveSeason();
  List<Season> getAllSeasons();
  int saveSeason(Season season);

  SeasonProgress? getSeasonProgress(int userId, int seasonId);
  int saveSeasonProgress(SeasonProgress progress);

  List<GameEvent> getActiveEvents();
  List<GameEvent> getAllEvents();
  int saveGameEvent(GameEvent event);
}

class ObjectBoxSeasonEventRepository implements SeasonEventRepository {
  final ObjectBoxDatabase _db;

  ObjectBoxSeasonEventRepository(this._db);

  Box<Season> get _seasonBox => _db.store.box<Season>();
  Box<SeasonProgress> get _progressBox => _db.store.box<SeasonProgress>();
  Box<GameEvent> get _eventBox => _db.store.box<GameEvent>();

  @override
  Season? getActiveSeason() {
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final query = _seasonBox
        .query(
          Season_.isActive
              .equals(true)
              .and(Season_.startAt.lessOrEqual(nowMs))
              .and(Season_.endAt.greaterOrEqual(nowMs)),
        )
        .order(Season_.startAt, flags: Order.descending)
        .build();
    try {
      return query.findFirst();
    } finally {
      query.close();
    }
  }

  @override
  List<Season> getAllSeasons() => _seasonBox.getAll();

  @override
  int saveSeason(Season season) => _seasonBox.put(season);

  @override
  SeasonProgress? getSeasonProgress(int userId, int seasonId) {
    final query = _progressBox
        .query(
          SeasonProgress_.user
              .equals(userId)
              .and(SeasonProgress_.season.equals(seasonId)),
        )
        .build();
    try {
      return query.findFirst();
    } finally {
      query.close();
    }
  }

  @override
  int saveSeasonProgress(SeasonProgress progress) => _progressBox.put(progress);

  @override
  List<GameEvent> getActiveEvents() {
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final query = _eventBox
        .query(
          GameEvent_.isActive
              .equals(true)
              .and(GameEvent_.startAt.lessOrEqual(nowMs))
              .and(GameEvent_.endAt.greaterOrEqual(nowMs)),
        )
        .build();
    try {
      return query.find();
    } finally {
      query.close();
    }
  }

  @override
  List<GameEvent> getAllEvents() => _eventBox.getAll();

  @override
  int saveGameEvent(GameEvent event) => _eventBox.put(event);
}
