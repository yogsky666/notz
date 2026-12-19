/// Unduhan langsung via browser untuk platform web.
/// Saat ini dinonaktifkan karena incompatibilitas package web 1.1.2
/// dengan Dart SDK saat ini. Akan diaktifkan kembali di v1.1.
void downloadCsvBytes(String fileName, List<int> bytes) {
  throw UnimplementedError(
    'Unduhan web sementara tidak tersedia. Gunakan perangkat mobile untuk export.',
  );
}
