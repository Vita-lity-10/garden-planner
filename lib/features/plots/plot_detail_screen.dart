import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/confirm_sheet.dart';
import '../../core/widgets/menu_row.dart';
import '../../core/widgets/page_header.dart';
import '../../core/widgets/plant_card.dart';
import '../../core/widgets/plant_preview_strip.dart';
import '../../core/widgets/secondary_button.dart';
import '../../core/widgets/section_title.dart';
import '../../data/garden_store.dart';
import '../../models/plot.dart';
import '../plants/plant_detail_screen.dart';
import '../tasks/tasks_screen.dart';
import 'plot_form_screen.dart';

/// Деталі ділянки (FR-17) з переходами до завдань, редагування й видалення.
class PlotDetailScreen extends StatelessWidget {
  const PlotDetailScreen({super.key, required this.plotId});

  final String plotId;

  Future<void> _delete(BuildContext context, Plot plot) async {
    final store = GardenStore.instance;
    final plants = store.plantsOfPlot(plot.id);

    final confirmed = await showConfirmSheet(
      context,
      title: 'Видалити ділянку «${plot.name}»?',
      intro: 'Разом із цією ділянкою буде назавжди видалено:',
      points: [
        if (plants.isNotEmpty)
          'Усі рослини: ${plants.map((p) => p.name).join(', ')}.',
        'Усі завдання ділянки, зокрема завершені.',
        'Усі нагадування цих завдань буде скасовано на пристрої.',
      ],
      outro: 'Цю дію неможливо скасувати.',
      confirmText: 'Видалити ділянку та її дані',
    );

    if (confirmed && context.mounted) {
      final messenger = ScaffoldMessenger.of(context);
      store.deletePlot(plot.id);
      Navigator.of(context).pop();
      messenger.showSnackBar(
        const SnackBar(content: Text('Ділянку видалено разом з її даними')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = GardenStore.instance;

    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final plot = store.plotById(plotId);
        if (plot == null) return const SizedBox.shrink(); // вже видалено

        final plants = store.plantsOfPlot(plot.id);

        return AppScaffold(
          currentTab: 1,
          children: [
            PageHeader(title: plot.name),
            PlantPreviewStrip(plants: plants),
            const SizedBox(height: 16),
            Row(
              children: [
                if (plot.type.isNotEmpty) _info('Тип', plot.type),
                if (plot.area != null) _info('Площа', '${Fmt.area(plot.area!)} м²'),
              ],
            ),
            if (plot.description.isNotEmpty) ...[
              const SizedBox(height: 14),
              const Text(
                'Опис',
                style: TextStyle(fontSize: 13, color: AppColors.textMuted),
              ),
              const SizedBox(height: 2),
              Text(plot.description, style: const TextStyle(fontSize: 15)),
            ],
            const SizedBox(height: 20),
            SectionTitle('Рослини на ділянці · ${plants.length}'),
            if (plants.isEmpty)
              const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: Text(
                  'На цій ділянці ще немає рослин.',
                  style: TextStyle(color: AppColors.textMuted),
                ),
              ),
            for (final plant in plants)
              PlantCard(
                plant: plant,
                subtitle: plot.name,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => PlantDetailScreen(plantId: plant.id),
                    ),
                  );
                },
              ),
            const SizedBox(height: 6),
            MenuRow(
              icon: Icons.checklist_outlined,
              title: 'Завдання ділянки',
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => TasksScreen(plotId: plot.id),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            SecondaryButton(
              text: 'Редагувати ділянку',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => PlotFormScreen(plot: plot),
                  ),
                );
              },
            ),
            const SizedBox(height: 8),
            MenuRow(
              icon: Icons.delete_outline,
              title: 'Видалити ділянку',
              isDestructive: true,
              onTap: () => _delete(context, plot),
            ),
          ],
        );
      },
    );
  }

  Widget _info(String label, String value) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
