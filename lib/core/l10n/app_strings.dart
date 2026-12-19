/// Semua teks aplikasi berkumpul di sini agar siap i18n (keputusan D12).
/// Label tab sengaja tetap bahasa Inggris sesuai referensi gambar.
class AppStrings {
  const AppStrings._();

  static const String appName = 'Notz';
  static const String navToday = 'Today';
  static const String navUpcoming = 'Upcoming';
  static const String navLists = 'Lists';
  static const String navDone = 'Done';

  static const String listFormSoon = 'Form kategori hadir di Fase 3.';
  static const String noteFormSoon = 'Form catatan hadir di Fase 4.';
  static const String filterSoon = 'Filter rentang tanggal hadir di Fase 5.';
  static const String reportSoon = 'Report CSV hadir di Fase 6.';

  static const String checkingSession = 'Memeriksa sesi masuk...';
  static const String loadingProfile = 'Memuat profil...';
  static const String profileSaved = 'Profil tersimpan.';
  static const String configMissing =
      'Key Supabase tidak terbaca. Jalankan aplikasi lewat tools/run-dev.cmd agar key terkirim saat kompilasi.';
}
