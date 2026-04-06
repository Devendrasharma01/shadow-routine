import 'package:flutter/material.dart';
import 'dart:ui' as ui;
import 'package:provider/provider.dart';
import '../../../core/providers/player_data_manager.dart';

class JobChangeScreen extends StatefulWidget {
  const JobChangeScreen({super.key});

  @override
  State<JobChangeScreen> createState() => _JobChangeScreenState();
}

class _JobChangeScreenState extends State<JobChangeScreen> {
  final PageController _pageController = PageController(viewportFraction: 0.8);
  int _currentPage = 0;

  final List<JobOption> _jobs = [
    JobOption(
      title: 'ASSASSIN',
      description: 'A master of shadows and lethal precision.',
      color: const Color(0xFFB44BFF),
      auraColor: const Color(0xFFE040FB),
      stats: {'AGI': 'A', 'STR': 'B', 'INT': 'C'},
      abilities: [
        Ability(name: 'STEALTH', desc: 'Become invisible (5s duration).'),
        Ability(name: 'BLOODLUST', desc: '15% Crit chance (10s duration).'),
        Ability(name: 'DAGGER THROW', desc: 'Ranged physical attack.'),
      ],
      synergy: 'HIGH SYNERGY: DAGGERS/SHORTSWORDS',
      synergyColor: const Color(0xFF00FF94),
      icon: Icons.bolt,
    ),
    JobOption(
      title: 'MAGE',
      description: 'A conduit of immense magical power.',
      color: const Color(0xFF00D1FF),
      auraColor: const Color(0xFF40C4FF),
      stats: {'INT': 'A+', 'MANA': 'A', 'STR': 'E'},
      abilities: [
        Ability(name: 'FIREBALL', desc: 'Powerful area fire damage.'),
        Ability(name: 'MANA SHIELD', desc: 'Absorb damage with MP.'),
        Ability(name: 'TELEPORT', desc: 'Instant short-range blink.'),
      ],
      synergy: 'HIGH SYNERGY: STAVES/ORBS',
      synergyColor: const Color(0xFF00D1FF),
      icon: Icons.auto_fix_high,
    ),
    JobOption(
      title: 'FIGHTER',
      description: 'A brutal warrior of overwhelming strength.',
      color: const Color(0xFFFFD700),
      auraColor: const Color(0xFFFFA000),
      stats: {'STR': 'A', 'VIT': 'A', 'AGI': 'D'},
      abilities: [
        Ability(name: 'QUAKE', desc: 'Slam the ground to stun enemies.'),
        Ability(name: 'BERSERK', desc: 'Increase ATK by 50% for 12s.'),
        Ability(name: 'IRON SKIN', desc: 'Passive 20% DMG reduction.'),
      ],
      synergy: 'HIGH SYNERGY: BLUNT WEAPONS/GAUNTLETS',
      synergyColor: const Color(0xFFFFAB40),
      icon: Icons.fitness_center,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pageController.addListener(() {
      if (_pageController.hasClients) {
        int next = _pageController.page!.round();
        if (_currentPage != next) {
          setState(() {
            _currentPage = next;
          });
        }
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeJob = _jobs[_currentPage];

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Background
          const _JobChangeBackground(),

          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 40),
                // Header
                _buildHeader(),
                const SizedBox(height: 10),
                _buildSubtitle(),

                const Spacer(),

                // Swiping Cards
                SizedBox(
                  height: 450,
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: _jobs.length,
                    itemBuilder: (context, index) {
                      return _JobCard(
                        job: _jobs[index],
                        isFocused: index == _currentPage,
                      );
                    },
                  ),
                ),

                const SizedBox(height: 30),

                // Page Indicators
                _buildPageIndicators(),

                const SizedBox(height: 40),

                // Selection Action
                _buildConfirmButton(activeJob),

                const SizedBox(height: 20),

                // System Subtitle
                const Text(
                  "[Swipe to View Details. Tapping Confirm locks your path.]",
                  style: TextStyle(
                    color: Colors.white38,
                    fontFamily: 'Courier',
                    fontSize: 10,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return ShaderMask(
      shaderCallback: (bounds) => const LinearGradient(
        colors: [Colors.white, Color(0xFF00D1FF)],
      ).createShader(bounds),
      child: const Text(
        "JUDGEMENT SYSTEM: JOB CHANGE",
        style: TextStyle(
          color: Colors.white,
          fontSize: 24,
          fontWeight: FontWeight.w900,
          letterSpacing: 2.0,
          shadows: [Shadow(color: Color(0xFF00D1FF), blurRadius: 20)],
        ),
      ),
    );
  }

  Widget _buildSubtitle() {
    return const Text(
      "A PATH FORWARDS. A PATH OF POWER.",
      style: TextStyle(
        color: Colors.white70,
        fontSize: 12,
        fontWeight: FontWeight.bold,
        letterSpacing: 4.0,
      ),
    );
  }

  Widget _buildPageIndicators() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(_jobs.length, (index) {
        final isSelected = _currentPage == index;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 5),
          width: isSelected ? 12 : 8,
          height: isSelected ? 12 : 8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isSelected ? const Color(0xFF00D1FF) : Colors.white10,
            boxShadow: isSelected
                ? [
                    const BoxShadow(
                      color: Color(0xFF00D1FF),
                      blurRadius: 10,
                      spreadRadius: 1,
                    ),
                  ]
                : null,
          ),
        );
      }),
    );
  }

  Widget _buildConfirmButton(JobOption job) {
    return GestureDetector(
      onTap: () {
        context.read<PlayerDataManager>().dismissJobChange();
        Navigator.pop(context);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 18),
        decoration: BoxDecoration(
          color: Colors.black,
          border: Border.all(color: job.color, width: 2),
          borderRadius: BorderRadius.circular(4),
          boxShadow: [
            BoxShadow(
              color: job.color.withValues(alpha: 0.5),
              blurRadius: 20,
              spreadRadius: 2,
            ),
          ],
        ),
        child: const Text(
          "CONFIRM JOB CHANGE",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w900,
            letterSpacing: 2,
            fontSize: 16,
          ),
        ),
      ),
    );
  }
}

class _JobCard extends StatelessWidget {
  final JobOption job;
  final bool isFocused;

  const _JobCard({required this.job, required this.isFocused});

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: isFocused ? 1.0 : 0.85,
      duration: const Duration(milliseconds: 300),
      child: AnimatedOpacity(
        opacity: isFocused ? 1.0 : 0.5,
        duration: const Duration(milliseconds: 300),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 20),
          decoration: BoxDecoration(
            color: const Color(0xFF0A0E0E),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: job.color.withValues(alpha: 0.6),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: job.color.withValues(alpha: 0.2),
                blurRadius: 30,
                spreadRadius: 5,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Stack(
              children: [
                Positioned(
                  top: -50,
                  right: -50,
                  child: Container(
                    width: 200,
                    height: 200,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          job.auraColor.withValues(alpha: 0.3),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            job.title,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 2,
                              shadows: [
                                Shadow(color: job.auraColor, blurRadius: 10),
                              ],
                            ),
                          ),
                          Icon(job.icon, color: job.color, size: 32),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        job.description,
                        style: const TextStyle(
                          color: Colors.white60,
                          fontSize: 12,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        "STATS",
                        style: TextStyle(
                          color: Colors.white30,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...job.stats.entries.map(
                        (e) => _buildStatRow(e.key, e.value, job.color),
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        "CORE ABILITIES",
                        style: TextStyle(
                          color: Colors.white30,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...job.abilities.map(
                        (a) => _buildAbilityItem(a, job.color),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: job.synergyColor.withValues(alpha: 0.1),
                          border: Border.all(
                            color: job.synergyColor.withValues(alpha: 0.5),
                          ),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          job.synergy,
                          style: TextStyle(
                            color: job.synergyColor,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(
            "$label:",
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 16,
              fontWeight: FontWeight.w900,
              shadows: [Shadow(color: color, blurRadius: 8)],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAbilityItem(Ability ability, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 4),
            width: 4,
            height: 4,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ability.name,
                  style: TextStyle(
                    color: color,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
                Text(
                  ability.desc,
                  style: const TextStyle(color: Colors.white38, fontSize: 10),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _JobChangeBackground extends StatelessWidget {
  const _JobChangeBackground();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(color: const Color(0xFF050505)),

        Positioned.fill(
          child: Opacity(
            opacity: 0.4,
            child: CustomPaint(painter: EnergyFieldPainter()),
          ),
        ),

        const Positioned.fill(child: _RuneBackground()),

        Positioned.fill(
          child: Opacity(
            opacity: 0.05,
            child: Image.network(
              'https://media.giphy.com/media/oEI9uWUicG7vHl1qEa/giphy.gif',
              fit: BoxFit.cover,
            ),
          ),
        ),

        Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              colors: [Colors.transparent, Colors.black.withValues(alpha: 0.8)],
              stops: const [0.4, 1.0],
            ),
          ),
        ),
      ],
    );
  }
}

class EnergyFieldPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    final paintCyan = Paint()
      ..shader = ui.Gradient.radial(center, size.width * 0.8, [
        const Color(0xFF00D1FF).withValues(alpha: 0.3),
        Colors.transparent,
      ])
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 50);
    canvas.drawCircle(center, size.width * 0.6, paintCyan);

    final paintPurple = Paint()
      ..shader = ui.Gradient.radial(
        Offset(size.width * 0.7, size.height * 0.3),
        size.width * 0.6,
        [const Color(0xFFB44BFF).withValues(alpha: 0.2), Colors.transparent],
      )
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 40);
    canvas.drawCircle(
      Offset(size.width * 0.7, size.height * 0.3),
      size.width * 0.5,
      paintPurple,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _RuneBackground extends StatefulWidget {
  const _RuneBackground();

  @override
  State<_RuneBackground> createState() => _RuneBackgroundState();
}

class _RuneBackgroundState extends State<_RuneBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Opacity(
          opacity: 0.05 + (_controller.value * 0.1),
          child: CustomPaint(painter: RunePainter()),
        );
      },
    );
  }
}

class RunePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF00D1FF)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    final spacing = 100.0;
    for (double i = 0; i < size.width; i += spacing) {
      for (double j = 0; j < size.height; j += spacing) {
        if ((i + j) % 3 == 0) {
          _drawRune(canvas, Offset(i + 50, j + 50), paint);
        }
      }
    }
  }

  void _drawRune(Canvas canvas, Offset center, Paint paint) {
    final path = Path();
    path.moveTo(center.dx - 10, center.dy - 10);
    path.lineTo(center.dx + 10, center.dy + 10);
    path.moveTo(center.dx + 10, center.dy - 10);
    path.lineTo(center.dx - 10, center.dy + 10);
    path.addOval(Rect.fromCircle(center: center, radius: 15));
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class JobOption {
  final String title;
  final String description;
  final Color color;
  final Color auraColor;
  final Map<String, String> stats;
  final List<Ability> abilities;
  final String synergy;
  final Color synergyColor;
  final IconData icon;

  JobOption({
    required this.title,
    required this.description,
    required this.color,
    required this.auraColor,
    required this.stats,
    required this.abilities,
    required this.synergy,
    required this.synergyColor,
    required this.icon,
  });
}

class Ability {
  final String name;
  final String desc;
  Ability({required this.name, required this.desc});
}
