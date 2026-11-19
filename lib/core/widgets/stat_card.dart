import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Картка з числом і підписом (наприклад, «3 — На сьогодні»).
class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.value,
    required this.label,
    this.isWarning = false,
  });

  final int value;
  final String label;
  final bool isWarning; // true — картка рожева (прострочені)

  @override
  Widget build(BuildContext context) {
    final color = isWarning ? AppColors.error : AppColors.textDark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isWarning ? AppColors.errorLight : AppColors.greenLight,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$value',
            style: TextStyle(fontFamily: 'serif', fontSize: 34, color: color),
          ),
          const SizedBox(height: 6),
          Text(label, style: TextStyle(fontSize: 14, color: color)),
        ],
      ),
    );
  }
}
