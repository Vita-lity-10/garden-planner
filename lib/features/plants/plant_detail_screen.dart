import 'package:flutter/material.dart';

import '../../core/constants/app_assets.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/app_image.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/confirm_sheet.dart';
import '../../core/widgets/detail_card.dart';
import '../../core/widgets/info_banner.dart';
import '../../core/widgets/menu_row.dart';
import '../../core/widgets/page_header.dart';
import '../../core/widgets/secondary_button.dart';
import '../../data/garden_store.dart';
import '../../models/plant.dart';
import '../tasks/history_screen.dart';
import '../tasks/task_list_item.dart';
import '../tasks/tasks_screen.dart';
import 'plant_form_screen.dart';
import 'package:provider/provider.dart';

/// Деталі рослини (FR-22).
class PlantDetailScreen extends StatefulWidget {
  const PlantDetailScreen({super.key, required this.plantId});

  final String plantId;

  @override
  State<PlantDetailScreen> createState() => _PlantDetailScreenState();
}

class _PlantDetailScreenState extends State<PlantDetailScreen> {
  GardenStore get _store => context.read<GardenStore>();
  String? _banner; // повідомлення після збереження змін

  Future<void> _edit(Plant plant) async {
    final message = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => PlantFormScreen(plant: plant)),
    );
    if (message != null && mounted) setState(() => _banner = message);
  }

  Future<void> _delete(Plant plant) async {
    final plotName = _store.plotById(plant.plotId)?.name ?? '';

    final confirmed = await showConfirmSheet(
      context,
      title: 'Видалити рослину «${plant.name}»?',
      points: [
        'Рослину буде видалено з ділянки «$plotName».',
        'Пов’язані завдання залишаться на ділянці. З них буде прибрано '
            'лише посилання на рослину.',
      ],
      showBullets: false,
      confirmText: 'Видалити рослину',
      confirmIcon: Icons.delete_outline,
    );

    if (confirmed && mounted) {
      final messenger = ScaffoldMessenger.of(context);
      _store.deletePlant(plant.id);
      Navigator.of(context).pop();
      messenger.showSnackBar(const SnackBar(content: Text('Рослину видалено')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<GardenStore>(
      builder: (context, store, _) {
        final plant = _store.plantById(widget.plantId);
        if (plant == null) return const SizedBox.shrink(); // вже видалено

        final plot = _store.plotById(plant.plotId);
        final nextTask = _store.nextOpenTaskOfPlant(plant.id);

        return AppScaffold(
          children: [
            PageHeader(title: plant.name),
            if (_banner != null) ...[
              InfoBanner(message: _banner!),
              const SizedBox(height: 16),
            ],
            const AppImage(
              asset: AppAssets.tomato,
              height: 120,
              fallbackIcon: Icons.spa_outlined,
            ),
            const SizedBox(height: 16),
            DetailCard(
              children: [
                DetailField(label: 'Ділянка', value: plot?.name ?? '—'),
                if (plant.type.isNotEmpty)
                  DetailField(label: 'Тип', value: plant.type),
                if (plant.plantedDate != null)
                  DetailField(
                    label: 'Висаджено',
                    value: Fmt.shortDate(plant.plantedDate!),
                  ),
                if (plant.notes.isNotEmpty)
                  DetailField(label: 'Нотатки', value: plant.notes),
              ],
            ),
            const SizedBox(height: 16),
            if (nextTask != null) TaskListItem(task: nextTask),
            MenuRow(
              icon: Icons.checklist_outlined,
              title: 'Завдання рослини',
              subtitle: plot?.name,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => TasksScreen(plantId: plant.id),
                  ),
                );
              },
            ),
            MenuRow(
              icon: Icons.history,
              title: 'Історія догляду',
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => HistoryScreen(plantId: plant.id),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            SecondaryButton(
              text: 'Редагувати рослину',
              onPressed: () => _edit(plant),
            ),
            const SizedBox(height: 8),
            MenuRow(
              icon: Icons.delete_outline,
              title: 'Видалити рослину',
              isDestructive: true,
              onTap: () => _delete(plant),
            ),
          ],
        );
      },
    );
  }
}
