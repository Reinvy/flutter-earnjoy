import 'dart:math';

/// Generator ID unik berbasis kriptografi tanpa dependensi eksternal tambahan.
class IdGenerator {
  IdGenerator._();

  static final Random _rng = Random.secure();
  static const String _inviteChars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

  /// Menghasilkan UUID RFC 4122 versi 4.
  static String uuidV4() {
    final bytes = List<int>.generate(16, (_) => _rng.nextInt(256));
    // Version 4
    bytes[6] = (bytes[6] & 0x0F) | 0x40;
    // Variant RFC 4122 (10xx)
    bytes[8] = (bytes[8] & 0x3F) | 0x80;

    String hex(int b) => b.toRadixString(16).padLeft(2, '0');
    final h = bytes.map(hex).join();
    return '${h.substring(0, 8)}-'
        '${h.substring(8, 12)}-'
        '${h.substring(12, 16)}-'
        '${h.substring(16, 20)}-'
        '${h.substring(20, 32)}';
  }

  /// Menghasilkan kode undangan alfanumerik 8 karakter (tanpa karakter ambigu).
  static String inviteCode({int length = 8}) {
    return List<String>.generate(
      length,
      (_) => _inviteChars[_rng.nextInt(_inviteChars.length)],
    ).join();
  }
}
