import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'shadow_button.dart';

class SystemOverlay extends StatelessWidget {
  final String title;
  final String message;
  final String buttonLabel;
  final VoidCallback onConfirm;
  final Widget? content;
  final Color accentColor;

  const SystemOverlay({
    super.key,
    this.title = "[ SYSTEM MESSAGE ]",
    required this.message,
    this.buttonLabel = "ACCEPT",
    required this.onConfirm,
    this.content,
    this.accentColor = AppColors.cyan,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withValues(alpha: 0.9),
      width: double.infinity,
      height: double.infinity,
      child: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  border: Border.all(color: accentColor, width: 1.5),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  title,
                  style: AppTextStyles.systemHeader.copyWith(
                    color: accentColor,
                  ),
                ),
              ),
              const SizedBox(height: 40),

              // Message
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Text(
                  message,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyMain.copyWith(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              if (content != null) ...[const SizedBox(height: 30), content!],

              const SizedBox(height: 60),

              // Confirm Button
              ShadowButton(
                label: buttonLabel,
                onTap: onConfirm,
                color: accentColor,
                isLarge: true,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
