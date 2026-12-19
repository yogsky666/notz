/// Nilai diisi lewat --dart-define saat run atau build.
/// Anon key bersifat publik oleh desain Supabase; penjaga data adalah RLS.
/// Key service_role tidak boleh pernah masuk aplikasi ini.
class AppConfig {
  const AppConfig._();

  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
  );

  static bool get hasSupabase =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
}
