/// Konfigurasi kredensial Supabase.
///
/// Mendukung injeksi saat build via `--dart-define`:
/// ```bash
/// flutter run --dart-define=SUPABASE_URL=https://xxx.supabase.co \
///             --dart-define=SUPABASE_ANON_KEY=eyJ...
/// ```
class SupabaseConfig {
  static const String _placeholderUrl = 'https://YOUR_PROJECT.supabase.co';
  static const String _placeholderKey = 'YOUR_ANON_KEY';

  static const String url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: _placeholderUrl,
  );

  static const String anonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: _placeholderKey,
  );

  static bool get isConfigured =>
      url.isNotEmpty &&
      anonKey.isNotEmpty &&
      url != _placeholderUrl &&
      anonKey != _placeholderKey;
}
