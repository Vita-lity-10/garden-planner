import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/app_chip.dart';
import '../../core/widgets/app_picker_field.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/menu_row.dart';
import '../../core/widgets/page_header.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/secondary_button.dart';
import '../../data/garden_store.dart';
import '../../models/garden_task.dart';
import '../plots/plot_form_screen.dart';
import 'history_screen.dart';
import 'task_filter.dart';
import 'task_form_screen.dart';
import 'task_list_item.dart';
import 'package:provider/provider.dart';
import '../../core/widgets/async_states.dart';

/// Список завдань (FR-26) із фільтрами (FR-27).
/// Може відкриватися одразу відфільтрованим: за категорією, ділянкою чи рослиною.
class TasksScreen extends StatefulWidget {
  const TasksScreen({
    super.key,
    this.initialFilter = TaskFilter.all,
    this.plotId,
    this.plantId,
  });

  final TaskFilter initialFilter;
  final String? plotId;
  final String? plantId;

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  GardenStore get _store => context.read<GardenStore>();

  late TaskFilter _filter = widget.initialFilter;
  late String? _plotId = widget.plotId;

  List<GardenTask> _filteredTasks({String? plotId}) {
    final result = _store.tasks.where((task) {
      final matchesPlot = plotId == null || task.plotId == plotId;
      final matchesPlant =
          widget.plantId == null || task.plantId == widget.plantId;
      return _filter.matches(task) && matchesPlot && matchesPlant;
    });
    return _store.sortedTasks(result);
  }

  String get _title {
    if (widget.plantId != null) return 'Завдання рослини';
    if (widget.plotId != null) return 'Завдання ділянки';
    return _filter == TaskFilter.overdue ? 'Прострочені роботи' : 'Завдання саду';
  }

  String get _subtitle {
    if (widget.plantId != null) {
      return _store.plantById(widget.plantId!)?.name ?? '';
    }
    if (widget.plotId != null) {
      return _store.plotById(widget.plotId!)?.name ?? '';
    }
    final today = _store.todayTasks.length;
    final overdue = _store.overdueTasks.length;
    final overdueText =
        Fmt.plural(overdue, 'прострочене', 'прострочені', 'прострочених');
    return '${Fmt.dayTitle(DateTime.now())} · $today сьогодні · '
        '$overdue $overdueText';
  }

  void _resetFilters() {
    setState(() {
      _filter = TaskFilter.all;
      _plotId = null;
    });
  }

  void _openTaskForm() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TaskFormScreen(
          presetPlotId: _plotId,
          presetPlantId: widget.plantId,
        ),
      ),
    );
  }

  /// Нижнє вікно «Фільтр за ділянкою».
  Future<void> _pickPlot() async {
    String? selected = _plotId;

    final apply = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final count = _filteredTasks(plotId: selected).length;

            return SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.border,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Фільтр за ділянкою',
                      style: Theme.of(ctx).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    MenuRow(
                      icon: selected == null
                          ? Icons.check_circle_outline
                          : Icons.grid_view_outlined,
                      title: 'Всі ділянки',
                      subtitle: selected == null ? 'Вибрано' : null,
                      onTap: () => setSheetState(() => selected = null),
                    ),
                    for (final plot in _store.plots)
                      MenuRow(
                        icon: selected == plot.id
                            ? Icons.check_circle_outline
                            : Icons.local_florist_outlined,
                        title: plot.name,
                        subtitle: selected == plot.id ? 'Вибрано' : null,
                        onTap: () => setSheetState(() => selected = plot.id),
                      ),
                    const SizedBox(height: 20),
                    PrimaryButton(
                      text: 'Показати '
                          '${Fmt.count(count, 'завдання', 'завдання', 'завдань')}',
                      onPressed: () => Navigator.of(sheetContext).pop(true),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    if (apply == true && mounted) setState(() => _plotId = selected);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<GardenStore>(
      builder: (context, store, _) {
       if (store.isLoading) {
          return AppScaffold(children: const [LoadingView()]);
        }
        if (store.loadError != null) {
          return AppScaffold(
            children: [
              ErrorView(message: store.loadError!, onRetry: store.loadData),
            ],
          );
        }
        // Якщо вибрану ділянку видалили, прибираємо фільтр.
        if (_plotId != null && _store.plotById(_plotId!) == null) {
          _plotId = null;
        }

        if (_store.plots.isEmpty) {
          return AppScaffold(
            children: [
              const PageHeader(title: 'Завдання саду'),
              EmptyState(
                icon: Icons.grid_view_outlined,
                title: 'Спершу створіть ділянку',
                text: 'Завдання прив’язуються до ділянки. Створіть першу '
                    'ділянку, а потім плануйте роботи.',
                actions: [
                  PrimaryButton(
                    text: 'Створити ділянку',
                    icon: Icons.add,
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const PlotFormScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ],
          );
        }

        final tasks = _filteredTasks(plotId: _plotId);
        final noFilters = _filter == TaskFilter.all && _plotId == null;

        return AppScaffold(
          children: [
            PageHeader(title: _title, subtitle: _subtitle),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final filter in TaskFilter.values)
                  AppChip(
                    label: filter.label,
                    selected: _filter == filter,
                    onTap: () => setState(() => _filter = filter),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            AppPickerField(
              label: 'Ділянка',
              valueText: _plotId == null
                  ? 'Всі ділянки'
                  : (_store.plotById(_plotId!)?.name ?? 'Всі ділянки'),
              icon: Icons.keyboard_arrow_down,
              onTap: _pickPlot,
            ),
            const SizedBox(height: 16),
            if (tasks.isNotEmpty) ...[
              PrimaryButton(
                text: 'Нове завдання',
                icon: Icons.add,
                onPressed: _openTaskForm,
              ),
              const SizedBox(height: 16),
              for (final task in tasks)
                TaskListItem(task: task, showCompletedAt: task.isDone),
            ] else
              EmptyState(
                icon: Icons.checklist_outlined,
                title: 'Тут поки немає завдань',
                text: noFilters
                    ? 'Створіть перше завдання, щоб воно з’явилося тут.'
                    : 'За вибраними фільтрами нічого не знайдено. Приберіть '
                        'фільтри, щоб побачити всі роботи.',
                actions: [
                  if (!noFilters)
                    PrimaryButton(
                      text: 'Скинути фільтри',
                      onPressed: _resetFilters,
                    ),
                  SecondaryButton(
                    text: 'Створити завдання',
                    icon: Icons.add,
                    onPressed: _openTaskForm,
                  ),
                ],
              ),
            const SizedBox(height: 8),
            MenuRow(
              icon: Icons.history,
              title: 'Історія робіт',
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const HistoryScreen()),
                );
              },
            ),
          ],
        );
      },
    );
  }
}
