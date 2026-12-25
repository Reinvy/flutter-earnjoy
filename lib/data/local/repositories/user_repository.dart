import 'package:earnjoy/data/local/objectbox_database.dart';
import 'package:earnjoy/data/models/user.dart';
import 'package:earnjoy/objectbox.g.dart';

abstract class UserRepository {
  User getUser();
  int saveUser(User user, {bool touchUpdatedAt = true});
}

class ObjectBoxUserRepository implements UserRepository {
  final ObjectBoxDatabase _db;

  ObjectBoxUserRepository(this._db);

  Box<User> get _box => _db.store.box<User>();

  @override
  User getUser() {
    final existing = _box.getAll().firstOrNull;
    if (existing != null) return existing;
    final created = User(id: 0);
    _box.put(created);
    return created;
  }

  @override
  int saveUser(User user, {bool touchUpdatedAt = true}) {
    final toSave = touchUpdatedAt ? user.copyWith(updatedAt: DateTime.now()) : user;
    return _box.put(toSave);
  }
}
