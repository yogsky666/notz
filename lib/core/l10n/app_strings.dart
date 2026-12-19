/// Semua teks aplikasi berkumpul di sini agar siap i18n (keputusan D12).
/// Label tab sengaja tetap bahasa Inggris sesuai referensi gambar.
class AppStrings {
  const AppStrings._();

  static const String appName = 'Notz';
  static const String navToday = 'Today';
  static const String navUpcoming = 'Upcoming';
  static const String navLists = 'Lists';
  static const String navDone = 'Done';

  static const String filterSoon = 'Filter rentang tanggal hadir di Fase 5.';
  static const String reportSoon = 'Report CSV hadir di Fase 6.';

  static const String checkingSession = 'Memeriksa sesi masuk...';
  static const String loadingProfile = 'Memuat profil...';
  static const String profileSaved = 'Profil tersimpan.';
  static const String configMissing =
      'Key Supabase tidak terbaca. Jalankan aplikasi lewat tools/run-dev.cmd agar key terkirim saat kompilasi.';

  static const String loadingLists = 'Memuat kategori...';
  static const String loadingNotes = 'Memuat catatan...';
  static const String listCreated = 'Kategori tersimpan.';
  static const String listUpdated = 'Perubahan kategori tersimpan.';
  static const String listDeleted =
      'Kategori dihapus. Catatannya menjadi tanpa kategori.';
  static const String listSaveFailed =
      'Gagal menyimpan kategori. Periksa koneksi lalu coba lagi.';
  static const String listDeleteFailed =
      'Gagal menghapus kategori. Periksa koneksi lalu coba lagi.';

  static const String loadingToday = 'Memuat tugas hari ini...';
  static const String formNoteCreate = 'Buat catatan';
  static const String formNoteEdit = 'Ubah catatan';
  static const String fieldTitle = 'Judul';
  static const String hintTitle = 'Misalnya Tinjau mockup Q3';
  static const String fieldDetail = 'Catatan detail';
  static const String hintDetail =
      'Tambahkan lokasi, bahan, atau langkah yang diperlukan';
  static const String allDay = 'Sepanjang hari';
  static const String removeTime = 'Hapus waktu';
  static const String noCategory = 'Tanpa kategori';
  static const String saveNote = 'Simpan catatan';
  static const String deleteNote = 'Hapus catatan';
  static const String deleteNoteConfirmTitle = 'Hapus catatan?';
  static const String noteCreated = 'Catatan tersimpan.';
  static const String noteUpdated = 'Perubahan catatan tersimpan.';
  static const String noteDeleted = 'Catatan dihapus.';
  static const String noteSaveFailed =
      'Gagal menyimpan catatan. Periksa koneksi lalu coba lagi.';
  static const String noteDeleteFailed =
      'Gagal menghapus catatan. Periksa koneksi lalu coba lagi.';
  static const String noteToggleFailed =
      'Gagal memperbarui status. Periksa koneksi lalu coba lagi.';
}
