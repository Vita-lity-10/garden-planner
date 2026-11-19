/// Типи садових робіт.
enum TaskType {
  watering('Полив'),
  feeding('Підживлення'),
  planting('Висаджування'),
  pruning('Обрізання'),
  harvesting('Збирання врожаю'),
  other('Інші роботи');

  const TaskType(this.label);

  final String label;
}

/// «Прострочене» не зберігається, а обчислюється з дати.
enum TaskStatus {
  planned('Заплановане'),
  overdue('Прострочене'),
  done('Виконане');

  const TaskStatus(this.label);

  final String label;
}

DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// Садове завдання.
class GardenTask {
  GardenTask({
    required this.id,
    required this.title,
    required this.type,
    required this.date,
    required this.plotId,
    this.plantId,
    this.description = '',
    this.reminderAt,
    this.completedAt,
  });

  final String id;
  String title;
  TaskType type;
  DateTime date;
  String plotId;
  String? plantId; // рослина необов’язкова
  String description;
  DateTime? reminderAt; // дата й час нагадування
  DateTime? completedAt; // коли фактично виконано

  bool get isDone => completedAt != null;

  TaskStatus get status {
    if (isDone) return TaskStatus.done;
    final isPast = _dateOnly(date).isBefore(_dateOnly(DateTime.now()));
    return isPast ? TaskStatus.overdue : TaskStatus.planned;
  }

  bool get isToday =>
      !isDone && _dateOnly(date).isAtSameMomentAs(_dateOnly(DateTime.now()));

  bool get isUpcoming =>
      !isDone && _dateOnly(date).isAfter(_dateOnly(DateTime.now()));
}
