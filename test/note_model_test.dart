import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notz/features/notes/data/note_model.dart';

void main() {
  test('fromMap membaca kolom dasar, waktu, dan kategori tertanam', () {
    final note = Note.fromMap({
      'id': '123e4567-e89b-12d3-a456-426614174000',
      'title': 'Tinjau mockup',
      'detail': 'Bawa catatan',
      'due_date': '2026-12-19',
      'due_time': '09:30:00',
      'completed_at': null,
      'list_id': 'l1',
      'lists': {'title': 'Kerja', 'color_key': 'violet'},
    });
    expect(note.title, 'Tinjau mockup');
    expect(note.dueDate, DateTime(2026, 12, 19));
    expect(note.dueTime, const TimeOfDay(hour: 9, minute: 30));
    expect(note.isDone, isFalse);
    expect(note.listTitle, 'Kerja');
    expect(note.color, isNotNull);
  });

  test('fromMap tanpa kategori dan tanpa waktu tetap sah', () {
    final note = Note.fromMap({
      'id': 'x',
      'title': 'Beli susu',
      'detail': '',
      'due_date': '2026-12-20',
      'due_time': null,
      'completed_at': '2026-12-20T08:00:00.000Z',
      'list_id': null,
      'lists': null,
    });
    expect(note.dueTime, isNull);
    expect(note.listTitle, isNull);
    expect(note.isDone, isTrue);
  });
}
