import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Картинка із закругленими кутами.
/// Якщо файл не знайдено, показує зелену заглушку зі значком.
class AppImage extends StatelessWidget {
  const AppImage({
    super.key,
    required this.asset,
    this.height = 160,
    this.radius = 20,
    this.fallbackIcon = Icons.image_outlined,
  });

  final String asset;
  final double height;
  final double radius;
  final IconData fallbackIcon;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.asset(
        asset,
        width: double.infinity,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Container(
          width: double.infinity,
          height: height,
          color: AppColors.greenLight,
          child: Icon(fallbackIcon, size: 40, color: AppColors.primary),
        ),
      ),
    );
  }
}
