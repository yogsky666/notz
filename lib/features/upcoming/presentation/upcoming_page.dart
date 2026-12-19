import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../../../core/utils/dates.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/state_views.dart';
import '../../notes/data/note_filter.dart';
import '../../notes/data/note_model.dart';
import '../../notes/data/note_repository.dart';
import '../../notes/presentation/filter_sheet.dart';
import '../../notes/presentation/note_actions.dart';
import '../../notes/presentation/note_card.dart';

class UpcomingPage extends ConsumerStatefulWidget {
  const UpcomingPage({super.key});

  @override
  ConsumerState<UpcomingPage> createState() => _UpcomingPageState();
}

class _UpcomingPageState extends ConsumerState<UpcomingPage> {
  FilterSpec _filter = FilterSpec.upcomingDefault();
  List<Note> _all = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) {
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final from = _filter.from ?? dateOnly(DateTime.now());
      final to = _filter.to ?? from.add(const Duration(days: 365));
      final notes = await ref
          .read(noteRepositoryProvider)
          .fetchInRange(userId, from, to);
      if (mounted) {
        setState(() {
          _all = notes;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _error = AppStrings.upcomingLoadFailed;
          _loading = false;
        });
      }
    }
  }

  Future<void> _openFilter() async {
    final result = await showFilterSheet(context, _filter);
    if (result == null) {
      return;
    }
    setState(() => _filter = result);
    await _load();
  }

  String _formatDay(DateTime date) => DateFormat('d MMM y', 'id').format(date);

  String get _rangeLabel {
    if (_filter.isUpcomingDefault) {
      return '7 hari ke depan';
    }
    final range = switch ((_filter.from, _filter.to)) {
      (final f, final t) when f != null && t != null =>
        '${_formatDay(f)} sampai ${_formatDay(t)}',
      (final f, _) when f != null => 'Dari ${_formatDay(f)}',
      (_, final t) when t != null => 'Sampai ${_formatDay(t)}',
      _ => AppStrings.allRange,
    };
    if (_filter.status == StatusFilter.semua) {
      return range;
    }
    final status = _filter.status == StatusFilter.selesai
        ? AppStrings.statusDone
        : AppStrings.statusNot;
    return '$range. Status: $status';
  }

  String _groupLabel(DateTime date) {
    final tomorrow = dateOnly(DateTime.now()).add(const Duration(days: 1));
    if (dateKey(date) == dateKey(tomorrow)) {
      return 'Besok, ${DateFormat('EEE, d MMM', 'id').format(date)}';
    }
    return DateFormat('EEE, d MMM y', 'id').format(date);
  }

  @override
  Widget build(BuildContext context) {
    final userId = ref.watch(currentUserIdProvider);
    if (userId == null) {
      return const AppLoading(message: AppStrings.checkingSession);
    }
    final visible = _all.where(_filter.matches).toList();
    final groups = <String, List<Note>>{};
    for (final note in visible) {
      groups.putIfAbsent(dateKey(note.dueDate), () => []).add(note);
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
                      'Upcoming',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    Text(
                      _rangeLabel,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: _openFilter,
                icon: Icon(
                  _filter.isUpcomingDefault
                      ? Icons.filter_alt_outlined
                      : Icons.filter_alt,
                ),
                tooltip: AppStrings.filterTitle,
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_loading)
            const AppLoading(message: AppStrings.loadingUpcoming)
          else if (_error != null)
            AppError(message: _error!, onRetry: _load)
          else if (_all.isEmpty)
            EmptyState(
              icon: Icons.event_outlined,
              title: 'Tidak ada tugas dalam rentang ini',
              description: _filter.isUpcomingDefault
                  ? 'Tambah tugas lewat tombol tambah di kanan bawah.'
                  : 'Ubah rentang tanggal lewat tombol filter, atau tambah tugas baru.',
            )
          else if (visible.isEmpty)
            const EmptyState(
              icon: Icons.filter_alt_off_outlined,
              title: 'Tidak ada catatan yang cocok',
              description: 'Ubah status atau rentang tanggal untuk melihat catatan lain.',
            )
          else
            for (final entry in groups.entries) ...[
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _groupLabel(entry.value.first.dueDate),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.hairline,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '${entry.value.length} tugas',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              for (final note in entry.value) ...[
                NoteCard(
                  note: note,
                  onToggle: (value) => toggleNote(
                    context,
                    ref,
                    userId,
                    note,
                    value,
                    onChanged: _load,
                  ),
                  onEdit: () =>
                      editNote(context, userId, note, onChanged: _load),
                  onDelete: () =>
                      deleteNote(context, ref, userId, note, onChanged: _load),
                ),
                const SizedBox(height: 8),
              ],
              const SizedBox(height: 8),
            ],
        ],
      ),
    );
  }
}
