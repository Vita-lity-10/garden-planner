import '../../models/garden_task.dart';

/// Часові категорії для фільтра завдань (FR-27).
enum TaskFilter {
  all('Усі'),
  today('Сьогодні'),
  upcoming('Майбутні'),
  overdue('Прострочені'),
  done('Виконані');

  const TaskFilter(this.label);

  final String label;

  /// Чи підходить завдання під цю категорію.
  bool matches(GardenTask task) {
    switch (this) {
      case TaskFilter.all:
        return true;
      case TaskFilter.today:
        return task.isToday;
      case TaskFilter.upcoming:
        return task.isUpcoming;
      case TaskFilter.overdue:
        return task.status == TaskStatus.overdue;
      case TaskFilter.done:
        return task.isDone;
    }
  }
}
