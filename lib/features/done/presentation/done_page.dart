import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/state_views.dart';
import '../../notes/data/note_filter.dart';
import '../../notes/data/note_model.dart';
import '../../notes/data/note_repository.dart';
import '../../notes/presentation/filter_sheet.dart';
import '../../notes/presentation/note_actions.dart';
import '../../notes/presentation/note_card.dart';
import '../../report/presentation/report_page.dart';

class DonePage extends ConsumerStatefulWidget {
  const DonePage({super.key});

  @override
  ConsumerState<DonePage> createState() => _DonePageState();
}

class _DonePageState extends ConsumerState<DonePage> {
  static const int _pageSize = 50;

  FilterSpec _filter = const FilterSpec();
  List<Note> _notes = const [];
  int _page = 0;
  bool _hasMore = true;
  bool _loading = true;
  bool _loadingMore = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load(reset: true));
  }

  Future<void> _load({required bool reset}) async {
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) {
      return;
    }
    if (reset) {
      setState(() {
        _loading = true;
        _error = null;
        _notes = const [];
        _page = 0;
        _hasMore = true;
      });
    } else {
      setState(() => _loadingMore = true);
    }
    try {
      final rows = await ref
          .read(noteRepositoryProvider)
          .fetchDonePage(
            userId,
            from: _filter.from,
            to: _filter.to,
            page: _page,
          );
      final filtered = rows.where(_filter.matches).toList();
      if (mounted) {
        setState(() {
          _notes = [..._notes, ...filtered];
          _hasMore = rows.length == _pageSize;
          _loading = false;
          _loadingMore = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _error = AppStrings.doneLoadFailed;
          _loading = false;
          _loadingMore = false;
        });
      }
    }
  }

  Future<void> _loadMore() async {
    setState(() => _page = _page + 1);
    await _load(reset: false);
  }

  Future<void> _openFilter() async {
    final result = await showFilterSheet(context, _filter);
    if (result == null) {
      return;
    }
    setState(() => _filter = result);
    await _load(reset: true);
  }

  String _formatDay(DateTime date) => DateFormat('d MMM y', 'id').format(date);

  String get _subtitle {
    if (_filter.isDefault) {
      return AppStrings.doneSubtitle;
    }
    final parts = <String>[];
    if (_filter.from != null && _filter.to != null) {
      parts.add(
        '${_formatDay(_filter.from!)} sampai ${_formatDay(_filter.to!)}',
      );
    } else if (_filter.from != null) {
      parts.add('Dari ${_formatDay(_filter.from!)}');
    } else if (_filter.to != null) {
      parts.add('Sampai ${_formatDay(_filter.to!)}');
    }
    if (_filter.status != StatusFilter.semua) {
      parts.add(
        _filter.status == StatusFilter.selesai
            ? AppStrings.statusDone
            : AppStrings.statusNot,
      );
    }
    return 'Filter: ${parts.join(', ')}';
  }

  @override
  Widget build(BuildContext context) {
    final userId = ref.watch(currentUserIdProvider);
    if (userId == null) {
      return const AppLoading(message: AppStrings.checkingSession);
    }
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
                      'Done',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    Text(
                      _subtitle,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: _openFilter,
                icon: Icon(
                  _filter.isDefault
                      ? Icons.filter_alt_outlined
                      : Icons.filter_alt,
                ),
                tooltip: AppStrings.filterTitle,
              ),
              TextButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => ReportPage(userId: userId)),
                ),
                icon: const Icon(Icons.summarize_outlined),
                label: const Text('Report'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_loading)
            const AppLoading(message: AppStrings.loadingDone)
          else if (_error != null)
            AppError(message: _error!, onRetry: () => _load(reset: true))
          else if (_notes.isEmpty)
            EmptyState(
              icon: _filter.isDefault
                  ? Icons.history
                  : Icons.filter_alt_off_outlined,
              title: _filter.isDefault
                  ? 'Riwayat masih kosong'
                  : 'Tidak ada catatan yang cocok',
              description: _filter.isDefault
                  ? 'Setelah ada tugas yang selesai atau terlewat, semuanya tercatat di sini.'
                  : 'Ubah status atau rentang tanggal untuk melihat catatan lain.',
            )
          else ...[
            for (final note in _notes) ...[
              NoteCard(
                note: note,
                onToggle: (value) => toggleNote(
                  context,
                  ref,
                  userId,
                  note,
                  value,
                  onChanged: () => _load(reset: true),
                ),
                onEdit: () => editNote(
                  context,
                  userId,
                  note,
                  onChanged: () => _load(reset: true),
                ),
                onDelete: () => deleteNote(
                  context,
                  ref,
                  userId,
                  note,
                  onChanged: () => _load(reset: true),
                ),
              ),
              const SizedBox(height: 8),
            ],
            if (_hasMore)
              Center(
                child: TextButton(
                  onPressed: _loadingMore ? null : _loadMore,
                  child: _loadingMore
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text(AppStrings.loadMore),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
