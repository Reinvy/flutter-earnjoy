import 'package:earnjoy/core/utils/date_utils.dart';
import 'package:earnjoy/core/utils/id_generator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppDateUtils', () {
    test('calendarDaysBetween returns 1 across midnight (23:50 -> 00:10)', () {
      final lateNight = DateTime(2026, 12, 25, 23, 50);
      final earlyMorning = DateTime(2026, 12, 26, 0, 10);
      expect(AppDateUtils.calendarDaysBetween(lateNight, earlyMorning), 1);
      expect(AppDateUtils.calendarDaysBetween(earlyMorning, lateNight), -1);
    });

    test('startOfWeek returns Monday and endOfWeek returns Sunday', () {
      final wed = DateTime(2026, 12, 23, 14, 30);
      final start = AppDateUtils.startOfWeek(wed);
      final end = AppDateUtils.endOfWeek(wed);
      expect(start.weekday, DateTime.monday);
      expect(end.weekday, DateTime.sunday);
      expect(AppDateUtils.calendarDaysBetween(start, end), 6);
    });

    test('formats Indonesian short dates correctly', () {
      expect(
        AppDateUtils.formatDateShort(DateTime(2026, 12, 25)),
        '25 Des 2026',
      );
    });
  });

  group('IdGenerator', () {
    test('uuidV4 produces valid unique RFC4122 v4 UUIDs', () {
      final regex = RegExp(
        r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
      );
      final ids = List.generate(100, (_) => IdGenerator.uuidV4());
      for (final id in ids) {
        expect(regex.hasMatch(id), isTrue, reason: 'Invalid UUID: $id');
      }
      expect(ids.toSet().length, 100);
    });

    test('inviteCode produces 8 uppercase non-ambiguous characters', () {
      final code = IdGenerator.inviteCode();
      expect(code.length, 8);
      expect(RegExp(r'^[A-HJ-NP-Z2-9]{8}$').hasMatch(code), isTrue);
    });
  });
}
