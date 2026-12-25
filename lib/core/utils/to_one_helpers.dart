import 'package:objectbox/objectbox.dart';

/// Helper aman untuk membaca dan menyalin relasi [ToOne] baik saat entitas
/// sudah terpasang ke ObjectBox Store maupun saat detached (mis. unit test).
extension SafeToOneX<T> on ToOne<T> {
  /// Mengembalikan ID target secara aman tanpa melempar [StateError] ketika
  /// [target] di-set sebelum relasi terpasang ke Store.
  int safeTargetId(int Function(T entity) idOf) {
    if (!hasValue) return 0;
    try {
      final id = targetId;
      if (id != 0) return id;
    } on StateError {
      // Relasi detached dengan _ToOneState.unknown; lanjutkan ke target.
    }
    try {
      final t = target;
      return t != null ? idOf(t) : 0;
    } on StateError {
      return 0;
    }
  }

  /// Mengembalikan objek [target] secara aman tanpa melempar [StateError]
  /// ketika relasi lazy belum terpasang ke Store.
  T? safeTarget() {
    if (!hasValue) return null;
    try {
      return target;
    } on StateError {
      return null;
    }
  }

  /// Menyalin relasi [target] atau [targetId] ke [destination] secara aman.
  void copyRelationTo(ToOne<T> destination) {
    if (!hasValue) return;
    try {
      final t = target;
      if (t != null) {
        destination.target = t;
        return;
      }
    } on StateError {
      // Relasi lazy detached; coba salin targetId.
    }
    try {
      final id = targetId;
      if (id != 0) {
        destination.targetId = id;
      }
    } on StateError {
      // Abaikan jika benar-benar tidak dapat diakses.
    }
  }
}
