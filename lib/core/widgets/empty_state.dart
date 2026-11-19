import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Порожній стан: значок, заголовок, пояснення та кнопки дій.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.text,
    this.actions = const [],
  });

  final IconData icon;
  final String title;
  final String text;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.errorLight,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.textDark),
            ),
            child: Icon(icon, size: 36, color: AppColors.error),
          ),
          const SizedBox(height: 20),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 10),
          Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 14),
          ),
          if (actions.isNotEmpty) const SizedBox(height: 24),
          for (final action in actions) ...[
            action,
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}
