import 'package:flutter/material.dart';

import '../../core/navigation/tab_navigation.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/page_header.dart';
import '../../core/widgets/secondary_button.dart';
import '../../core/widgets/section_title.dart';
import '../../data/garden_store.dart';
import 'task_list_item.dart';

/// Історія виконаних робіт (FR-33) або історія догляду за рослиною (FR-25).
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key, this.plantId});

  final String? plantId; // якщо вказано, показуємо лише завдання цієї рослини

  @override
  Widget build(BuildContext context) {
    final store = GardenStore.instance;

    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final done = store.doneTasks
            .where((task) => plantId == null || task.plantId == plantId)
            .toList();

        // Групуємо за днем виконання: заголовок додаємо, коли день змінився.
        final items = <Widget>[];
        String? lastDay;
        for (final task in done) {
          final day = Fmt.dayTitle(task.completedAt!);
          if (day != lastDay) {
            items.add(SectionTitle(day));
            lastDay = day;
          }
          items.add(TaskListItem(task: task, showCompletedAt: true));
        }

        return AppScaffold(
          children: [
            PageHeader(
              title: plantId == null ? 'Історія робіт' : 'Історія догляду',
              subtitle: 'Найновіші завершення — спочатку',
            ),
            if (done.isEmpty)
              const EmptyState(
                icon: Icons.history,
                title: 'Історія поки порожня',
                text: 'Виконані завдання з’являтимуться тут.',
              )
            else
              ...items,
            const SizedBox(height: 4),
            const Text(
              'Показано фактичну дату та час виконання. Завершені роботи '
              'не потребують повторної відмітки.',
              style: TextStyle(fontSize: 13, color: AppColors.textMuted),
            ),
            const SizedBox(height: 16),
            SecondaryButton(
              text: plantId == null
                  ? 'Повернутися до завдань'
                  : 'Повернутися до рослини',
              onPressed: () {
                if (plantId != null) {
                  Navigator.of(context).pop();
                } else {
                  // Закриваємо екрани розділу й відкриваємо розділ «Завдання».
                  Navigator.of(context).popUntil((route) => route.isFirst);
                  TabNavigation.goTo(AppTabs.tasks);
                }
              },
            ),
          ],
        );
      },
    );
  }
}
