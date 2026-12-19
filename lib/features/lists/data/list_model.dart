import '../../../core/theme/app_colors.dart';

class TaskList {
  const TaskList({
    required this.id,
    required this.title,
    required this.colorKey,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String colorKey;
  final DateTime createdAt;

  factory TaskList.fromMap(Map<String, dynamic> map) => TaskList(
    id: map['id'] as String,
    title: map['title'] as String,
    colorKey: map['color_key'] as String,
    createdAt: DateTime.parse(map['created_at'] as String),
  );

  CategoryColor get color => AppColors.byKey(colorKey);
}

class ListWithCount {
  const ListWithCount({required this.list, required this.activeCount});
  final TaskList list;
  final int activeCount;
}

class ListsSnapshot {
  const ListsSnapshot({required this.lists, required this.totalActive});
  final List<ListWithCount> lists;
  final int totalActive;
}
