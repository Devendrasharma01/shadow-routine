import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../utils/responsive_helper.dart';

class ShadowContainer extends StatelessWidget {
  final Widget child;
  final Color borderColor;
  final double? padding;
  final double? width;
  final double? height;
  final double? borderRadius;

  const ShadowContainer({
    super.key,
    required this.child,
    this.borderColor = AppColors.cyan,
    this.padding,
    this.width,
    this.height,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    // Initialize ResponsiveHelper
    ResponsiveHelper().init(context);

    return Container(
      width: width,
      height: height,
      padding: EdgeInsets.all(
        padding ?? 5.w,
      ), // Use responsive width for padding
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(borderRadius ?? 4.w),
        border: Border.all(
          color: borderColor.withValues(alpha: 0.3),
          width: 0.4.w, // Responsive border width
        ),
        boxShadow: [
          BoxShadow(
            color: borderColor.withValues(alpha: 0.05),
            blurRadius: 4.w,
            spreadRadius: 0.5.w,
          ),
        ],
      ),
      child: child,
    );
  }
}
