import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/state_views.dart';
import '../../notes/data/note_filter.dart';
import '../../notes/data/note_model.dart';
import '../../notes/presentation/filter_sheet.dart';
import '../data/report_service.dart';

class ReportPage extends ConsumerStatefulWidget {
  const ReportPage({super.key, required this.userId});
  final String userId;

  @override
  ConsumerState<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends ConsumerState<ReportPage> {
  FilterSpec _filter = const FilterSpec();
  List<Note>? _rows;
  bool _loading = true;
  bool _exporting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final rows = await ref
          .read(reportServiceProvider)
          .fetchRows(widget.userId, _filter);
      if (mounted) {
        setState(() {
          _rows = rows;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _error = AppStrings.reportLoadFailed;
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

  Future<void> _export() async {
    final rows = _rows;
    if (rows == null || rows.isEmpty || _exporting) {
      return;
    }
    setState(() => _exporting = true);
    try {
      final service = ref.read(reportServiceProvider);
      final file = await service.exportFile(rows, _filter);
      await service.share(file);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text(AppStrings.reportExported)),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text(AppStrings.reportExportFailed)),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _exporting = false);
      }
    }
  }

  String _formatDay(DateTime date) => DateFormat('d MMM y', 'id').format(date);

  String get _filterSummary {
    if (_filter.isDefault) {
      return 'Semua tanggal, semua status';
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
    } else {
      parts.add(AppStrings.allRange);
    }
    if (_filter.status != StatusFilter.semua) {
      parts.add(
        _filter.status == StatusFilter.selesai
            ? AppStrings.statusDone
            : AppStrings.statusNot,
      );
    }
    return parts.join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final rows = _rows;
    final canExport = rows != null && rows.isNotEmpty && !_exporting;
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.reportTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.filterActiveLabel,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 2),
                    Text(_filterSummary),
                  ],
                ),
              ),
              TextButton.icon(
                onPressed: _openFilter,
                icon: const Icon(Icons.filter_alt_outlined, size: 18),
                label: const Text(AppStrings.changeFilter),
              ),
            ],
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: canExport ? _export : null,
            icon: _exporting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.download_outlined),
            label: const Text(AppStrings.reportExport),
          ),
          const SizedBox(height: 6),
          Text(
            AppStrings.reportExportHint,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          if (_loading)
            const AppLoading(message: AppStrings.loadingReport)
          else if (_error != null)
            AppError(message: _error!, onRetry: _load)
          else if (rows == null || rows.isEmpty)
            const EmptyState(
              icon: Icons.summarize_outlined,
              title: AppStrings.reportEmpty,
              description: AppStrings.reportEmptyDesc,
            )
          else ...[
            Text(
              '${rows.length} ${AppStrings.reportCountLabel}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            for (final note in rows.take(50))
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  note.isDone
                      ? Icons.check_circle
                      : Icons.radio_button_unchecked,
                  color: note.isDone ? AppColors.primary : AppColors.inkSoft,
                ),
                title: Text(note.title),
                subtitle: Text(
                  '${DateFormat('d MMM y', 'id').format(note.dueDate)}. '
                  '${note.isDone ? AppStrings.statusDone : AppStrings.statusNot}. '
                  '${note.listTitle ?? AppStrings.noCategory}',
                ),
              ),
            if (rows.length > 50) ...[
              const SizedBox(height: 8),
              Text(
                '${AppStrings.reportPreviewLimit} File export memuat seluruh ${rows.length} baris.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
        ],
      ),
    );
  }
}
