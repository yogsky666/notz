/// Nilai diisi lewat --dart-define saat run atau build.
/// Key klien bersifat publik oleh desain Supabase; penjaga data adalah RLS.
/// Key service_role atau secret key tidak boleh pernah masuk aplikasi ini.
/// Kode menerima dua nama env: SUPABASE_PUBLISHABLE_KEY yang baru,
/// dan SUPABASE_ANON_KEY lama sebagai cadangan selama skrip run belum diganti.
class AppConfig {
  const AppConfig._();

  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');

  static const String _publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );
  static const String _legacyAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
  );

  static String get supabasePublishableKey =>
      _publishableKey.isNotEmpty ? _publishableKey : _legacyAnonKey;

  static bool get hasSupabase =>
      supabaseUrl.isNotEmpty && supabasePublishableKey.isNotEmpty;
}
