import 'package:earnjoy/data/local/repositories/season_event_repository.dart';
import 'package:earnjoy/data/models/game_event.dart';

class EventService {
  final SeasonEventRepository _repo;

  EventService(this._repo);

  List<GameEvent> getActiveEvents() => _repo.getActiveEvents();

  /// Otomatis aktifkan event akhir pekan bila hari Sabtu/Minggu dan belum ada event aktif.
  void ensureWeekendEventIfNeeded() {
    if (_repo.getActiveEvents().isNotEmpty) return;
    final now = DateTime.now();
    if (now.weekday == DateTime.saturday || now.weekday == DateTime.sunday) {
      final sundayEnd = DateTime(
        now.year,
        now.month,
        now.day + (DateTime.sunday - now.weekday),
        23,
        59,
        59,
      );
      _repo.saveGameEvent(
        GameEvent(
          name: 'Akhir Pekan XP Ganda',
          description: 'Bonus ×1,5 poin & XP untuk semua aktivitas positif akhir pekan ini!',
          type: 'double_xp',
          multiplier: 1.5,
          startAt: now.subtract(const Duration(minutes: 1)),
          endAt: sundayEnd,
          isActive: true,
        ),
      );
    }
  }

  /// Menghitung total multiplier dari event aktif untuk kategori tertentu.
  double getActiveMultiplierForCategory(int categoryId) {
    double multiplier = 1.0;
    for (final event in getActiveEvents()) {
      if (event.type == 'double_xp') {
        multiplier *= event.multiplier;
      } else if (event.type == 'category_spotlight' &&
          event.targetCategoryId == categoryId) {
        multiplier *= event.multiplier;
      }
    }
    return multiplier;
  }
}
