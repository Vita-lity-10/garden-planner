import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Невелика кнопка-фільтр (чіп)
/// soft = false: вибраний чіп темно-зелений /фільтри завдань
/// soft = true: вибраний чіп рожевий /фільтр ділянок у рослинах

class AppChip extends StatelessWidget {
  const AppChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.soft = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool soft;

  @override
  Widget build(BuildContext context) {
    final Color background;
    final Color foreground;
    final Color border;

    if (soft) {
      background = selected ? AppColors.errorLight : AppColors.greenLight;
      foreground = selected ? AppColors.error : AppColors.textDark;
      border = selected ? AppColors.errorLight : AppColors.border;
    } else {
      background = selected ? AppColors.primary : AppColors.surface;
      foreground = selected ? Colors.white : AppColors.textDark;
      border = selected ? AppColors.primary : AppColors.border;
    }

    return Material(
      color: background,
      shape: StadiumBorder(side: BorderSide(color: border)),  // заокруглює лівий і правий бік у півкола - робить пілюлю
      clipBehavior: Clip.antiAlias, //обрізає дочірні елементи по контуру і згладжує краї
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: foreground,
            ),
          ),
        ),
      ),
    );
  }
}
