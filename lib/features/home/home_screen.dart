import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/info_banner.dart';
import '../../core/widgets/page_header.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/section_title.dart';
import '../../core/widgets/stat_card.dart';
import '../../core/widgets/user_avatar.dart';
import '../../data/garden_store.dart';
import '../plots/plot_form_screen.dart';
import '../tasks/task_filter.dart';
import '../tasks/task_list_item.dart';
import '../tasks/tasks_screen.dart';
import 'package:provider/provider.dart';
import '../../core/widgets/async_states.dart';
import '../../providers/profile_provider.dart';


class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Доброго ранку';
    if (hour < 18) return 'Доброго дня';
    return 'Добрий вечір';
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileProvider>();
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
        return AppScaffold(
          children: store.plots.isEmpty
              ? _buildFirstRun(context, store, profile)
              : _buildNormal(context, store, profile),
        );
      },
    );
  }

  /// Стан нового користувача: ще немає ділянок (виняток E1 з FR-13).
  List<Widget> _buildFirstRun(BuildContext context, GardenStore store, ProfileProvider profile) {
    return [
      PageHeader(
        title: 'Вітаємо, ${profile.greetingName}',
        subtitle: 'Ваш новий садовий щоденник',
      ),
      if (profile.showWelcome) ...[
        InfoBanner(
          message: 'Обліковий запис створено. Ви увійшли як ${profile.name}.',
        ),
        const SizedBox(height: 16),
      ],
      Row(
        children: [
          UserAvatar(photoUrl: profile.photoUrl, size: 40),
          const SizedBox(width: 12),
          Text(
            profile.email,
            style: const TextStyle(fontSize: 14, color: AppColors.textMuted),
          ),
        ],
      ),
      const SizedBox(height: 16),
      const Row(
        children: [
          Expanded(child: StatCard(value: 0, label: 'На сьогодні')),
          SizedBox(width: 12),
          Expanded(
            child: StatCard(value: 0, label: 'Прострочене', isWarning: true),
          ),
        ],
      ),
      const SizedBox(height: 10),
      const Text(
        '0 ділянок · 0 рослин',
        style: TextStyle(fontSize: 13, color: AppColors.textMuted),
      ),
      EmptyState(
        icon: Icons.spa_outlined,
        title: 'Посадімо першу ідею',
        text: 'У новому обліковому записі ще немає ділянок, рослин і завдань. '
            'Почніть з першої ділянки.',
        actions: [
          PrimaryButton(
            text: 'Створити першу ділянку',
            icon: Icons.add,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const PlotFormScreen()),
              );
            },
          ),
        ],
      ),
    ];
  }

  List<Widget> _buildNormal(BuildContext context, GardenStore store, ProfileProvider profile) {
    final today = store.todayTasks;
    final overdue = store.overdueTasks;

    return [
      PageHeader(
        title: '$_greeting, ${profile.greetingName}',
        subtitle: Fmt.longDate(DateTime.now()),
      ),
      Row(
        children: [
          Expanded(child: StatCard(value: today.length, label: 'На сьогодні')),
          const SizedBox(width: 12),
          Expanded(
            child: StatCard(
              value: overdue.length,
              label: 'Прострочене',
              isWarning: true,
            ),
          ),
        ],
      ),
      const SizedBox(height: 10),
      Text(
        '${Fmt.count(store.plots.length, 'ділянка', 'ділянки', 'ділянок')} · '
        '${Fmt.count(store.plants.length, 'рослина', 'рослини', 'рослин')}',
        style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
      ),
      if (overdue.isNotEmpty) ...[
        const SizedBox(height: 16),
        InfoBanner(
          type: BannerType.error,
          message: '${Fmt.count(overdue.length, 'прострочене завдання', 'прострочені завдання', 'прострочених завдань')}: '
              '${overdue.first.title} · ${Fmt.shortDate(overdue.first.date)}.',
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) =>
                    const TasksScreen(initialFilter: TaskFilter.overdue),
              ),
            );
          },
        ),
      ],
      const SizedBox(height: 24),
      const SectionTitle('Сьогодні у вашому саду'),
      if (today.isEmpty)
        const Text(
          'На сьогодні завдань немає.',
          style: TextStyle(color: AppColors.textMuted),
        )
      else
        for (final task in today) TaskListItem(task: task),
    ];
  }
}
