import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_strings.dart';
import '../../lists/data/list_repository.dart';
import '../data/note_model.dart';
import '../data/note_repository.dart';
import 'note_form_sheet.dart';
import '../../../core/notifications/notification_service.dart';

Future<void> toggleNote(
  BuildContext context,
  WidgetRef ref,
  String userId,
  Note note,
  bool value, {
  VoidCallback? onChanged,
}) async {
  try {
    await ref.read(noteRepositoryProvider).setCompleted(note.id, value);
    ref.invalidate(todayProvider(userId));
    ref.invalidate(listsProvider(userId));
    await ref.read(notificationServiceProvider).syncForUser(userId);
    onChanged?.call();
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.noteToggleFailed)),
      );
    }
  }
}

Future<void> editNote(
  BuildContext context,
  String userId,
  Note note, {
  VoidCallback? onChanged,
}) async {
  await showNoteFormSheet(context, userId: userId, existing: note);
  onChanged?.call();
}

Future<void> deleteNote(
  BuildContext context,
  WidgetRef ref,
  String userId,
  Note note, {
  VoidCallback? onChanged,
}) async {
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
    onChanged?.call();
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text(AppStrings.noteDeleted)));
    }
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.noteDeleteFailed)),
      );
    }
  }
}
