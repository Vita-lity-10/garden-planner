import 'package:flutter/material.dart';

import '../../models/garden_task.dart';
import '../theme/app_colors.dart';
import '../utils/format.dart';

/// Картка садового завдання для списків.
/// Кнопка «Виконати» показується, лише якщо передано onComplete.
class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.task,
    required this.plotName,
    this.plantName,
    this.onTap,
    this.onComplete,
    this.showCompletedAt = false,
  });

  final GardenTask task;
  final String plotName;
  final String? plantName;
  final VoidCallback? onTap;
  final VoidCallback? onComplete;
  final bool showCompletedAt;

  IconData _iconFor(TaskType type) {
    switch (type) {
      case TaskType.watering:
        return Icons.water_drop_outlined;
      case TaskType.feeding:
        return Icons.eco_outlined;
      case TaskType.pruning:
        return Icons.content_cut;
      case TaskType.planting:
        return Icons.spa_outlined;
      case TaskType.harvesting:
        return Icons.shopping_basket_outlined;
      case TaskType.other:
        return Icons.build_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isOverdue = task.status == TaskStatus.overdue;
    final place = '$plotName · ${plantName ?? 'Без рослини'}';

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: isOverdue ? AppColors.errorLight : AppColors.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppColors.border),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(_iconFor(task.type), color: AppColors.textDark),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        task.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                        ),
                      ),
                    ),
                    if (onComplete != null && !task.isDone)
                      _CompleteButton(onTap: onComplete!),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${task.type.label} · ${Fmt.shortDate(task.date)}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textMuted,
                      ),
                    ),
                    StatusChip(status: task.status),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  place,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textDark,
                  ),
                ),
                if (showCompletedAt && task.completedAt != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Фактично виконано: ${Fmt.shortDate(task.completedAt!)} · '
                    '${Fmt.time(task.completedAt!)}',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Позначка статусу: «Заплановане», «Прострочене», «Виконане».
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  final TaskStatus status;

  @override
  Widget build(BuildContext context) {
    final isOverdue = status == TaskStatus.overdue;
    final label = isOverdue ? 'Прострочено' : status.label;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isOverdue ? AppColors.errorLight : AppColors.greenLight,
        borderRadius: BorderRadius.circular(20),
        border: isOverdue ? Border.all(color: AppColors.error) : null,
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: isOverdue ? AppColors.error : AppColors.textDark,
        ),
      ),
    );
  }
}

/// Рожева кнопка «Виконати» на картці (приватна, потрібна лише тут).
class _CompleteButton extends StatelessWidget {
  const _CompleteButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.errorLight,
      shape: const StadiumBorder(side: BorderSide(color: AppColors.error)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.radio_button_unchecked, size: 16, color: AppColors.error),
              SizedBox(width: 6),
              Text(
                'Виконати',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.error,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
