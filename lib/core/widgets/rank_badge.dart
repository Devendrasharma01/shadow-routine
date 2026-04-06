import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class RankBadge extends StatelessWidget {
  final String rank;
  final double? fontSize;
  final EdgeInsetsGeometry? padding;

  const RankBadge({super.key, required this.rank, this.fontSize, this.padding});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
          padding ?? const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(
          0xFF0A1212,
        ), // Very dark teal/black to match the image
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppColors.cyan.withValues(alpha: 0.6),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.cyan.withValues(alpha: 0.15),
            blurRadius: 4,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Text(
        'RANK $rank',
        style: TextStyle(
          color: AppColors.purple,
          fontWeight: FontWeight.w900,
          fontSize: fontSize ?? 16,
          letterSpacing: 1.5,
          shadows: [
            Shadow(
              color: AppColors.purple.withValues(alpha: 0.7),
              blurRadius: 10,
            ),
          ],
        ),
      ),
    );
  }
}
