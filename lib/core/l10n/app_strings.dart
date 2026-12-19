/// Semua teks aplikasi berkumpul di sini agar siap i18n (keputusan D12).
/// Label tab sengaja tetap bahasa Inggris sesuai referensi gambar.
class AppStrings {
  const AppStrings._();

  static const String appName = 'Notz';
  static const String navToday = 'Today';
  static const String navUpcoming = 'Upcoming';
  static const String navLists = 'Lists';
  static const String navDone = 'Done';

  static const String gateHeadline = 'Satu tempat untuk semua tugas Anda';
  static const String gateSub =
      'Tugas harian, pengingat, dan riwayat selesai dalam satu aplikasi.';
  static const String gateNote = 'Data catatan tersimpan privat di akun Anda.';
  static const String loginLabel = 'Masuk';
  static const String registerLabel = 'Buat akun';
  static const String loginSub = 'Gunakan email dan password akun Anda.';
  static const String registerSub =
      'Isi email dan password untuk mulai mencatat.';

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

  static const String filterTitle = 'Filter tanggal dan status';
  static const String fromLabel = 'Dari';
  static const String toLabel = 'Sampai';
  static const String allRange = 'Semua tanggal';
  static const String clearRange = 'Hapus rentang';
  static const String applyFilter = 'Terapkan';
  static const String resetFilter = 'Reset';
  static const String statusAll = 'Semua';
  static const String statusDone = 'Selesai';
  static const String statusNot = 'Tidak Selesai';
  static const String loadingUpcoming = 'Memuat jadwal...';
  static const String loadingDone = 'Memuat riwayat...';
  static const String loadMore = 'Muat lebih banyak';
  static const String upcomingLoadFailed =
      'Jadwal gagal dimuat. Periksa koneksi lalu coba lagi.';
  static const String doneLoadFailed =
      'Riwayat gagal dimuat. Periksa koneksi lalu coba lagi.';
  static const String doneSubtitle = 'Riwayat tugas selesai dan terlewat';

  static const String reportTitle = 'Report catatan';
  static const String filterActiveLabel = 'Filter aktif';
  static const String changeFilter = 'Ubah filter';
  static const String reportExport = 'Export CSV';
  static const String reportExportHint =
      'Di ponsel, menu bagikan membuka pilihan tujuan seperti Files atau Drive. Di web, file diunduh oleh browser.';
  static const String reportExported = 'File CSV siap dibagikan.';
  static const String reportExportFailed =
      'Gagal membuat file CSV. Periksa ruang penyimpanan lalu coba lagi.';
  static const String reportLoadFailed =
      'Data report gagal dimuat. Periksa koneksi lalu coba lagi.';
  static const String loadingReport = 'Memuat data report...';
  static const String reportEmpty = 'Tidak ada catatan untuk filter ini';
  static const String reportEmptyDesc =
      'Ubah rentang tanggal atau status untuk mengisi report.';
  static const String reportCountLabel = 'catatan cocok dengan filter ini';
  static const String reportPreviewLimit =
      'Pratinjau menampilkan 50 baris pertama.';

  static const String reminderExactPermission =
      'Pengingat pada waktu tepat membutuhkan izin alarm presisi.';
  static const String allowLabel = 'Izinkan';
}
