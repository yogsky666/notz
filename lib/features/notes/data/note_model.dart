import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class Note {
  const Note({
    required this.id,
    required this.title,
    required this.detail,
    required this.dueDate,
    this.dueTime,
    this.completedAt,
    this.listId,
    this.listTitle,
    this.listColorKey,
  });

  final String id;
  final String title;
  final String detail;
  final DateTime dueDate;
  final TimeOfDay? dueTime;
  final DateTime? completedAt;
  final String? listId;
  final String? listTitle;
  final String? listColorKey;

  bool get isDone => completedAt != null;

  CategoryColor? get color =>
      listColorKey == null ? null : AppColors.byKey(listColorKey!);

  static TimeOfDay? parseTimeOfDay(String? value) {
    if (value == null) {
      return null;
    }
    final parts = value.split(':');
    return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
  }

  factory Note.fromMap(Map<String, dynamic> map) {
    final list = map['lists'] as Map<String, dynamic>?;
    return Note(
      id: map['id'] as String,
      title: map['title'] as String,
      detail: (map['detail'] as String?) ?? '',
      dueDate: DateTime.parse(map['due_date'] as String),
      dueTime: parseTimeOfDay(map['due_time'] as String?),
      completedAt: (map['completed_at'] as String?) == null
          ? null
          : DateTime.parse(map['completed_at'] as String),
      listId: map['list_id'] as String?,
      listTitle: list?['title'] as String?,
      listColorKey: list?['color_key'] as String?,
    );
  }
}

class TodaySnapshot {
  const TodaySnapshot({
    required this.pending,
    required this.completedToday,
    required this.progress,
  });

  final List<Note> pending;
  final List<Note> completedToday;
  final double progress;
}
