import 'package:flutter/material.dart';

import '../../core/widgets/task_card.dart';
import '../../data/garden_store.dart';
import '../../models/garden_task.dart';
import 'task_detail_screen.dart';
import 'package:provider/provider.dart';

/// Картка завдання, яка сама знаходить назви ділянки й рослини,
/// відкриває деталі й вміє позначати завдання виконаним.
class TaskListItem extends StatelessWidget {
  const TaskListItem({
    super.key,
    required this.task,
    this.showCompletedAt = false,
  });

  final GardenTask task;
  final bool showCompletedAt;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<GardenStore>();
    final plot = store.plotById(task.plotId);
    final plant = task.plantId == null ? null : store.plantById(task.plantId!);

    return TaskCard(
      task: task,
      plotName: plot?.name ?? '—',
      plantName: plant?.name,
      showCompletedAt: showCompletedAt,
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => TaskDetailScreen(taskId: task.id),
          ),
        );
      },
      onComplete: task.isDone
          ? null
          : () {
              store.completeTask(task.id);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Завдання «${task.title}» виконано')),
              );
            },
    );
  }
}
