import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/progress_ring.dart';
import '../../../core/widgets/state_views.dart';
import '../../lists/data/list_repository.dart';
import '../../notes/data/note_model.dart';
import '../../notes/data/note_repository.dart';
import '../../notes/presentation/note_card.dart';
import '../../notes/presentation/note_form_sheet.dart';
import '../../profile/data/profile_repository.dart';
import '../../profile/presentation/profile_page.dart';

class TodayPage extends ConsumerWidget {
  const TodayPage({super.key});

  Future<void> _toggle(
    BuildContext context,
    WidgetRef ref,
    String userId,
    Note note,
    bool value,
  ) async {
    try {
      await ref.read(noteRepositoryProvider).setCompleted(note.id, value);
      ref.invalidate(todayProvider(userId));
      ref.invalidate(listsProvider(userId));
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text(AppStrings.noteToggleFailed)),
        );
      }
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    String userId,
    Note note,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(AppStrings.deleteNoteConfirmTitle),
        content: Text('Catatan ${note.title} akan dihapus permanen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirm != true) {
      return;
    }
    try {
      await ref.read(noteRepositoryProvider).delete(note.id);
      ref.invalidate(todayProvider(userId));
      ref.invalidate(listsProvider(userId));
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text(AppStrings.noteDeleted)));
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text(AppStrings.noteDeleteFailed)),
        );
      }
    }
  }

  Widget _noteCard(
    BuildContext context,
    WidgetRef ref,
    String userId,
    Note note,
  ) {
    return NoteCard(
      note: note,
      onToggle: (value) => _toggle(context, ref, userId, note, value),
      onEdit: () => showNoteFormSheet(context, userId: userId, existing: note),
      onDelete: () => _confirmDelete(context, ref, userId, note),
    );
  }

  Widget _avatarButton(BuildContext context, WidgetRef ref, String userId) {
    final profileAsync = ref.watch(profileProvider(userId));
    final profile = profileAsync is AsyncData<Profile>
        ? profileAsync.value
        : null;
    final urlAsync = ref.watch(avatarUrlProvider(profile?.avatarPath));
    final avatarUrl = urlAsync is AsyncData<String?> ? urlAsync.value : null;
    return IconButton(
      tooltip: 'Profil',
      onPressed: () => Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => ProfilePage(userId: userId))),
      icon: CircleAvatar(
        radius: 16,
        backgroundImage: avatarUrl == null ? null : NetworkImage(avatarUrl),
        child: avatarUrl == null ? const Icon(Icons.person, size: 18) : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userId = ref.watch(currentUserIdProvider);
    if (userId == null) {
      return const AppLoading(message: AppStrings.checkingSession);
    }
    final todayAsync = ref.watch(todayProvider(userId));
    final snapshot = todayAsync is AsyncData<TodaySnapshot>
        ? todayAsync.value
        : null;
    final dateLabel = DateFormat('EEE, d MMM, y', 'id').format(DateTime.now());
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dateLabel,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    if (snapshot != null)
                      Text(
                        '${snapshot.pending.length} tugas belum selesai',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                  ],
                ),
              ),
              ProgressRing(value: snapshot?.progress ?? 0),
              _avatarButton(context, ref, userId),
            ],
          ),
          const SizedBox(height: 20),
          Text('Belum selesai', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          todayAsync.when(
            loading: () => const AppLoading(message: AppStrings.loadingToday),
            error: (e, _) => AppError(
              message: 'Tugas gagal dimuat. Detail teknis: $e',
              onRetry: () => ref.invalidate(todayProvider(userId)),
            ),
            data: (data) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (data.pending.isEmpty)
                  const EmptyState(
                    icon: Icons.check_box_outlined,
                    title: 'Belum ada tugas untuk hari ini',
                    description: 'Tugas berjatuh tempo hari ini muncul di sini. Tambah tugas pertama lewat tombol tambah di kanan bawah.',
                  )
                else
                  for (final note in data.pending) ...[
                    _noteCard(context, ref, userId, note),
                    const SizedBox(height: 8),
                  ],
                const SizedBox(height: 8),
                Text(
                  'Selesai hari ini',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                if (data.completedToday.isEmpty)
                  const EmptyState(
                    icon: Icons.task_alt_outlined,
                    title: 'Belum ada yang diselesaikan',
                    description: 'Tugas yang Anda centang hari ini akan tercatat di bagian ini.',
                  )
                else
                  for (final note in data.completedToday) ...[
                    _noteCard(context, ref, userId, note),
                    const SizedBox(height: 8),
                  ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
