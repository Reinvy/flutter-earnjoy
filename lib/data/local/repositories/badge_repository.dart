import 'package:earnjoy/data/local/objectbox_database.dart';
import 'package:earnjoy/data/models/badge.dart';
import 'package:earnjoy/objectbox.g.dart';

abstract class BadgeRepository {
  List<Badge> getAllBadges();
  Badge? getBadgeByKey(String key);
  int saveBadge(Badge badge);
}

class ObjectBoxBadgeRepository implements BadgeRepository {
  final ObjectBoxDatabase _db;

  ObjectBoxBadgeRepository(this._db);

  Box<Badge> get _box => _db.store.box<Badge>();

  @override
  List<Badge> getAllBadges() => _box.getAll();

  @override
  Badge? getBadgeByKey(String key) {
    final query = _box.query(Badge_.badgeKey.equals(key)).build();
    try {
      return query.findFirst();
    } finally {
      query.close();
    }
  }

  @override
  int saveBadge(Badge badge) => _box.put(badge);
}
