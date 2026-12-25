/// Utilitas tanggal kalender (pure Dart) agar perhitungan streak, cooldown,
/// dan jadwal selalu konsisten lintas tengah malam & zona waktu lokal.
class AppDateUtils {
  AppDateUtils._();

  static const List<String> _monthsShort = [
    '',
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  static DateTime dateOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  static DateTime startOfDay(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  static DateTime endOfDay(DateTime dt) =>
      DateTime(dt.year, dt.month, dt.day, 23, 59, 59, 999);

  /// Senin pukul 00:00:00 dari minggu kalender yang memuat [dt].
  static DateTime startOfWeek(DateTime dt) {
    final normalized = dateOnly(dt);
    final diff = normalized.weekday - DateTime.monday;
    return normalized.subtract(Duration(days: diff));
  }

  /// Minggu pukul 23:59:59.999 dari minggu kalender yang memuat [dt].
  static DateTime endOfWeek(DateTime dt) {
    final start = startOfWeek(dt);
    return endOfDay(start.add(const Duration(days: 6)));
  }

  static DateTime startOfMonth(DateTime dt) => DateTime(dt.year, dt.month, 1);

  static DateTime endOfMonth(DateTime dt) =>
      DateTime(dt.year, dt.month + 1, 0, 23, 59, 59, 999);

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static bool isToday(DateTime dt, {DateTime? now}) =>
      isSameDay(dt, now ?? DateTime.now());

  static bool isYesterday(DateTime dt, {DateTime? now}) {
    final ref = dateOnly(now ?? DateTime.now()).subtract(const Duration(days: 1));
    return isSameDay(dt, ref);
  }

  /// Selisih hari kalender murni (positif jika [to] setelah [from]).
  /// Contoh: 25 Des 23:50 → 26 Des 00:10 = 1 hari.
  static int calendarDaysBetween(DateTime from, DateTime to) {
    final utcFrom = DateTime.utc(from.year, from.month, from.day);
    final utcTo = DateTime.utc(to.year, to.month, to.day);
    return utcTo.difference(utcFrom).inDays;
  }

  static String monthAbbr(int month) {
    if (month < 1 || month > 12) return '';
    return _monthsShort[month];
  }

  /// Format: `25 Des 2026`.
  static String formatDateShort(DateTime dt) =>
      '${dt.day} ${monthAbbr(dt.month)} ${dt.year}';

  /// Format: `25/12`.
  static String formatDayMonth(DateTime dt) => '${dt.day}/${dt.month}';

  /// Format: `25/12/2026`.
  static String formatNumeric(DateTime dt) =>
      '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';

  /// Format: `HH:mm`.
  static String formatTime(DateTime dt) =>
      '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

  /// Format: `X detik/menit/jam/hari lalu`.
  static String formatRelativeAgo(DateTime time, {DateTime? now}) {
    final diff = (now ?? DateTime.now()).difference(time);
    if (diff.inSeconds < 60) return 'baru saja';
    if (diff.inMinutes < 60) return '${diff.inMinutes} menit lalu';
    if (diff.inHours < 24) return '${diff.inHours} jam lalu';
    return '${diff.inDays} hari lalu';
  }
}
