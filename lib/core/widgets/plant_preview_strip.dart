import 'package:flutter/material.dart';

import '../../models/plant.dart';
import '../theme/app_colors.dart';
import 'plant_card.dart';

/// Смужка з трьома першими рослинами ділянки (як на картці ділянки).
class PlantPreviewStrip extends StatelessWidget {
  const PlantPreviewStrip({
    super.key,
    required this.plants,
    this.isPink = false,
  });

  final List<Plant> plants;
  final bool isPink;

  @override
  Widget build(BuildContext context) {
    final shown = plants.take(3).toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isPink ? AppColors.errorLight : AppColors.greenLight,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.textDark),
      ),
      child: shown.isEmpty
          ? const Padding(
              padding: EdgeInsets.symmetric(vertical: 14),
              child: Center(
                child: Text(
                  'Рослин ще немає',
                  style: TextStyle(color: AppColors.textMuted),
                ),
              ),
            )
          : Row(
              children: [
                for (final plant in shown)
                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            iconForPlant(plant),
                            color: isPink ? AppColors.error : AppColors.primary,
                          ),
                          const SizedBox(height: 6),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: Text(
                              plant.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textDark,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
