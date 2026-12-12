import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Material Design 3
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
      navigationBarTheme: NavigationBarThemeData(
        height: 68,
        backgroundColor: AppColors.greenLight,
        indicatorColor: AppColors.errorLight,
        indicatorShape: const StadiumBorder(),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 24,
            color: isSelected ? AppColors.error : AppColors.textDark,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? AppColors.error : AppColors.textDark,
          );
        }),
      ),
    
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
