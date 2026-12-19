import '../../../core/utils/dates.dart';
import 'note_model.dart';

enum StatusFilter { semua, selesai, tidakSelesai }

class FilterSpec {
  const FilterSpec({this.from, this.to, this.status = StatusFilter.semua});

  final DateTime? from;
  final DateTime? to;
  final StatusFilter status;

  static FilterSpec upcomingDefault() {
    final today = dateOnly(DateTime.now());
    return FilterSpec(
      from: today.add(const Duration(days: 1)),
      to: today.add(const Duration(days: 7)),
    );
  }

  bool get isUpcomingDefault => this == upcomingDefault();

  bool get isDefault =>
      from == null && to == null && status == StatusFilter.semua;

  bool matches(Note note) => switch (status) {
    StatusFilter.semua => true,
    StatusFilter.selesai => note.isDone,
    StatusFilter.tidakSelesai => !note.isDone,
  };

  @override
  bool operator ==(Object other) =>
      other is FilterSpec &&
      other.from == from &&
      other.to == to &&
      other.status == status;

  @override
  int get hashCode => Object.hash(from, to, status);
}
