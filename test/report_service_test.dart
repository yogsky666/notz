import 'package:flutter_test/flutter_test.dart';
import 'package:notz/features/notes/data/note_filter.dart';
import 'package:notz/features/notes/data/note_model.dart';
import 'package:notz/features/report/data/report_service.dart';

Note _note({
  String title = 'Tugas',
  String detail = '',
  bool done = false,
  String? listTitle,
}) => Note(
  id: '1234567890abcdef',
  title: title,
  detail: detail,
  dueDate: DateTime(2026, 12, 19),
  completedAt: done ? DateTime(2026, 12, 19, 9) : null,
  listId: listTitle == null ? null : 'l1',
  listTitle: listTitle,
  listColorKey: listTitle == null ? null : 'violet',
);

void main() {
  group('buildCsv', () {
    test('baris judul lalu baris data dengan kolom dasar', () {
      final csv = ReportService.buildCsv([
        _note(title: 'Rapat tim', listTitle: 'Kerja'),
      ]);
      final lines = csv.split('\n');
      expect(lines.first, contains('tanggal'));
      expect(lines[1], contains('2026-12-19'));
      expect(lines[1], contains('Rapat tim'));
      expect(lines[1], contains('Kerja'));
      expect(lines[1], contains('Tidak Selesai'));
    });

    test('waktu selesai terisi hanya pada tugas selesai', () {
      final csv = ReportService.buildCsv([_note(done: true)]);
      expect(csv, contains('2026-12-19 09:00'));
    });

    test('koma, tanda kutip, dan baris baru dikutip dengan benar', () {
      final csv = ReportService.buildCsv([
        _note(
          title: 'Beli susu, telur',
          detail: 'catat "roti" dan\nbaris kedua',
        ),
      ]);
      expect(csv, contains('"Beli susu, telur"'));
      expect(csv, contains('"catat ""roti"" dan\nbaris kedua"'));
    });

    test('tanpa catatan hanya menghasilkan baris judul', () {
      final csv = ReportService.buildCsv(const []);
      expect(csv.split('\n').length, 2);
    });
  });

  group('fileName', () {
    test('memuat rentang tanggal dan status', () {
      final name = ReportService.fileName(
        FilterSpec(
          from: DateTime(2026, 12, 1),
          to: DateTime(2026, 12, 19),
          status: StatusFilter.selesai,
        ),
      );
      expect(name, 'notz-report_2026-12-01_sampai_2026-12-19_selesai.csv');
    });

    test('tanpa rentang memakai kata semua', () {
      final name = ReportService.fileName(
        const FilterSpec(status: StatusFilter.tidakSelesai),
      );
      expect(name, 'notz-report_semua_sampai_semua_tidak-selesai.csv');
    });
  });
}
