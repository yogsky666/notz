import 'package:flutter_test/flutter_test.dart';
import 'package:notz/features/notes/data/note_filter.dart';
import 'package:notz/features/notes/data/note_model.dart';

Note _note({bool done = false}) => Note(
  id: '1234567890abcdef',
  title: 'Tugas uji',
  detail: '',
  dueDate: DateTime(2026, 12, 19),
  completedAt: done ? DateTime(2026, 12, 19, 10) : null,
);

void main() {
  group('FilterSpec.matches', () {
    test('status semua meloloskan kedua kondisi', () {
      const filter = FilterSpec();
      expect(filter.matches(_note()), isTrue);
      expect(filter.matches(_note(done: true)), isTrue);
    });

    test('status selesai hanya meloloskan yang tercentang', () {
      const filter = FilterSpec(status: StatusFilter.selesai);
      expect(filter.matches(_note()), isFalse);
      expect(filter.matches(_note(done: true)), isTrue);
    });

    test('status tidak selesai hanya meloloskan yang belum tercentang', () {
      const filter = FilterSpec(status: StatusFilter.tidakSelesai);
      expect(filter.matches(_note()), isTrue);
      expect(filter.matches(_note(done: true)), isFalse);
    });
  });

  group('FilterSpec equality', () {
    test('bidang sama dianggap sama termasuk hashCode', () {
      final a = FilterSpec(
        from: DateTime(2026, 12, 1),
        to: DateTime(2026, 12, 7),
      );
      final b = FilterSpec(
        from: DateTime(2026, 12, 1),
        to: DateTime(2026, 12, 7),
      );
      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });

    test('status berbeda berarti tidak sama', () {
      const a = FilterSpec(status: StatusFilter.semua);
      const b = FilterSpec(status: StatusFilter.selesai);
      expect(a == b, isFalse);
    });
  });

  group('FilterSpec.upcomingDefault', () {
    test('rentang besok sampai tujuh hari ke depan', () {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final filter = FilterSpec.upcomingDefault();
      expect(filter.from, today.add(const Duration(days: 1)));
      expect(filter.to, today.add(const Duration(days: 7)));
      expect(filter.isUpcomingDefault, isTrue);
    });
  });
}
