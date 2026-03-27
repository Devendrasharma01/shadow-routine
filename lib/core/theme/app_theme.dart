import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTheme {
  static ThemeData get darkTheme {
    return ThemeData.dark().copyWith(
      scaffoldBackgroundColor: AppColors.background,
      primaryColor: AppColors.cyan,
      hintColor: AppColors.purple,
      cardColor: AppColors.cardBg,
      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: AppColors.textMain),
        bodyMedium: TextStyle(color: AppColors.textMain),
        displayLarge: TextStyle(
          color: AppColors.cyan,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
