import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase/supabase_providers.dart';
import 'list_model.dart';

class ListRepository {
  ListRepository(this._client);
  final SupabaseClient _client;

  Future<ListsSnapshot> fetchSnapshot(String userId) async {
    final rows = await _client
        .from('lists')
        .select()
        .eq('user_id', userId)
        .order('created_at');
    final activeNotes = await _client
        .from('notes')
        .select('list_id')
        .eq('user_id', userId)
        .filter('completed_at', 'is', null);
    final counts = <String, int>{};
    var total = 0;
    for (final row in activeNotes) {
      total++;
      final listId = row['list_id'] as String?;
      if (listId != null) {
        counts[listId] = (counts[listId] ?? 0) + 1;
      }
    }
    final lists = rows
        .map(
          (row) => ListWithCount(
            list: TaskList.fromMap(row),
            activeCount: counts[row['id'] as String] ?? 0,
          ),
        )
        .toList();
    return ListsSnapshot(lists: lists, totalActive: total);
  }

  Future<void> create({
    required String userId,
    required String title,
    required String colorKey,
  }) async {
    await _client.from('lists').insert({
      'user_id': userId,
      'title': title,
      'color_key': colorKey,
    });
  }

  Future<void> update({
    required String id,
    required String title,
    required String colorKey,
  }) async {
    await _client
        .from('lists')
        .update({'title': title, 'color_key': colorKey})
        .eq('id', id);
  }

  Future<void> delete(String id) async {
    await _client.from('lists').delete().eq('id', id);
  }

  Future<List<Map<String, dynamic>>> fetchNotesInList({
    required String userId,
    required String listId,
  }) async {
    return _client
        .from('notes')
        .select('title, due_date, completed_at')
        .eq('user_id', userId)
        .eq('list_id', listId)
        .order('due_date');
  }
}

final listRepositoryProvider = Provider<ListRepository>(
  (ref) => ListRepository(ref.watch(supabaseClientProvider)),
);

final listsProvider = FutureProvider.family<ListsSnapshot, String>(
  (ref, userId) => ref.watch(listRepositoryProvider).fetchSnapshot(userId),
);

final listNotesProvider =
    FutureProvider.family<
      List<Map<String, dynamic>>,
      ({String userId, String listId})
    >(
      (ref, key) => ref
          .watch(listRepositoryProvider)
          .fetchNotesInList(userId: key.userId, listId: key.listId),
    );
