import 'package:flutter/material.dart';

import '../../core/utils/format.dart';
import '../../core/widgets/app_chip.dart';
import '../../core/widgets/app_dropdown_field.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/page_header.dart';
import '../../core/widgets/plant_card.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/section_title.dart';
import '../../data/garden_store.dart';
import '../../models/plot.dart';
import '../plots/plot_form_screen.dart';
import 'plant_detail_screen.dart';
import 'plant_form_screen.dart';
import 'package:provider/provider.dart';
import '../../core/widgets/async_states.dart';
/// Список рослин (FR-20), згрупований за ділянками, з фільтром.
class PlantsScreen extends StatefulWidget {
  const PlantsScreen({super.key});

  @override
  State<PlantsScreen> createState() => _PlantsScreenState();
}

class _PlantsScreenState extends State<PlantsScreen> {
  GardenStore get _store => context.read<GardenStore>();
  String? _plotId; // null — «Всі ділянки»

  String _subtitle() {
    final plantsCount = _store.plants.length;
    final plotsWithPlants = _store.plots
        .where((plot) => _store.plantsOfPlot(plot.id).isNotEmpty)
        .length;
    if (plantsCount == 0) return '0 рослин';
    final plantsText = Fmt.count(plantsCount, 'рослина', 'рослини', 'рослин');
    final plotsText = Fmt.plural(plotsWithPlants, 'ділянці', 'ділянках', 'ділянках');
    return '$plantsText на $plotsWithPlants $plotsText';
  }

  void _openPlantForm() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PlantFormScreen(presetPlotId: _plotId),
      ),
    );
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
        // Якщо вибрану ділянку видалили, повертаємось до «Всі ділянки».
        if (_plotId != null && _store.plotById(_plotId!) == null) {
          _plotId = null;
        }

        final List<Plot> visiblePlots = _plotId == null
            ? _store.plots
            : _store.plots.where((plot) => plot.id == _plotId).toList();

        return AppScaffold(
          children: [
            PageHeader(title: 'Мої рослини', subtitle: _subtitle()),
            if (_store.plots.isEmpty)
              EmptyState(
                icon: Icons.grid_view_outlined,
                title: 'Спершу створіть ділянку',
                text: 'Рослини додаються до ділянок. Створіть першу ділянку, '
                    'а потім додайте до неї рослини.',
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
              )
            else ...[
              AppDropdownField<String>(
                label: 'Показати рослини',
                value: _plotId ?? 'all',
                items: [
                  const DropdownMenuItem(value: 'all', child: Text('Всі ділянки')),
                  for (final plot in _store.plots)
                    DropdownMenuItem(value: plot.id, child: Text(plot.name)),
                ],
                onChanged: (value) =>
                    setState(() => _plotId = value == 'all' ? null : value),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  AppChip(
                    label: 'Всі ділянки',
                    soft: true,
                    selected: _plotId == null,
                    onTap: () => setState(() => _plotId = null),
                  ),
                  for (final plot in _store.plots)
                    AppChip(
                      label: plot.name,
                      soft: true,
                      selected: _plotId == plot.id,
                      onTap: () => setState(() => _plotId = plot.id),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              if (_store.plants.isEmpty)
                const EmptyState(
                  icon: Icons.spa_outlined,
                  title: 'Рослин ще немає',
                  text: 'Додайте першу рослину до однієї зі своїх ділянок.',
                ),
              for (final plot in visiblePlots)
                if (_store.plantsOfPlot(plot.id).isNotEmpty) ...[
                  SectionTitle(
                    '${plot.name} · ${_store.plantsOfPlot(plot.id).length}',
                  ),
                  for (final plant in _store.plantsOfPlot(plot.id))
                    PlantCard(
                      plant: plant,
                      subtitle: plot.name,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                PlantDetailScreen(plantId: plant.id),
                          ),
                        );
                      },
                    ),
                ],
              const SizedBox(height: 8),
              PrimaryButton(
                text: 'Додати рослину',
                icon: Icons.add,
                onPressed: _openPlantForm,
              ),
            ],
          ],
        );
      },
    );
  }
}
