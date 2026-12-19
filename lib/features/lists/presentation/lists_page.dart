import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/state_views.dart';
import '../data/list_model.dart';
import '../data/list_repository.dart';
import 'list_detail_page.dart';
import 'list_form_sheet.dart';

class ListsPage extends ConsumerWidget {
  const ListsPage({super.key});

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    String userId,
    TaskList list,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus kategori?'),
        content: Text(
          'Kategori ${list.title} akan dihapus. Catatan di dalamnya tidak ikut terhapus dan menjadi tanpa kategori.',
        ),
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
      await ref.read(listRepositoryProvider).delete(list.id);
      ref.invalidate(listsProvider(userId));
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text(AppStrings.listDeleted)));
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text(AppStrings.listDeleteFailed)),
        );
      }
    }
  }

  void _openOptions(
    BuildContext context,
    WidgetRef ref,
    String userId,
    TaskList list,
  ) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Ubah kategori'),
              onTap: () {
                Navigator.pop(ctx);
                showListFormSheet(context, userId: userId, existing: list);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline),
              title: const Text('Hapus kategori'),
              onTap: () {
                Navigator.pop(ctx);
                _confirmDelete(context, ref, userId, list);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userId = ref.watch(currentUserIdProvider);
    if (userId == null) {
      return const AppLoading(message: AppStrings.checkingSession);
    }
    final snapshot = ref.watch(listsProvider(userId));
    return SafeArea(
      child: snapshot.when(
        loading: () => const AppLoading(message: AppStrings.loadingLists),
        error: (e, _) => AppError(
          message: 'Kategori gagal dimuat. Detail teknis: $e',
          onRetry: () => ref.invalidate(listsProvider(userId)),
        ),
        data: (data) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            Text('Lists', style: Theme.of(context).textTheme.headlineMedium),
            Text(
              'Kategori mengelompokkan catatan Anda',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            _AllTasksCard(count: data.totalActive),
            const SizedBox(height: 12),
            if (data.lists.isEmpty)
              const EmptyState(
                icon: Icons.label_outline,
                title: 'Belum ada kategori',
                description: 'Buat kategori pertama, misalnya Kerja atau Pribadi, lewat tombol tambah di kanan bawah.',
              )
            else
              for (final entry in data.lists) ...[
                _CategoryCard(
                  entry: entry,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          ListDetailPage(userId: userId, list: entry.list),
                    ),
                  ),
                  onOptions: () =>
                      _openOptions(context, ref, userId, entry.list),
                ),
                const SizedBox(height: 12),
              ],
          ],
        ),
      ),
    );
  }
}

class _AllTasksCard extends StatelessWidget {
  const _AllTasksCard({required this.count});
  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.layers_outlined, color: Colors.white),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Semua tugas',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            '$count',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.entry,
    required this.onTap,
    required this.onOptions,
  });
  final ListWithCount entry;
  final VoidCallback onTap;
  final VoidCallback onOptions;

  @override
  Widget build(BuildContext context) {
    final color = entry.list.color;
    return Material(
      color: color.background,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: Colors.white,
                child: Icon(Icons.label_outline, size: 18, color: color.text),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  entry.list.title,
                  style: TextStyle(
                    color: color.text,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Text(
                '${entry.activeCount}',
                style: TextStyle(
                  color: color.text,
                  fontWeight: FontWeight.w700,
                ),
              ),
              IconButton(
                onPressed: onOptions,
                icon: Icon(Icons.more_horiz, color: color.text),
                tooltip: 'Opsi kategori',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
