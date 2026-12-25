import 'package:earnjoy/data/local/objectbox_database.dart';
import 'package:earnjoy/data/models/habit_stack.dart';
import 'package:earnjoy/data/models/stack_item.dart';
import 'package:earnjoy/objectbox.g.dart';

abstract class HabitStackRepository {
  List<HabitStack> getAllStacks();
  HabitStack? getStack(int id);
  int saveStack(HabitStack stack);
  bool deleteStack(int id);
  int saveStackItem(StackItem item);
}

class ObjectBoxHabitStackRepository implements HabitStackRepository {
  final ObjectBoxDatabase _db;

  ObjectBoxHabitStackRepository(this._db);

  Box<HabitStack> get _stackBox => _db.store.box<HabitStack>();
  Box<StackItem> get _itemBox => _db.store.box<StackItem>();

  @override
  List<HabitStack> getAllStacks() => _stackBox.getAll();

  @override
  HabitStack? getStack(int id) => _stackBox.get(id);

  @override
  int saveStack(HabitStack stack) => _stackBox.put(stack);

  @override
  bool deleteStack(int id) {
    final stack = _stackBox.get(id);
    if (stack == null) return false;
    final itemIds = stack.items.map((e) => e.id).where((e) => e != 0).toList();
    if (itemIds.isNotEmpty) {
      _itemBox.removeMany(itemIds);
    }
    return _stackBox.remove(id);
  }

  @override
  int saveStackItem(StackItem item) => _itemBox.put(item);
}
