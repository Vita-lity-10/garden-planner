import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/confirm_sheet.dart';
import '../../core/widgets/detail_card.dart';
import '../../core/widgets/info_banner.dart';
import '../../core/widgets/menu_row.dart';
import '../../core/widgets/page_header.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/secondary_button.dart';
import '../../core/widgets/task_card.dart';
import '../../data/garden_store.dart';
import '../../models/garden_task.dart';
import 'history_screen.dart';
import 'task_form_screen.dart';
import 'package:provider/provider.dart';

/// Деталі завдання (FR-29) з діями залежно від статусу (FR-30, FR-31, FR-32).
class TaskDetailScreen extends StatefulWidget {
  const TaskDetailScreen({super.key, required this.taskId, this.banner});

  final String taskId;
  final String? banner; // повідомлення зверху (наприклад, після створення)

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  GardenStore get _store => context.read<GardenStore>();
  late String? _banner = widget.banner;

  void _complete(GardenTask task) {
    _store.completeTask(task.id);
    setState(() {
      _banner = 'Роботу виконано ${Fmt.dateTime(task.completedAt!)} та додано '
          'до історії. Нагадування скасовано.';
    });
  }

  Future<void> _delete(GardenTask task) async {
    final plot = _store.plotById(task.plotId);
    final plant = task.plantId == null ? null : _store.plantById(task.plantId!);

    final confirmed = await showConfirmSheet(
      context,
      title: 'Видалити завдання?',
      points: [
        '«${task.title}» · ${Fmt.shortDate(task.date)}',
        '${plot?.name ?? '—'} · ${plant?.name ?? 'Без рослини'}',
      ],
      showBullets: false,
      outro: task.reminderAt == null
          ? 'Завдання буде видалено.'
          : 'Завдання буде видалено, а його нагадування на '
              '${Fmt.dateTime(task.reminderAt!)} — скасовано.',
      note: 'Відновити завдання після видалення неможливо.',
      confirmText: 'Видалити завдання',
      confirmIcon: Icons.delete_outline,
    );

    if (confirmed && mounted) {
      final messenger = ScaffoldMessenger.of(context);
      _store.deleteTask(task.id);
      Navigator.of(context).pop();
      messenger.showSnackBar(
        const SnackBar(content: Text('Завдання видалено, нагадування скасовано')),
      );
    }
  }

  Widget _infoBox(List<Widget> children) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<GardenStore>(
       builder: (context, store, _) {
        final task = _store.taskById(widget.taskId);
        if (task == null) return const SizedBox.shrink(); // вже видалено

        final plot = _store.plotById(task.plotId);
        final plant =
            task.plantId == null ? null : _store.plantById(task.plantId!);

        return AppScaffold(
          children: [
            PageHeader(title: task.title),
            if (_banner != null) ...[
              InfoBanner(message: _banner!),
              const SizedBox(height: 14),
            ],
            Align(
              alignment: Alignment.centerLeft,
              child: StatusChip(status: task.status),
            ),
            const SizedBox(height: 12),
            DetailCard(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: DetailField(
                        label: 'Тип роботи',
                        value: task.type.label,
                      ),
                    ),
                    Expanded(
                      child: DetailField(
                        label: 'Дата виконання',
                        value: Fmt.shortDate(task.date),
                      ),
                    ),
                  ],
                ),
                DetailField(label: 'Ділянка', value: plot?.name ?? '—'),
                DetailField(label: 'Рослина', value: plant?.name ?? 'Без рослини'),
              ],
            ),
            if (task.description.isNotEmpty) ...[
              const SizedBox(height: 14),
              const Text(
                'Опис',
                style: TextStyle(fontSize: 13, color: AppColors.textMuted),
              ),
              const SizedBox(height: 2),
              Text(task.description, style: const TextStyle(fontSize: 15)),
            ],
            const SizedBox(height: 14),
            if (task.isDone) ...[
              _infoBox([
                const Row(
                  children: [
                    Icon(Icons.notifications_off_outlined),
                    SizedBox(width: 10),
                    Text(
                      'Нагадування скасовано',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                  'Майбутніх сповіщень не буде.',
                  style: TextStyle(fontSize: 13, color: AppColors.textMuted),
                ),
              ]),
              const SizedBox(height: 14),
              const Text(
                'Фактично виконано',
                style: TextStyle(fontSize: 13, color: AppColors.textMuted),
              ),
              const SizedBox(height: 2),
              Text(
                Fmt.dateTime(task.completedAt!),
                style: const TextStyle(fontSize: 15),
              ),
              const SizedBox(height: 16),
              PrimaryButton(
                text: 'До історії робіт',
                icon: Icons.history,
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const HistoryScreen()),
                  );
                },
              ),
            ] else ...[
              if (task.reminderAt != null) ...[
                _infoBox([
                  Row(
                    children: [
                      const Icon(Icons.notifications_none),
                      const SizedBox(width: 10),
                      Text(
                        Fmt.dateTime(task.reminderAt!),
                        style: const TextStyle(fontSize: 15),
                      ),
                    ],
                  ),
                ]),
                const SizedBox(height: 14),
              ],
              PrimaryButton(
                text: 'Позначити виконаним',
                icon: Icons.check,
                onPressed: () => _complete(task),
              ),
              const SizedBox(height: 12),
              SecondaryButton(
                text: 'Редагувати завдання',
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => TaskFormScreen(task: task),
                    ),
                  );
                },
              ),
              const SizedBox(height: 8),
              MenuRow(
                icon: Icons.delete_outline,
                title: 'Видалити завдання',
                isDestructive: true,
                onTap: () => _delete(task),
              ),
            ],
          ],
        );
      },
    );
  }
}
