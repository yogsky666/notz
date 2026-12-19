import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/state_views.dart';
import '../data/list_model.dart';
import '../data/list_repository.dart';

class ListDetailPage extends ConsumerWidget {
  const ListDetailPage({super.key, required this.userId, required this.list});
  final String userId;
  final TaskList list;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final key = (userId: userId, listId: list.id);
    final notes = ref.watch(listNotesProvider(key));
    return Scaffold(
      appBar: AppBar(title: Text(list.title)),
      body: notes.when(
        loading: () => const AppLoading(message: AppStrings.loadingNotes),
        error: (e, _) => AppError(
          message: 'Catatan gagal dimuat. Detail teknis: $e',
          onRetry: () => ref.invalidate(listNotesProvider(key)),
        ),
        data: (rows) {
          if (rows.isEmpty) {
            return const EmptyState(
              icon: Icons.note_alt_outlined,
              title: 'Belum ada catatan di kategori ini',
              description: 'Catatan yang Anda buat dengan kategori ini akan muncul di sini.',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            itemCount: rows.length,
            separatorBuilder: (_, _) => const Divider(),
            itemBuilder: (context, index) {
              final row = rows[index];
              final done = row['completed_at'] != null;
              final due = DateTime.parse(row['due_date'] as String);
              final label = DateFormat('d MMM y', 'id').format(due);
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  done ? Icons.check_circle : Icons.radio_button_unchecked,
                  color: done ? AppColors.primary : AppColors.inkSoft,
                ),
                title: Text(row['title'] as String),
                subtitle: Text('$label. ${done ? 'Selesai' : 'Aktif'}'),
              );
            },
          );
        },
      ),
    );
  }
}
