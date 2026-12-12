import 'package:flutter/foundation.dart';

import '../models/garden_task.dart';
import '../models/plant.dart';
import '../models/plot.dart';

/// Тимчасове сховище даних у пам’яті (замість Firebase).
/// Екрани «слухають» його і перемальовуються, коли дані змінюються.
/// Пізніше цей клас замінимо на роботу з базою даних.
class GardenStore extends ChangeNotifier {
  GardenStore._() {
    loadDemoData();
  }

  static final GardenStore instance = GardenStore._();

  // ---- Користувач ----
  String userName = 'Марія Коваль';
  String greetingName = 'Маріє';
  String userEmail = 'mariia.koval@example.com';
  String? photoUrl; // HTTPS-посилання на фото профілю (null = немає фото)
  bool get hasPhoto => photoUrl != null;
  bool showWelcome = false; // банер після реєстрації
  bool? notificationsAllowed; // null — ще не питали


    // ---- Стан завантаження списків (3.3) ----
  bool isLoading = false;
  String? loadError;

  /// Імітація асинхронного завантаження (пізніше тут буде Cloud Firestore).
  Future<void> loadData() async {
    if (isLoading) return;
    isLoading = true;
    loadError = null;
    notifyListeners(); // екрани покажуть індикатор завантаження
    try {
      await Future.delayed(const Duration(milliseconds: 800));
      _fillDemoGarden();
    } catch (e) {
      loadError = 'Не вдалося завантажити дані. Спробуйте ще раз.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // ---- Дані саду ----
  final List<Plot> plots = [];
  final List<Plant> plants = [];
  final List<GardenTask> tasks = [];

  int _nextId = 100;

  String newId() => (_nextId++).toString();

  /// Повідомляє екранам, що дані змінилися.
  void refresh() => notifyListeners();

  // ---- Пошук ----
  Plot? plotById(String id) {
    for (final plot in plots) {
      if (plot.id == id) return plot;
    }
    return null;
  }

  Plant? plantById(String id) {
    for (final plant in plants) {
      if (plant.id == id) return plant;
    }
    return null;
  }

  GardenTask? taskById(String id) {
    for (final task in tasks) {
      if (task.id == id) return task;
    }
    return null;
  }

  List<Plant> plantsOfPlot(String plotId) =>
      plants.where((plant) => plant.plotId == plotId).toList();

  double get totalArea {
    double sum = 0;
    for (final plot in plots) {
      sum += plot.area ?? 0;
    }
    return sum;
  }

  // ---- Списки завдань (ЗП-12: за датою від найранішої) ----
  List<GardenTask> _sorted(Iterable<GardenTask> source) {
    final list = source.toList();
    list.sort((a, b) => a.date.compareTo(b.date));
    return list;
  }

  List<GardenTask> get todayTasks => _sorted(tasks.where((t) => t.isToday));

  List<GardenTask> get overdueTasks =>
      _sorted(tasks.where((t) => t.status == TaskStatus.overdue));

  List<GardenTask> get doneTasks {
    final list = tasks.where((t) => t.isDone).toList();
    list.sort((a, b) => b.completedAt!.compareTo(a.completedAt!));
    return list;
  }

  List<GardenTask> sortedTasks(Iterable<GardenTask> source) => _sorted(source);

  GardenTask? nextOpenTaskOfPlant(String plantId) {
    final open = tasks.where((t) => !t.isDone && t.plantId == plantId);
    final list = _sorted(open);
    return list.isEmpty ? null : list.first;
  }

  // ---- Ділянки ----
  void addPlot(Plot plot) {
    plots.add(plot);
    notifyListeners();
  }

   void updatePlot(
    Plot plot, {
    required String name,
    required String type,
    double? area,
    required String description,
  }) {
    plot.name = name;
    plot.type = type;
    plot.area = area;
    plot.description = description;
    notifyListeners();
  }

  /// Видаляє ділянку разом з рослинами та завданнями.
  void deletePlot(String id) {
    plots.removeWhere((plot) => plot.id == id);
    plants.removeWhere((plant) => plant.plotId == id);
    tasks.removeWhere((task) => task.plotId == id);
    notifyListeners();
  }

  // ---- Рослини ----
  void addPlant(Plant plant) {
    plants.add(plant);
    notifyListeners();
  }

    void updatePlant(
    Plant plant, {
    required String name,
    required String type,
    required String notes,
    DateTime? plantedDate,
  }) {
    plant.name = name;
    plant.type = type;
    plant.notes = notes;
    plant.plantedDate = plantedDate;
    notifyListeners();
  }


  /// Переміщує рослину. Невиконані завдання йдуть разом з нею,
  /// виконані залишаються на старій ділянці. Повертає кількість перенесених.
  int movePlant(Plant plant, String newPlotId) {
    var moved = 0;
    for (final task in tasks) {
      if (task.plantId == plant.id && !task.isDone) {
        task.plotId = newPlotId;
        moved++;
      }
    }
    plant.plotId = newPlotId;
    notifyListeners();
    return moved;
  }

  /// Видаляє рослину; у завданнях лишається тільки ділянка.
  void deletePlant(String id) {
    plants.removeWhere((plant) => plant.id == id);
    for (final task in tasks) {
      if (task.plantId == id) task.plantId = null;
    }
    notifyListeners();
  }

  // ---- Завдання ----
  void addTask(GardenTask task) {
    tasks.add(task);
    notifyListeners();
  }

    void updateTask(
    GardenTask task, {
    required String title,
    required TaskType type,
    required DateTime date,
    required String plotId,
    String? plantId,
    required String description,
    DateTime? reminderAt,
  }) {
    task.title = title;
    task.type = type;
    task.date = date;
    task.plotId = plotId;
    task.plantId = plantId;
    task.description = description;
    task.reminderAt = reminderAt;
    notifyListeners();
  }

  void deleteTask(String id) {
    tasks.removeWhere((task) => task.id == id);
    notifyListeners();
  }

  void completeTask(String id) {
    final task = taskById(id);
    if (task == null || task.isDone) return;
    task.completedAt = DateTime.now();
    task.reminderAt = null; // нагадування скасовується
    notifyListeners();
  }

  // ---- Облікові записи (заглушки) ----
  /// Новий акаунт: порожній сад.
  void startNewAccount(String name, String email) {
    final cleanName = name.trim().isEmpty ? 'Новий користувач' : name.trim();
    userName = cleanName;
    greetingName = cleanName.split(' ').first;
    userEmail = email.trim().isEmpty ? 'new.user@example.com' : email.trim();
    photoUrl = null;
    showWelcome = true;
    plots.clear();
    plants.clear();
    tasks.clear();
    notifyListeners();
  }

  /// Існуючий акаунт: демонстраційні дані з макетів.
  void loadDemoData() {
    userName = 'Марія Коваль';
    greetingName = 'Маріє';
    userEmail = 'mariia.koval@example.com';
    photoUrl = null;
    showWelcome = false;
    _fillDemoGarden();
    notifyListeners();
  }


  void _fillDemoGarden() {
       plots
      ..clear()
      ..addAll([
        Plot(
          id: 'p1',
          name: 'Овочева грядка',
          type: 'Город',
          area: 12,
          description: 'Сонячна ділянка біля паркану',
        ),
        Plot(id: 'p2', name: 'Квітник', type: 'Квітник', area: 8),
      ]);

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final tomorrow = today.add(const Duration(days: 1));

    plants
      ..clear()
      ..addAll([
        Plant(
          id: 'pl1',
          name: 'Томат Черрі',
          plotId: 'p1',
          type: 'Овочева культура',
          plantedDate: today.subtract(const Duration(days: 16)),
          notes: 'Підв’язати після вкорінення',
        ),
        Plant(id: 'pl2', name: 'Базилік', plotId: 'p1'),
        Plant(id: 'pl3', name: 'Перець солодкий', plotId: 'p1'),
        Plant(id: 'pl4', name: 'Лаванда', plotId: 'p2'),
        Plant(id: 'pl5', name: 'Троянда', plotId: 'p2'),
      ]);

    tasks
      ..clear()
      ..addAll([
        GardenTask(
          id: 't1',
          title: 'Полити томати',
          type: TaskType.watering,
          date: today,
          plotId: 'p1',
          plantId: 'pl1',
          description: 'Полити під корінь, не змочуючи листя.',
          reminderAt: DateTime(today.year, today.month, today.day, 8),
        ),
        GardenTask(
          id: 't2',
          title: 'Підживити базилік',
          type: TaskType.feeding,
          date: today,
          plotId: 'p1',
          plantId: 'pl2',
        ),
        GardenTask(
          id: 't3',
          title: 'Обрізати троянду',
          type: TaskType.pruning,
          date: today,
          plotId: 'p2',
          plantId: 'pl5',
        ),
        GardenTask(
          id: 't4',
          title: 'Розпушити ґрунт',
          type: TaskType.other,
          date: yesterday,
          plotId: 'p1',
        ),
        GardenTask(
          id: 't5',
          title: 'Підживити томати',
          type: TaskType.feeding,
          date: yesterday,
          plotId: 'p1',
          plantId: 'pl1',
          completedAt: DateTime(
            yesterday.year,
            yesterday.month,
            yesterday.day,
            18,
            40,
          ),
        ),
        GardenTask(
          id: 't6',
          title: 'Полити лаванду',
          type: TaskType.watering,
          date: tomorrow,
          plotId: 'p2',
          plantId: 'pl4',
        ),
      ]);

  }


}
