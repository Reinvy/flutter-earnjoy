import 'package:earnjoy/data/local/objectbox_database.dart';
import 'package:earnjoy/data/models/quest.dart';
import 'package:earnjoy/objectbox.g.dart';

abstract class QuestRepository {
  List<Quest> getAllQuests();
  Quest? getQuest(int id);
  int saveQuest(Quest quest);
  bool deleteQuest(int id);
}

class ObjectBoxQuestRepository implements QuestRepository {
  final ObjectBoxDatabase _db;

  ObjectBoxQuestRepository(this._db);

  Box<Quest> get _box => _db.store.box<Quest>();

  @override
  List<Quest> getAllQuests() => _box.getAll();

  @override
  Quest? getQuest(int id) => _box.get(id);

  @override
  int saveQuest(Quest quest) => _box.put(quest);

  @override
  bool deleteQuest(int id) => _box.remove(id);
}
