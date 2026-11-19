import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Поле, яке виглядає як текстове, але відкриває вибір (дата, час, список).
class AppPickerField extends StatelessWidget {
  const AppPickerField({
    super.key,
    required this.label,
    required this.onTap,
    this.valueText,
    this.hint,
    this.icon = Icons.calendar_today_outlined,
    this.helper,
  });

  final String label;
  final VoidCallback onTap;
  final String? valueText; // вибране значення
  final String? hint; // підказка, поки нічого не вибрано
  final IconData icon;
  final String? helper;

  @override
  Widget build(BuildContext context) {
    final hasValue = valueText != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: 6),
        Material(
          color: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: AppColors.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      valueText ?? hint ?? '',
                      style: TextStyle(
                        fontSize: 16,
                        color:
                            hasValue ? AppColors.textDark : AppColors.textMuted,
                      ),
                    ),
                  ),
                  Icon(icon, size: 20, color: AppColors.textMuted),
                ],
              ),
            ),
          ),
        ),
        if (helper != null) ...[
          const SizedBox(height: 6),
          Text(
            helper!,
            style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
          ),
        ],
      ],
    );
  }
}
