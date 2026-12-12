import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

import '../constants/app_icons.dart';

/// Верх екрана: назва застосунку, заголовок із засічками, підзаголовок.
class PageHeader extends StatelessWidget {
  const PageHeader({super.key, required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ImageIcon(AppIcons.plants, size: 16, color: AppColors.error),
              SizedBox(width: 8),
              Text(
                'GARDEN PLANNER',
                style: TextStyle(
                  fontSize: 11,
                  letterSpacing: 2,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(title, style: Theme.of(context).textTheme.headlineMedium),
          if (subtitle != null) ...[
            const SizedBox(height: 6),
            Text(
              subtitle!,
              style: const TextStyle(color: AppColors.textMuted, fontSize: 14),
            ),
          ],
        ],
      ),
    );
  }
}
