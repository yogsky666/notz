import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase/supabase_providers.dart';
import '../../../core/utils/dates.dart';
import 'note_model.dart';

class NoteRepository {
  NoteRepository(this._client);
  final SupabaseClient _client;

  static const String _columns = '*, lists(title, color_key)';

  Future<List<Note>> fetchDueOn(String userId, DateTime day) async {
    final rows = await _client
        .from('notes')
        .select(_columns)
        .eq('user_id', userId)
        .eq('due_date', dateKey(day))
        .order('due_time', nullsFirst: true)
        .order('created_at');
    return rows.map(Note.fromMap).toList();
  }

  Future<List<Note>> fetchCompletedOn(String userId, DateTime day) async {
    final start = dateOnly(day);
    final end = start.add(const Duration(days: 1));
    final rows = await _client
        .from('notes')
        .select(_columns)
        .eq('user_id', userId)
        .gte('completed_at', start.toIso8601String())
        .lt('completed_at', end.toIso8601String())
        .order('completed_at');
    return rows.map(Note.fromMap).toList();
  }

  Future<List<Note>> fetchInRange(
    String userId,
    DateTime from,
    DateTime to,
  ) async {
    final rows = await _client
        .from('notes')
        .select(_columns)
        .eq('user_id', userId)
        .gte('due_date', dateKey(from))
        .lte('due_date', dateKey(to))
        .order('due_date')
        .order('due_time', nullsFirst: true);
    return rows.map(Note.fromMap).toList();
  }

  Future<List<Note>> fetchDonePage(
    String userId, {
    DateTime? from,
    DateTime? to,
    required int page,
    int pageSize = 50,
  }) async {
    final todayKey = dateKey(dateOnly(DateTime.now()));
    var query = _client
        .from('notes')
        .select(_columns)
        .eq('user_id', userId)
        .or('due_date.lt.$todayKey,completed_at.not.is.null');
    if (from != null) {
      query = query.gte('due_date', dateKey(from));
    }
    if (to != null) {
      query = query.lte('due_date', dateKey(to));
    }
    final rows = await query
        .order('due_date', ascending: false)
        .range(page * pageSize, page * pageSize + pageSize - 1);
    return rows.map(Note.fromMap).toList();
  }

  Future<void> create({
    required String userId,
    required String title,
    required String detail,
    required DateTime dueDate,
    TimeOfDay? dueTime,
    String? listId,
  }) async {
    await _client.from('notes').insert({
      'user_id': userId,
      'title': title,
      'detail': detail,
      'due_date': dateKey(dueDate),
      'due_time': dueTime == null ? null : timeToDb(dueTime),
      'list_id': listId,
    });
  }

  Future<void> update({
    required String id,
    required String title,
    required String detail,
    required DateTime dueDate,
    TimeOfDay? dueTime,
    String? listId,
  }) async {
    await _client
        .from('notes')
        .update({
          'title': title,
          'detail': detail,
          'due_date': dateKey(dueDate),
          'due_time': dueTime == null ? null : timeToDb(dueTime),
          'list_id': listId,
        })
        .eq('id', id);
  }

  Future<void> setCompleted(String id, bool completed) async {
    await _client
        .from('notes')
        .update({
          'completed_at': completed ? DateTime.now().toIso8601String() : null,
        })
        .eq('id', id);
  }

  Future<void> delete(String id) async {
    await _client.from('notes').delete().eq('id', id);
  }
}

final noteRepositoryProvider = Provider<NoteRepository>(
  (ref) => NoteRepository(ref.watch(supabaseClientProvider)),
);

final todayProvider = FutureProvider.family<TodaySnapshot, String>((
  ref,
  userId,
) async {
  final repo = ref.watch(noteRepositoryProvider);
  final today = dateOnly(DateTime.now());
  final due = await repo.fetchDueOn(userId, today);
  final completedToday = await repo.fetchCompletedOn(userId, today);
  final doneCount = due.where((note) => note.isDone).length;
  return TodaySnapshot(
    pending: due.where((note) => !note.isDone).toList(),
    completedToday: completedToday,
    progress: due.isEmpty ? 0.0 : doneCount / due.length,
  );
});
