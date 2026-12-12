import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/async_states.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/page_header.dart';
import '../../core/widgets/plot_card.dart';
import '../../core/widgets/primary_button.dart';
import '../../data/garden_store.dart';
import 'plot_detail_screen.dart';
import 'plot_form_screen.dart';

/// Список ділянок (FR-15): стан бере з GardenStore через Consumer.
class PlotsScreen extends StatelessWidget {
  const PlotsScreen({super.key});

  String _subtitle(GardenStore store) {
    if (store.plots.isEmpty) return 'Поки що немає ділянок';
    final parts = <String>[
      Fmt.count(store.plots.length, 'ділянка', 'ділянки', 'ділянок'),
    ];
    if (store.totalArea > 0) parts.add('${Fmt.area(store.totalArea)} м²');
    parts.add(Fmt.count(store.plants.length, 'рослина', 'рослини', 'рослин'));
    return parts.join(' · ');
  }

  void _openForm(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const PlotFormScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<GardenStore>(
      builder: (context, store, _) {
        // 1. Завантаження
        if (store.isLoading) {
          return AppScaffold(children: const [LoadingView()]);
        }
        // 2. Помилка
        if (store.loadError != null) {
          return AppScaffold(
            children: [
              ErrorView(message: store.loadError!, onRetry: store.loadData),
            ],
          );
        }
        // 3. Дані
        return AppScaffold(
          children: [
            PageHeader(title: 'Мої ділянки', subtitle: _subtitle(store)),
            if (store.plots.isEmpty)
              EmptyState(
                icon: Icons.grid_view_outlined,
                title: 'Ділянок ще немає',
                text: 'Створіть першу ділянку — до неї можна додавати '
                    'рослини й завдання.',
                actions: [
                  PrimaryButton(
                    text: 'Створити першу ділянку',
                    icon: Icons.add,
                    onPressed: () => _openForm(context),
                  ),
                ],
              )
            else ...[
              for (var i = 0; i < store.plots.length; i++)
                PlotCard(
                  plot: store.plots[i],
                  plants: store.plantsOfPlot(store.plots[i].id),
                  isPink: i.isOdd,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            PlotDetailScreen(plotId: store.plots[i].id),
                      ),
                    );
                  },
                ),
              const SizedBox(height: 4),
              PrimaryButton(
                text: 'Додати ділянку',
                icon: Icons.add,
                onPressed: () => _openForm(context),
              ),
              const SizedBox(height: 14),
              const Text(
                'Кожна ділянка об’єднує її рослини та заплановані роботи.',
                style: TextStyle(fontSize: 13, color: AppColors.textMuted),
              ),
            ],
          ],
        );
      },
    );
  }
}