import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Єдина тема застосунку (Material Design 3).
class AppTheme {
  AppTheme._();

  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        surface: AppColors.surface,
        error: AppColors.error,
      ),
      scaffoldBackgroundColor: AppColors.background,
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: AppColors.greenLight,
        indicatorColor: AppColors.errorLight,
      ),
      // Заголовки з засічками, як на макетах.
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          fontFamily: 'serif',
          fontSize: 32,
          height: 1.15,
          color: AppColors.textDark,
        ),
        titleLarge: TextStyle(
          fontFamily: 'serif',
          fontSize: 24,
          color: AppColors.textDark,
        ),
      ),
    );
  }
}
