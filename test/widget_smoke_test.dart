import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notz/core/supabase/supabase_providers.dart';
import 'package:notz/core/widgets/empty_state.dart';
import 'package:notz/core/widgets/progress_ring.dart';
import 'package:notz/features/notes/data/note_model.dart';
import 'package:notz/features/notes/presentation/note_card.dart';
import 'package:notz/features/shell/app_shell.dart';

void main() {
  testWidgets('EmptyState menampilkan judul dan penjelasan', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: EmptyState(
            icon: Icons.event_outlined,
            title: 'Belum ada tugas',
            description: 'Tambah tugas lewat tombol tambah.',
          ),
        ),
      ),
    );
    expect(find.text('Belum ada tugas'), findsOneWidget);
    expect(find.text('Tambah tugas lewat tombol tambah.'), findsOneWidget);
  });

  testWidgets('ProgressRing menampilkan angka persen', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: ProgressRing(value: 0.5))),
    );
    expect(find.text('50%'), findsOneWidget);
  });

  testWidgets('NoteCard menampilkan judul, chip kategori, dan waktu', (
    tester,
  ) async {
    final note = Note(
      id: '1234567890abcdef',
      title: 'Tinjau mockup Q3',
      detail: 'Bawa catatan',
      dueDate: DateTime(2026, 12, 19),
      dueTime: const TimeOfDay(hour: 10, minute: 0),
      listId: 'l1',
      listTitle: 'Kerja',
      listColorKey: 'violet',
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: NoteCard(
            note: note,
            onToggle: (_) {},
            onEdit: () {},
            onDelete: () {},
          ),
        ),
      ),
    );
    expect(find.text('Tinjau mockup Q3'), findsOneWidget);
    expect(find.text('Kerja'), findsOneWidget);
    expect(find.text('10:00'), findsOneWidget);
  });

  testWidgets('AppShell menampilkan empat tujuan navigasi', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [currentUserIdProvider.overrideWith((ref) => null)],
        child: const MaterialApp(home: AppShell()),
      ),
    );
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Upcoming'), findsOneWidget);
    expect(find.text('Lists'), findsOneWidget);
    expect(find.text('Done'), findsOneWidget);
  });
}
