import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/dates.dart';
import '../data/note_filter.dart';

Future<FilterSpec?> showFilterSheet(BuildContext context, FilterSpec initial) {
  return showModalBottomSheet<FilterSpec>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _FilterSheet(initial: initial),
  );
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({required this.initial});
  final FilterSpec initial;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late DateTime? _from = widget.initial.from;
  late DateTime? _to = widget.initial.to;
  late StatusFilter _status = widget.initial.status;
  String? _error;

  Future<void> _pick(bool isFrom) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: (isFrom ? _from : _to) ?? dateOnly(DateTime.now()),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      helpText: isFrom ? 'Tanggal awal' : 'Tanggal akhir',
    );
    if (picked != null) {
      setState(() {
        if (isFrom) {
          _from = picked;
        } else {
          _to = picked;
        }
        _error = null;
      });
    }
  }

  String _label(DateTime? value) => value == null
      ? AppStrings.allRange
      : DateFormat('d MMM y', 'id').format(value);

  @override
  Widget build(BuildContext context) {
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + keyboardHeight),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            AppStrings.filterTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _pick(true),
                  icon: const Icon(Icons.calendar_today, size: 18),
                  label: Text('${AppStrings.fromLabel}: ${_label(_from)}'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _pick(false),
                  icon: const Icon(Icons.calendar_today, size: 18),
                  label: Text('${AppStrings.toLabel}: ${_label(_to)}'),
                ),
              ),
            ],
          ),
          if (_from != null || _to != null)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => setState(() {
                  _from = null;
                  _to = null;
                  _error = null;
                }),
                child: const Text(AppStrings.clearRange),
              ),
            ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final entry in const [
                (StatusFilter.semua, AppStrings.statusAll),
                (StatusFilter.selesai, AppStrings.statusDone),
                (StatusFilter.tidakSelesai, AppStrings.statusNot),
              ])
                ChoiceChip(
                  label: Text(entry.$2),
                  selected: _status == entry.$1,
                  onSelected: (_) => setState(() => _status = entry.$1),
                  selectedColor: AppColors.ringTrack,
                ),
            ],
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  Icons.error_outline,
                  size: 18,
                  color: Theme.of(context).colorScheme.error,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    _error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Batal'),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => Navigator.pop(context, const FilterSpec()),
                child: const Text(AppStrings.resetFilter),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: () {
                  if (_from != null && _to != null && _from!.isAfter(_to!)) {
                    setState(
                      () => _error =
                          'Tanggal awal tidak boleh sesudah tanggal akhir.',
                    );
                    return;
                  }
                  Navigator.pop(
                    context,
                    FilterSpec(from: _from, to: _to, status: _status),
                  );
                },
                child: const Text(AppStrings.applyFilter),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
