import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Основна кнопка підтвердження (на всю ширину).
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.icon,
  });

  final String text;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final style = FilledButton.styleFrom(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      shape: const StadiumBorder(),
      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
    );

    return SizedBox(
      width: double.infinity,
      height: 52,
      child: icon == null
          ? FilledButton(
              onPressed: onPressed,
              style: style,
              child: Text(text),
            )
          : FilledButton.icon(
              onPressed: onPressed,
              style: style,
              icon: Icon(icon, size: 20),
              label: Text(text),
            ),
    );
  }
}
