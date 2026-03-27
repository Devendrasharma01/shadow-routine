import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTextStyles {
  static const TextStyle systemHeader = TextStyle(
    color: AppColors.cyan,
    fontWeight: FontWeight.bold,
    letterSpacing: 2,
    fontSize: 12,
  );

  static const TextStyle h1Glow = TextStyle(
    fontSize: 36,
    fontWeight: FontWeight.w900,
    fontStyle: FontStyle.italic,
    color: Colors.white,
    letterSpacing: 1.5,
    shadows: [Shadow(color: AppColors.cyan, blurRadius: 15)],
  );

  static const TextStyle h2Glow = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w900,
    fontStyle: FontStyle.italic,
    color: Colors.white,
    shadows: [Shadow(color: AppColors.cyan, blurRadius: 10)],
  );

  static const TextStyle bodyMain = TextStyle(
    color: AppColors.textMain,
    fontSize: 16,
    height: 1.5,
  );

  static const TextStyle bodyDim = TextStyle(
    color: AppColors.textDim,
    fontSize: 13,
  );

  static const TextStyle buttonLabel = TextStyle(
    color: Colors.white,
    fontWeight: FontWeight.w900,
    letterSpacing: 2,
    fontSize: 14,
  );
}
