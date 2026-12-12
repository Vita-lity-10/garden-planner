import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Картинка із закругленими кутами
/// зелена заглушка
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
        fit: BoxFit.cover,    // масштабує зображення під параметри вище
        errorBuilder: (context, error, stackTrace) => Container(   // заглушка
          width: double.infinity,
          height: height,
          color: AppColors.greenLight,
          child: Icon(fallbackIcon, size: 40, color: AppColors.primary),
        ),
      ),
    );
  }
}
