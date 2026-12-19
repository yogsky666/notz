import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/dates.dart';
import '../../lists/data/list_repository.dart';
import '../../lists/data/list_model.dart';
import '../data/note_model.dart';
import '../data/note_repository.dart';

Future<void> showNoteFormSheet(
  BuildContext context, {
  required String userId,
  Note? existing,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => NoteFormSheet(userId: userId, existing: existing),
  );
}

class NoteFormSheet extends ConsumerStatefulWidget {
  const NoteFormSheet({super.key, required this.userId, this.existing});
  final String userId;
  final Note? existing;

  @override
  ConsumerState<NoteFormSheet> createState() => _NoteFormSheetState();
}

class _NoteFormSheetState extends ConsumerState<NoteFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _detail;
  late DateTime _date;
  TimeOfDay? _time;
  String? _listId;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _title = TextEditingController(text: existing?.title ?? '');
    _detail = TextEditingController(text: existing?.detail ?? '');
    _date = existing?.dueDate ?? dateOnly(DateTime.now());
    _time = existing?.dueTime;
    _listId = existing?.listId;
  }

  @override
  void dispose() {
    _title.dispose();
    _detail.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      helpText: 'Pilih tanggal',
    );
    if (picked != null) {
      setState(() => _date = picked);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time ?? const TimeOfDay(hour: 8, minute: 0),
      helpText: 'Pilih waktu',
    );
    if (picked != null) {
      setState(() => _time = picked);
    }
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    setState(() => _saving = true);
    try {
      final repo = ref.read(noteRepositoryProvider);
      if (widget.existing == null) {
        await repo.create(
          userId: widget.userId,
          title: _title.text.trim(),
          detail: _detail.text.trim(),
          dueDate: _date,
          dueTime: _time,
          listId: _listId,
        );
      } else {
        await repo.update(
          id: widget.existing!.id,
          title: _title.text.trim(),
          detail: _detail.text.trim(),
          dueDate: _date,
          dueTime: _time,
          listId: _listId,
        );
      }
      ref.invalidate(todayProvider(widget.userId));
      ref.invalidate(listsProvider(widget.userId));
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.existing == null
                  ? AppStrings.noteCreated
                  : AppStrings.noteUpdated,
            ),
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text(AppStrings.noteSaveFailed)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
    final listsAsync = ref.watch(listsProvider(widget.userId));
    final lists = listsAsync is AsyncData<ListsSnapshot>
        ? listsAsync.value.lists
        : const <ListWithCount>[];
    final validIds = lists.map((entry) => entry.list.id).toSet();
    final selectedList = validIds.contains(_listId) ? _listId : null;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + keyboardHeight),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.existing == null
                    ? AppStrings.formNoteCreate
                    : AppStrings.formNoteEdit,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _title,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: AppStrings.fieldTitle,
                  hintText: AppStrings.hintTitle,
                ),
                validator: (v) =>
                    (v ?? '').trim().isEmpty ? 'Judul wajib diisi.' : null,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickDate,
                      icon: const Icon(Icons.calendar_today, size: 18),
                      label: Text(
                        DateFormat('EEE, d MMM y', 'id').format(_date),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickTime,
                      icon: const Icon(Icons.schedule, size: 18),
                      label: Text(
                        _time == null
                            ? AppStrings.allDay
                            : formatTimeOfDay(_time!),
                      ),
                    ),
                  ),
                ],
              ),
              if (_time != null)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => setState(() => _time = null),
                    child: const Text(AppStrings.removeTime),
                  ),
                ),
              const SizedBox(height: 4),
              DropdownButtonFormField<String?>(
                initialValue: selectedList,
                decoration: const InputDecoration(labelText: 'Kategori'),
                items: [
                  const DropdownMenuItem(
                    value: null,
                    child: Text(AppStrings.noCategory),
                  ),
                  for (final entry in lists)
                    DropdownMenuItem(
                      value: entry.list.id,
                      child: Text(entry.list.title),
                    ),
                ],
                onChanged: (value) => setState(() => _listId = value),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _detail,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: AppStrings.fieldDetail,
                  hintText: AppStrings.hintDetail,
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text(AppStrings.saveNote),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
