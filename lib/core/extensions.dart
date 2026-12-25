import 'utils/date_utils.dart';

extension DateTimeExtensions on DateTime {
  bool get isToday => AppDateUtils.isToday(this);

  bool isSameDay(DateTime other) => AppDateUtils.isSameDay(this, other);

  bool get isYesterday => AppDateUtils.isYesterday(this);

  String get formattedDate => AppDateUtils.formatNumeric(this);

  String get formattedDateShort => AppDateUtils.formatDateShort(this);

  String get formattedTime => AppDateUtils.formatTime(this);
}

extension IntExtensions on int {
  /// Format durasi dalam Bahasa Indonesia: `30m`, `1j`, `1j 30m`.
  String get minutesToLabel {
    if (this < 60) return '${this}m';
    final h = this ~/ 60;
    final m = this % 60;
    return m == 0 ? '${h}j' : '${h}j ${m}m';
  }

  bool get isPositive => this > 0;
}

extension DoubleExtensions on double {
  /// Format angka dengan pemisah ribuan titik (gaya Indonesia).
  /// Contoh: 1000000 → "1.000.000", 2500 → "2.500", 500 → "500".
  String get toPointsLabel {
    final n = round();
    if (n == 0) return '0';
    final isNegative = n < 0;
    final digits = n.abs().toString();
    final buffer = StringBuffer();
    final startLen = digits.length % 3;
    if (startLen > 0) buffer.write(digits.substring(0, startLen));
    for (int i = startLen; i < digits.length; i += 3) {
      if (buffer.isNotEmpty) buffer.write('.');
      buffer.write(digits.substring(i, i + 3));
    }
    return isNegative ? '-${buffer.toString()}' : buffer.toString();
  }
}
