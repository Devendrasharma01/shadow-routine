import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/player_data_manager.dart';

class RecoveryDialog extends StatefulWidget {
  const RecoveryDialog({super.key});

  @override
  State<RecoveryDialog> createState() => _RecoveryDialogState();
}

class _RecoveryDialogState extends State<RecoveryDialog> {
  String? _selectedCategory;
  bool _showSuccessOverlay = false;

  void _handleRecovery(PlayerDataManager manager, String category) async {
    setState(() {
      _selectedCategory = category;
    });

    // Flash effect delay (Simulates the "Flash Bright Purple" on tap)
    await Future.delayed(const Duration(milliseconds: 300));

    manager.applyInstantRecovery(category);

    setState(() {
      _showSuccessOverlay = true;
    });

    // Show system message overlay briefly then close
    await Future.delayed(const Duration(milliseconds: 1200));
    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final manager = context.watch<PlayerDataManager>();
    const accentColor = Color(0xFF00E5FF);

    return Center(
      child: Material(
        color: Colors.transparent,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: MediaQuery.of(context).size.width * 0.9,
              constraints: const BoxConstraints(maxWidth: 420),
              decoration: BoxDecoration(
                color: const Color(0xFF02080A).withValues(alpha: 0.98),
                border: Border.all(
                  color: accentColor.withValues(alpha: 0.2),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: accentColor.withValues(alpha: 0.1),
                    blurRadius: 30,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Stack(
                children: [
                  _buildCornerBrackets(accentColor),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildHeader(accentColor),
                      Flexible(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(24.0),
                          child: Column(
                            children: [
                              _buildAlertBadge(),
                              const SizedBox(height: 20),
                              const _GlitchText(
                                text:
                                    "VITALITY CRITICAL: SYSTEM OVERRIDE ACTIVE",
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.5,
                                ),
                              ),
                              const SizedBox(height: 30),
                              _buildRecoveryGrid(manager, accentColor),
                              const SizedBox(height: 30),
                              _buildCancelButton(),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (_showSuccessOverlay) _buildSuccessOverlay(accentColor),
          ],
        ),
      ),
    );
  }

  Widget _buildCornerBrackets(Color color) {
    return Positioned.fill(
      child: Stack(
        children: [
          Positioned(top: 0, left: 0, child: _Bracket(color: color)),
          Positioned(
            top: 0,
            right: 0,
            child: RotatedBox(quarterTurns: 1, child: _Bracket(color: color)),
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: RotatedBox(quarterTurns: 2, child: _Bracket(color: color)),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            child: RotatedBox(quarterTurns: 3, child: _Bracket(color: color)),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: color.withValues(alpha: 0.15)),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.warning_amber_rounded, color: color, size: 20),
          const SizedBox(width: 8),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '[ SYSTEM MESSAGE ]',
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                  letterSpacing: 4,
                  shadows: [
                    Shadow(color: color.withValues(alpha: 0.5), blurRadius: 10),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          _buildHazardIcon(),
        ],
      ),
    );
  }

  Widget _buildHazardIcon() {
    return Container(
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        color: Colors.yellow,
        borderRadius: BorderRadius.circular(2),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(2),
        child: CustomPaint(painter: _HazardPainter()),
      ),
    );
  }

  Widget _buildAlertBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF1A0508),
        border: Border.all(color: const Color(0xFF6B111A), width: 1),
      ),
      child: const Text(
        'CRITICAL STATUS',
        style: TextStyle(
          color: Color(0xFFFF1744),
          fontWeight: FontWeight.w900,
          fontSize: 10,
          letterSpacing: 2,
        ),
      ),
    );
  }

  Widget _buildRecoveryGrid(PlayerDataManager manager, Color color) {
    final categories = [
      {'name': 'Meat', 'icon': '🥩', 'rate': '+50%'},
      {'name': 'Fruits', 'icon': '🍎', 'rate': '+30%'},
      {'name': 'Vegetables', 'icon': '🥗', 'rate': '+20%'},
      {'name': 'Fast Food', 'icon': '🍔', 'rate': '+5%'},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1.1,
      ),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final cat = categories[index];
        final isSelected = _selectedCategory == cat['name'];
        return _RecoveryCard(
          name: cat['name']!,
          icon: cat['icon']!,
          rate: cat['rate']!,
          color: color,
          isSelected: isSelected,
          onTap: () => _handleRecovery(manager, cat['name']!),
        );
      },
    );
  }

  Widget _buildCancelButton() {
    return GestureDetector(
      onTap: () => Navigator.pop(context),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.white10),
          color: Colors.black26,
        ),
        child: const Center(
          child: Text(
            'CLOSE SYSTEM WINDOW',
            style: TextStyle(
              color: Colors.white38,
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 2,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSuccessOverlay(Color color) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const _GlitchText(
              text: "SYSTEM MESSAGE",
              style: TextStyle(
                color: Color(0xFFBB00FF),
                fontSize: 24,
                fontWeight: FontWeight.w900,
                letterSpacing: 4,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              "VITALITY RESTORED",
              style: TextStyle(
                color: color,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
                shadows: [Shadow(color: color, blurRadius: 15)],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecoveryCard extends StatelessWidget {
  final String name;
  final String icon;
  final String rate;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  const _RecoveryCard({
    required this.name,
    required this.icon,
    required this.rate,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = isSelected ? const Color(0xFFBB00FF) : color;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: isSelected
              ? activeColor.withValues(alpha: 0.2)
              : Colors.black45,
          border: Border.all(
            color: activeColor.withValues(alpha: isSelected ? 0.8 : 0.3),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: activeColor.withValues(alpha: 0.4),
                    blurRadius: 15,
                  ),
                ]
              : null,
        ),
        child: Stack(
          children: [
            // L-Accents
            Positioned(
              top: 0,
              left: 0,
              child: _SmallBracket(color: activeColor),
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: RotatedBox(
                quarterTurns: 2,
                child: _SmallBracket(color: activeColor),
              ),
            ),

            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Center(
                  child: _HexagonIcon(icon: icon, color: activeColor),
                ),
                const SizedBox(height: 12),
                Text(
                  name.toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.2,
                  ),
                ),
                Text(
                  rate,
                  style: TextStyle(
                    color: activeColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                    shadows: [
                      Shadow(
                        color: activeColor.withValues(alpha: 0.5),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _HexagonIcon extends StatelessWidget {
  final String icon;
  final Color color;

  const _HexagonIcon({required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _HexPainter(color: color),
      child: Container(
        width: 45,
        height: 50,
        alignment: Alignment.center,
        child: Text(icon, style: const TextStyle(fontSize: 22)),
      ),
    );
  }
}

class _HexPainter extends CustomPainter {
  final Color color;
  _HexPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final path = Path();
    final w = size.width;
    final h = size.height;

    path.moveTo(w * 0.5, 0);
    path.lineTo(w, h * 0.25);
    path.lineTo(w, h * 0.75);
    path.lineTo(w * 0.5, h);
    path.lineTo(0, h * 0.75);
    path.lineTo(0, h * 0.25);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _HazardPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black
      ..strokeWidth = 3;

    for (double i = -size.width; i < size.width * 2; i += 6) {
      canvas.drawLine(Offset(i, 0), Offset(i + size.width, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

class _GlitchText extends StatefulWidget {
  final String text;
  final TextStyle style;

  const _GlitchText({required this.text, required this.style});

  @override
  State<_GlitchText> createState() => _GlitchTextState();
}

class _GlitchTextState extends State<_GlitchText> {
  bool _glitch = false;
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 1500), (timer) {
      if (mounted) {
        setState(() => _glitch = true);
        Future.delayed(const Duration(milliseconds: 150), () {
          if (mounted) setState(() => _glitch = false);
        });
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedDefaultTextStyle(
      duration: const Duration(milliseconds: 50),
      style: widget.style.copyWith(
        letterSpacing: _glitch ? 4 : widget.style.letterSpacing,
        color: _glitch ? const Color(0xFFBB00FF) : widget.style.color,
      ),
      child: Text(widget.text),
    );
  }
}

class _Bracket extends StatelessWidget {
  final Color color;
  const _Bracket({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: color, width: 3),
          left: BorderSide(color: color, width: 3),
        ),
      ),
    );
  }
}

class _SmallBracket extends StatelessWidget {
  final Color color;
  const _SmallBracket({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: color, width: 2),
          left: BorderSide(color: color, width: 2),
        ),
      ),
    );
  }
}
