import 'package:flutter/material.dart';

class AppColors {
  static const Color background = Color(0xFF000000);
  static const Color surface = Color(0xFF0A0E0E);
  static const Color cardBg = Color(0xFF121818);

  static const Color cyan = Color(0xFF00D1FF);
  static const Color purple = Color(0xFFB44BFF);
  static const Color green = Color(0xFF00FF94);
  static const Color red = Color(0xFFFF4B4B);
  static const Color gold = Color(0xFFFFD700);

  static const Color textMain = Colors.white;
  static const Color textDim = Colors.white38;
  static const Color textMuted = Colors.white70;

  static List<BoxShadow> cyanGlow = [
    BoxShadow(
      color: cyan.withValues(alpha: 0.3),
      blurRadius: 15,
      spreadRadius: 2,
    ),
  ];
}
