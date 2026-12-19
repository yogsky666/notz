import 'package:flutter/material.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/dates.dart';
import '../data/note_model.dart';

class NoteCard extends StatelessWidget {
  const NoteCard({
    super.key,
    required this.note,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  final Note note;
  final ValueChanged<bool> onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final done = note.isDone;
    final color = note.color;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 10, 8, 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Checkbox(
              value: done,
              onChanged: (value) => onToggle(value ?? false),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    note.title,
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      decoration: done ? TextDecoration.lineThrough : null,
                      color: done ? AppColors.inkSoft : null,
                    ),
                  ),
                  if (note.listTitle != null && color != null) ...[
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: color.background,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        note.listTitle!,
                        style: TextStyle(
                          fontSize: 11,
                          color: color.text,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                  if (note.dueTime != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      formatTimeOfDay(note.dueTime!),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                  if (note.detail.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      note.detail,
                      style: Theme.of(context).textTheme.bodySmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            PopupMenuButton<String>(
              tooltip: 'Opsi catatan',
              icon: const Icon(Icons.more_horiz),
              onSelected: (value) {
                if (value == 'edit') {
                  onEdit();
                } else {
                  onDelete();
                }
              },
              itemBuilder: (context) => const [
                PopupMenuItem(
                  value: 'edit',
                  child: Text(AppStrings.formNoteEdit),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Text(AppStrings.deleteNote),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
