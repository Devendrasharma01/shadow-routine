import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

class SystemAuthColors {
  static const Color bgObsidian = Color(0xFF05070B);
  static const Color cardFill = Color(0xFF080D16);
  static const Color inputFill = Color(0xFF050A12);
  static const Color neonCyan = Color(0xFF00E5FF);
  static const Color neonPurple = Color(0xFFB44BFF);
  static const Color errorCrimson = Color(0xFFFF4B6B);
  static const Color amberWarn = Color(0xFFFFB020);
}

class SystemAuthScaffold extends StatelessWidget {
  final Widget child;

  const SystemAuthScaffold({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: SystemAuthColors.bgObsidian,
        body: Stack(
          children: [
            const _BackgroundAura(),
            Positioned.fill(
              child: CustomPaint(painter: _HexSystemGridPainter()),
            ),
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 20,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 460),
                    child: SystemWindowCard(child: child),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SystemWindowCard extends StatelessWidget {
  final Widget child;

  const SystemWindowCard({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: SystemAuthColors.neonCyan.withValues(alpha: 0.16),
            blurRadius: 28,
            spreadRadius: 1,
          ),
          BoxShadow(
            color: SystemAuthColors.neonPurple.withValues(alpha: 0.12),
            blurRadius: 42,
            spreadRadius: -4,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: CustomPaint(
            foregroundPainter: const _HudBracketPainter(
              color: SystemAuthColors.neonCyan,
            ),
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 22),
              decoration: BoxDecoration(
                color: SystemAuthColors.cardFill.withValues(alpha: 0.8),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: SystemAuthColors.neonCyan.withValues(alpha: 0.55),
                  width: 1.4,
                ),
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

class SystemAuthHeader extends StatelessWidget {
  final Animation<double> pulseAnimation;
  final String badgeText;
  final String title;
  final String subtitle;

  const SystemAuthHeader({
    super.key,
    required this.pulseAnimation,
    required this.badgeText,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AnimatedBuilder(
          animation: pulseAnimation,
          builder: (context, child) {
            final glow = 0.2 + (pulseAnimation.value * 0.35);
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: SystemAuthColors.neonCyan.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                  color: SystemAuthColors.neonCyan.withValues(
                    alpha: 0.55 + (pulseAnimation.value * 0.4),
                  ),
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: SystemAuthColors.neonCyan.withValues(alpha: glow),
                    blurRadius: 12,
                  ),
                ],
              ),
              child: child,
            );
          },
          child: Text(
            badgeText,
            style: const TextStyle(
              color: SystemAuthColors.neonCyan,
              fontFamily: 'Courier',
              fontSize: 11,
              fontWeight: FontWeight.w900,
              letterSpacing: 2.2,
            ),
          ),
        ),
        const SizedBox(height: 16),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: ShaderMask(
            shaderCallback: (bounds) => const LinearGradient(
              colors: [SystemAuthColors.neonCyan, SystemAuthColors.neonPurple],
            ).createShader(bounds),
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 27,
                fontWeight: FontWeight.w900,
                fontStyle: FontStyle.italic,
                letterSpacing: 2.0,
                shadows: [
                  Shadow(color: SystemAuthColors.neonCyan, blurRadius: 16),
                  Shadow(color: SystemAuthColors.neonPurple, blurRadius: 24),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white60,
            fontSize: 12.5,
            height: 1.45,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 14),
        Container(
          height: 1,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.transparent,
                SystemAuthColors.neonCyan.withValues(alpha: 0.5),
                SystemAuthColors.neonPurple.withValues(alpha: 0.5),
                Colors.transparent,
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class SystemAuthSectionLabel extends StatelessWidget {
  final String title;

  const SystemAuthSectionLabel({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 3,
          height: 12,
          decoration: const BoxDecoration(
            color: SystemAuthColors.neonCyan,
            boxShadow: [
              BoxShadow(color: SystemAuthColors.neonCyan, blurRadius: 6),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 11,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.8,
          ),
        ),
      ],
    );
  }
}

class SystemAuthInputField extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final FocusNode focusNode;
  final IconData prefixIcon;
  final String? errorText;
  final bool obscureText;
  final TextInputType keyboardType;
  final TextCapitalization textCapitalization;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onSubmitted;
  final Widget? suffixIcon;

  const SystemAuthInputField({
    super.key,
    required this.label,
    required this.hint,
    required this.controller,
    required this.focusNode,
    required this.prefixIcon,
    this.errorText,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.textCapitalization = TextCapitalization.none,
    this.textInputAction = TextInputAction.next,
    this.onSubmitted,
    this.suffixIcon,
  });

  @override
  Widget build(BuildContext context) {
    final bool isFocused = focusNode.hasFocus;
    final bool hasError = errorText != null;
    final Color borderColor = hasError
        ? SystemAuthColors.errorCrimson
        : isFocused
        ? SystemAuthColors.neonCyan
        : Colors.white.withValues(alpha: 0.14);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: hasError
                ? SystemAuthColors.errorCrimson
                : isFocused
                ? SystemAuthColors.neonCyan
                : Colors.white60,
            fontSize: 10.5,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 6),
        AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          decoration: BoxDecoration(
            color: SystemAuthColors.inputFill.withValues(alpha: 0.9),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: borderColor,
              width: isFocused || hasError ? 1.5 : 1.0,
            ),
            boxShadow: [
              if (isFocused && !hasError)
                BoxShadow(
                  color: SystemAuthColors.neonCyan.withValues(alpha: 0.2),
                  blurRadius: 12,
                ),
              if (hasError)
                BoxShadow(
                  color: SystemAuthColors.errorCrimson.withValues(alpha: 0.18),
                  blurRadius: 10,
                ),
            ],
          ),
          child: TextField(
            controller: controller,
            focusNode: focusNode,
            obscureText: obscureText,
            keyboardType: keyboardType,
            textCapitalization: textCapitalization,
            textInputAction: textInputAction,
            onSubmitted: onSubmitted,
            cursorColor: SystemAuthColors.neonCyan,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.4,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(
                color: Colors.white.withValues(alpha: 0.24),
                fontSize: 13,
              ),
              prefixIcon: Icon(
                prefixIcon,
                color: hasError
                    ? SystemAuthColors.errorCrimson
                    : isFocused
                    ? SystemAuthColors.neonCyan
                    : Colors.white38,
                size: 19,
              ),
              suffixIcon: suffixIcon,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 14,
              ),
            ),
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: 5),
          SystemAuthInlineError(message: errorText!),
        ],
      ],
    );
  }
}

class SystemAuthInlineError extends StatelessWidget {
  final String message;

  const SystemAuthInlineError({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 1.5),
          child: Icon(
            Icons.warning_amber_rounded,
            size: 13,
            color: SystemAuthColors.amberWarn,
          ),
        ),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            message,
            style: const TextStyle(
              color: SystemAuthColors.errorCrimson,
              fontFamily: 'Courier',
              fontSize: 10.5,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.3,
            ),
          ),
        ),
      ],
    );
  }
}

class SystemAuthErrorBanner extends StatelessWidget {
  final String message;

  const SystemAuthErrorBanner({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: SystemAuthColors.errorCrimson.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: SystemAuthColors.errorCrimson.withValues(alpha: 0.75),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: SystemAuthColors.errorCrimson.withValues(alpha: 0.18),
            blurRadius: 12,
          ),
        ],
      ),
      child: SystemAuthInlineError(message: message),
    );
  }
}

class SystemAuthGradientButton extends StatelessWidget {
  final String label;
  final bool enabled;
  final bool isLoading;
  final VoidCallback onTap;

  const SystemAuthGradientButton({
    super.key,
    required this.label,
    required this.enabled,
    required this.isLoading,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool canTap = enabled && !isLoading;

    return GestureDetector(
      onTap: canTap ? onTap : null,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 220),
        opacity: canTap ? 1.0 : 0.38,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          width: double.infinity,
          height: 52,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            gradient: const LinearGradient(
              colors: [SystemAuthColors.neonCyan, SystemAuthColors.neonPurple],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            boxShadow: canTap
                ? [
                    BoxShadow(
                      color: SystemAuthColors.neonCyan.withValues(alpha: 0.45),
                      blurRadius: 18,
                      offset: const Offset(-4, 0),
                    ),
                    BoxShadow(
                      color: SystemAuthColors.neonPurple.withValues(alpha: 0.4),
                      blurRadius: 18,
                      offset: const Offset(4, 0),
                    ),
                  ]
                : null,
          ),
          child: Center(
            child: isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: Colors.black,
                    ),
                  )
                : Text(
                    label,
                    style: const TextStyle(
                      color: Color(0xFF04070D),
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 3.0,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

Future<void> showSystemAuthNoticeDialog({
  required BuildContext context,
  required String title,
  required String message,
  String buttonLabel = 'CONFIRM',
}) {
  return showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.85),
    builder: (context) => Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: const Color(0xFF0A0F18),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: SystemAuthColors.neonCyan.withValues(alpha: 0.7),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: SystemAuthColors.neonCyan.withValues(alpha: 0.2),
              blurRadius: 24,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: SystemAuthColors.neonCyan,
                fontFamily: 'Courier',
                fontSize: 12,
                fontWeight: FontWeight.w900,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 13,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),
            GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: SystemAuthColors.neonCyan.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: SystemAuthColors.neonCyan,
                    width: 1.5,
                  ),
                ),
                child: Center(
                  child: Text(
                    buttonLabel,
                    style: const TextStyle(
                      color: SystemAuthColors.neonCyan,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _BackgroundAura extends StatelessWidget {
  const _BackgroundAura();

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Stack(
        children: [
          Positioned(
            top: -120,
            left: -80,
            child: Container(
              width: 340,
              height: 340,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    SystemAuthColors.neonCyan.withValues(alpha: 0.18),
                    SystemAuthColors.neonCyan.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -140,
            right: -100,
            child: Container(
              width: 380,
              height: 380,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    SystemAuthColors.neonPurple.withValues(alpha: 0.2),
                    SystemAuthColors.neonPurple.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: 260,
            right: -120,
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    SystemAuthColors.neonCyan.withValues(alpha: 0.08),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HexSystemGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = SystemAuthColors.neonCyan.withValues(alpha: 0.055)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    const double radius = 32;
    final double hexWidth = radius * math.sqrt(3);
    final double hexHeight = radius * 2;

    for (
      double y = -hexHeight;
      y < size.height + hexHeight;
      y += hexHeight * 0.75
    ) {
      final int rowIndex = (y / (hexHeight * 0.75)).floor();
      final double rowOffset = rowIndex.isEven ? 0 : hexWidth / 2;
      for (double x = -hexWidth; x < size.width + hexWidth; x += hexWidth) {
        _drawHexagon(canvas, Offset(x + rowOffset, y), radius, paint);
      }
    }
  }

  void _drawHexagon(Canvas canvas, Offset center, double radius, Paint paint) {
    final path = Path();
    for (int i = 0; i < 6; i++) {
      final angle = (i * 60 - 30) * math.pi / 180;
      final dx = center.dx + radius * math.cos(angle);
      final dy = center.dy + radius * math.sin(angle);
      if (i == 0) {
        path.moveTo(dx, dy);
      } else {
        path.lineTo(dx, dy);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _HudBracketPainter extends CustomPainter {
  final Color color;

  const _HudBracketPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    const double len = 18;
    const double inset = 0.5;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.square
      ..style = PaintingStyle.stroke;

    final glowPaint = Paint()
      ..color = color.withValues(alpha: 0.45)
      ..strokeWidth = 5.5
      ..strokeCap = StrokeCap.square
      ..style = PaintingStyle.stroke
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

    final path = Path()
      // Top-left
      ..moveTo(inset, inset + len)
      ..lineTo(inset, inset)
      ..lineTo(inset + len, inset)
      // Top-right
      ..moveTo(size.width - inset - len, inset)
      ..lineTo(size.width - inset, inset)
      ..lineTo(size.width - inset, inset + len)
      // Bottom-left
      ..moveTo(inset, size.height - inset - len)
      ..lineTo(inset, size.height - inset)
      ..lineTo(inset + len, size.height - inset)
      // Bottom-right
      ..moveTo(size.width - inset - len, size.height - inset)
      ..lineTo(size.width - inset, size.height - inset)
      ..lineTo(size.width - inset, size.height - inset - len);

    canvas.drawPath(path, glowPaint);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _HudBracketPainter oldDelegate) =>
      oldDelegate.color != color;
}
