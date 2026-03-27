import 'package:flutter/material.dart';

class ManaCrystalIcon extends StatelessWidget {
  final double size;
  const ManaCrystalIcon({super.key, this.size = 32});

  @override
  Widget build(BuildContext context) {
    const Color crystalBlue = Color(0xFF00E5FF);
    const Color deepBlue = Color(0xFF00B8D4);
    const Color lightBlue = Color(0xFFE0F7FA);

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background Glow
          Container(
            width: size * 0.6,
            height: size * 0.6,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: crystalBlue.withValues(alpha: 0.8),
                  blurRadius: size * 0.5,
                  spreadRadius: 2,
                ),
              ],
            ),
          ),
          // Main Crystal Cluster
          CustomPaint(
            size: Size(size, size),
            painter: _CrystalPainter(
              crystalColor: crystalBlue,
              deepColor: deepBlue,
              lightColor: lightBlue,
            ),
          ),
        ],
      ),
    );
  }
}

class _CrystalPainter extends CustomPainter {
  final Color crystalColor;
  final Color deepColor;
  final Color lightColor;

  _CrystalPainter({
    required this.crystalColor,
    required this.deepColor,
    required this.lightColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // Center Shard
    _drawShard(canvas, [
      Offset(center.dx, center.dy - size.height * 0.45),
      Offset(center.dx + size.width * 0.15, center.dy - size.height * 0.05),
      Offset(center.dx, center.dy + size.height * 0.25),
      Offset(center.dx - size.width * 0.15, center.dy - size.height * 0.05),
    ], crystalColor);

    // Right Side Shard
    _drawShard(canvas, [
      Offset(center.dx + size.width * 0.1, center.dy - size.height * 0.15),
      Offset(center.dx + size.width * 0.35, center.dy + size.height * 0.1),
      Offset(center.dx + size.width * 0.2, center.dy + size.height * 0.35),
      Offset(center.dx + size.width * 0.05, center.dy + size.height * 0.1),
    ], deepColor);

    // Left Side Shard
    _drawShard(canvas, [
      Offset(center.dx - size.width * 0.1, center.dy - size.height * 0.15),
      Offset(center.dx - size.width * 0.35, center.dy + size.height * 0.1),
      Offset(center.dx - size.width * 0.2, center.dy + size.height * 0.35),
      Offset(center.dx - size.width * 0.05, center.dy + size.height * 0.1),
    ], deepColor);

    // Highlights for depth
    final highlightPaint = Paint()
      ..color = lightColor.withValues(alpha: 0.6)
      ..style = PaintingStyle.fill;

    // Center highlight
    final hPath = Path()
      ..moveTo(center.dx, center.dy - size.height * 0.45)
      ..lineTo(center.dx + size.width * 0.05, center.dy - size.height * 0.05)
      ..lineTo(center.dx, center.dy + size.height * 0.25)
      ..close();
    canvas.drawPath(hPath, highlightPaint);
  }

  void _drawShard(Canvas canvas, List<Offset> points, Color color) {
    final path = Path()..addPolygon(points, true);
    canvas.drawPath(path, Paint()..color = color);

    final borderPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;
    canvas.drawPath(path, borderPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
