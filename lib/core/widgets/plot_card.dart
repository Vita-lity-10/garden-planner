import 'package:flutter/material.dart';

import '../../models/plant.dart';
import '../../models/plot.dart';
import '../theme/app_colors.dart';
import '../utils/format.dart';
import 'plant_preview_strip.dart';

/// Картка ділянки для списку: смужка рослин, назва, коротка інформація.
class PlotCard extends StatelessWidget {
  const PlotCard({
    super.key,
    required this.plot,
    required this.plants,
    required this.onTap,
    this.isPink = false,
  });

  final Plot plot;
  final List<Plant> plants;
  final VoidCallback onTap;
  final bool isPink;

  String get _subtitle {
    final parts = <String>[];
    if (plot.type.isNotEmpty) parts.add(plot.type);
    if (plot.area != null) parts.add('${Fmt.area(plot.area!)} м²');
    parts.add(Fmt.count(plants.length, 'рослина', 'рослини', 'рослин'));
    return parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: isPink ? AppColors.errorLight : AppColors.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: AppColors.border),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PlantPreviewStrip(plants: plants, isPink: isPink),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            plot.name,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _subtitle,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.north_east, color: AppColors.textDark),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
