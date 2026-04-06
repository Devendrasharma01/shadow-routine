import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class RankBadge extends StatelessWidget {
  final String rank;
  final double? fontSize;
  final EdgeInsetsGeometry? padding;

  const RankBadge({super.key, required this.rank, this.fontSize, this.padding});

  @override
  Widget build(BuildContext context) {
    // Extract only the rank letter (e.g., "E-Rank Hunter" -> "E")
    String displayLetter = rank.split('-')[0].split(' ')[0].toUpperCase();
    final bool isNational = rank.toLowerCase().contains('national');
    if (isNational) displayLetter = 'S';

    final Color badgeColor = isNational
        ? const Color(0xFFFFD700)
        : AppColors.cyan;
    final Color textColor = isNational
        ? const Color(0xFFFFD700)
        : AppColors.purple;

    return Container(
      padding:
          padding ?? const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF0A1212),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: badgeColor.withValues(alpha: 0.6),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: badgeColor.withValues(alpha: 0.15),
            blurRadius: 4,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Text(
        isNational ? 'NATIONAL LEVEL' : 'RANK $displayLetter',
        style: TextStyle(
          color: textColor,
          fontWeight: FontWeight.w900,
          fontSize: fontSize ?? 11,
          letterSpacing: 1.0,
          shadows: [
            Shadow(color: textColor.withValues(alpha: 0.7), blurRadius: 8),
          ],
        ),
      ),
    );
  }
}
