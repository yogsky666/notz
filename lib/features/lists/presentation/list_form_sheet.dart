import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../data/list_model.dart';
import '../data/list_repository.dart';

Future<void> showListFormSheet(
  BuildContext context, {
  required String userId,
  TaskList? existing,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => ListFormSheet(userId: userId, existing: existing),
  );
}

class ListFormSheet extends ConsumerStatefulWidget {
  const ListFormSheet({super.key, required this.userId, this.existing});
  final String userId;
  final TaskList? existing;

  @override
  ConsumerState<ListFormSheet> createState() => _ListFormSheetState();
}

class _ListFormSheetState extends ConsumerState<ListFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late String _colorKey;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.existing?.title ?? '');
    _colorKey =
        widget.existing?.colorKey ??
        AppColors.categoryPalette.first.name.toLowerCase();
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    setState(() => _saving = true);
    try {
      final repo = ref.read(listRepositoryProvider);
      if (widget.existing == null) {
        await repo.create(
          userId: widget.userId,
          title: _title.text.trim(),
          colorKey: _colorKey,
        );
      } else {
        await repo.update(
          id: widget.existing!.id,
          title: _title.text.trim(),
          colorKey: _colorKey,
        );
      }
      ref.invalidate(listsProvider(widget.userId));
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.existing == null
                  ? AppStrings.listCreated
                  : AppStrings.listUpdated,
            ),
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text(AppStrings.listSaveFailed)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + keyboardHeight),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.existing == null ? 'Buat kategori' : 'Ubah kategori',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _title,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Judul kategori',
                hintText: 'Misalnya Kerja atau Pribadi',
              ),
              validator: (v) => (v ?? '').trim().isEmpty
                  ? 'Judul kategori wajib diisi.'
                  : null,
            ),
            const SizedBox(height: 16),
            Text(
              'Warna kategori',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final color in AppColors.categoryPalette)
                  ChoiceChip(
                    label: Text(color.name),
                    selected: _colorKey == color.name.toLowerCase(),
                    onSelected: (_) =>
                        setState(() => _colorKey = color.name.toLowerCase()),
                    backgroundColor: color.background,
                    selectedColor: color.background,
                    labelStyle: TextStyle(
                      color: color.text,
                      fontWeight: FontWeight.w500,
                    ),
                    side: BorderSide(
                      color: _colorKey == color.name.toLowerCase()
                          ? color.text
                          : AppColors.hairline,
                    ),
                  ),
              ],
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
                  : Text(
                      widget.existing == null
                          ? 'Simpan kategori'
                          : 'Simpan perubahan',
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
