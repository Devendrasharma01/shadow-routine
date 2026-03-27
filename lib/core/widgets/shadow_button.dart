import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class ShadowButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final Color color;
  final bool isActive;
  final bool isLarge;

  const ShadowButton({
    super.key,
    required this.label,
    this.onTap,
    this.color = AppColors.cyan,
    this.isActive = true,
    this.isLarge = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isActive ? onTap : null,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: isLarge ? 40 : 20,
          vertical: isLarge ? 18 : 12,
        ),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isActive
              ? color.withValues(alpha: 0.1)
              : Colors.white.withValues(alpha: 0.05),
          border: Border.all(
            color: isActive ? color : Colors.white.withValues(alpha: 0.1),
            width: 2,
          ),
          borderRadius: BorderRadius.circular(8),
          boxShadow: isActive
              ? [BoxShadow(color: color.withValues(alpha: 0.3), blurRadius: 10)]
              : null,
        ),
        child: Text(
          label,
          style: AppTextStyles.buttonLabel.copyWith(
            color: isActive ? color : Colors.white24,
          ),
        ),
      ),
    );
  }
}
