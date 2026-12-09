import 'package:flutter/material.dart';

class AppColors {
  static const ink = Color(0xFF1F1B2E);
  static const violet = Color(0xFF6C4CF1);
  static const coral = Color(0xFFFF7A6B);
  static const mint = Color(0xFF3CC9A0);
  static const sand = Color(0xFFF6F3EE);
}

class AppTheme {
  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.violet,
      brightness: Brightness.light,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.sand,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.sand,
        foregroundColor: AppColors.ink,
        elevation: 0,
      ),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: Colors.white,
      ),
    );
  }
}
