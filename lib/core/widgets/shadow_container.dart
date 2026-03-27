import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class ShadowContainer extends StatelessWidget {
  final Widget child;
  final Color borderColor;
  final double padding;
  final double? width;
  final double? height;

  const ShadowContainer({
    super.key,
    required this.child,
    this.borderColor = AppColors.cyan,
    this.padding = 20.0,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: borderColor.withValues(alpha: 0.3),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: borderColor.withValues(alpha: 0.05),
            blurRadius: 15,
            spreadRadius: 2,
          ),
        ],
      ),
      child: child,
    );
  }
}
