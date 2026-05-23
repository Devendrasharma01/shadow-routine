import 'package:flutter/material.dart';
import 'dart:ui' as ui;
import 'package:provider/provider.dart';
import '../../dashboard/ui/dashboard_screen.dart';
import '../../quests/ui/quests_screen.dart';
import '../../shop_rewards/ui/shop_screen.dart';
import '../../shop_rewards/ui/collection_screen.dart';
import '../../../core/providers/player_data_manager.dart';
import '../../../core/utils/daily_warmup_helper.dart';

class AppNavigation extends StatefulWidget {
  const AppNavigation({super.key});

  @override
  State<AppNavigation> createState() => _AppNavigationState();
}

class _AppNavigationState extends State<AppNavigation>
    with TickerProviderStateMixin {
  int _selectedIndex = 0;
  late AnimationController _pulsateController;

  @override
  void initState() {
    super.initState();
    _pulsateController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulsateController.dispose();
    super.dispose();
  }

  final List<Widget> _screens = [
    const DashboardScreen(),
    const QuestsScreen(),
    const DungeonScreen(),
    const CollectionScreen(),
    const ShopScreen(),
  ];

  void _onItemTapped(int index) async {
    if (index == 1) {
      // Check for Daily Warmup Alert when Quests tab is selected
      await showDailyWarmupIfNeeded(context);
    }
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    final bool isGestureMode = bottomPadding > 0 && bottomPadding < 40;

    return Scaffold(
      backgroundColor: Colors.black,
      extendBody: true,
      body: Stack(
        children: [
          IndexedStack(index: _selectedIndex, children: _screens),

          // UNIFIED OVERLAY SYSTEM (Prevents Overlapping)
          Consumer<PlayerDataManager>(
            builder: (context, manager, child) {
              if (manager.showJobQuestOverlay) {
                return _buildJobQuestOverlay(context, manager);
              }
              if (manager.showJobQuestSuccessOverlay) {
                return _buildJobQuestSuccessOverlay(context, manager);
              }
              if (manager.showJobChangeOverlay) {
                return _buildGlobalJobChangeOverlay(context, manager);
              }
              if (manager.showRankUpOverlay) {
                return _buildGlobalRankUpOverlay(context, manager);
              }
              if (manager.showLevelUpOverlay) {
                return _buildGlobalLevelUpOverlay(context, manager);
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      bottomNavigationBar: Container(
        margin: EdgeInsets.only(
          left: isGestureMode ? 16 : 0,
          right: isGestureMode ? 16 : 0,
          bottom: isGestureMode ? bottomPadding + 15 : 0,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(isGestureMode ? 32 : 0),
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Container(
              height: 80 + (isGestureMode ? 0 : bottomPadding),
              padding: EdgeInsets.only(
                bottom: isGestureMode ? 0 : bottomPadding,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFF0A0E0E).withValues(alpha: 0.8),
                borderRadius: BorderRadius.circular(isGestureMode ? 32 : 0),
                border: Border.all(
                  color: const Color(0xFF00D1FF).withValues(alpha: 0.3),
                  width: 1.8,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFB44BFF).withValues(alpha: 0.15),
                    blurRadius: 25,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildNavItem(Icons.person, 'STATUS', 0),
                  _buildNavItem(Icons.assignment, 'QUESTS', 1),
                  _buildNavItem(Icons.castle, 'DUNGEON', 2),
                  _buildNavItem(Icons.inventory_2, 'COLLECTION', 3),
                  _buildNavItem(Icons.shopping_bag, 'SHOP', 4),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGlobalLevelUpOverlay(
    BuildContext context,
    PlayerDataManager manager,
  ) {
    return Container(
      color: Colors.black.withValues(alpha: 0.85),
      width: double.infinity,
      height: double.infinity,
      child: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: GridPainter())),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black,
                    border: Border.all(
                      color: const Color(0xFF00D1FF),
                      width: 1.5,
                    ),
                    borderRadius: BorderRadius.circular(4),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF00D1FF).withValues(alpha: 0.3),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: const Text(
                    "[ SYSTEM MESSAGE ]",
                    style: TextStyle(
                      color: Color(0xFF00D1FF),
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(height: 40),
                ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    colors: [Color(0xFFB44BFF), Color(0xFF00D1FF)],
                  ).createShader(bounds),
                  child: const Text(
                    'LEVEL UP!',
                    style: TextStyle(
                      fontSize: 64,
                      fontWeight: FontWeight.w900,
                      fontStyle: FontStyle.italic,
                      color: Colors.white,
                      shadows: [
                        Shadow(color: Color(0xFF00D1FF), blurRadius: 20),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  "Your capabilities have evolved.",
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 40),
                _buildStatChangeRow(
                  "Level",
                  "${manager.prevLevel}",
                  "${manager.level}",
                ),
                const SizedBox(height: 15),
                _buildStatChangeRow(
                  "Max HP",
                  "${manager.prevMaxHp.toInt()}",
                  "${manager.maxHp.toInt()}",
                ),
                const SizedBox(height: 60),
                GestureDetector(
                  onTap: () => manager.dismissLevelUp(),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 60,
                      vertical: 18,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black,
                      border: Border.all(
                        color: const Color(0xFF00D1FF),
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF00D1FF).withValues(alpha: 0.4),
                          blurRadius: 15,
                        ),
                      ],
                    ),
                    child: const Text(
                      "ACCEPT",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 3,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatChangeRow(String label, String oldVal, String newVal) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white38,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(width: 20),
        Text(
          oldVal,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w900,
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 15),
          child: Icon(Icons.arrow_forward, color: Color(0xFF00D1FF), size: 20),
        ),
        Text(
          newVal,
          style: const TextStyle(
            color: Color(0xFF00FF94),
            fontSize: 22,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }

  Widget _buildGlobalRankUpOverlay(
    BuildContext context,
    PlayerDataManager manager,
  ) {
    final bool isNational = manager.level >= 80;

    return Container(
      color: Colors.black.withValues(alpha: 0.9),
      width: double.infinity,
      height: double.infinity,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              isNational ? "RULER'S INTERVENTION" : "SYSTEM EVOLUTION",
              style: TextStyle(
                color: isNational ? Colors.amber : const Color(0xFFB44BFF),
                letterSpacing: 6,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            TweenAnimationBuilder<double>(
              duration: const Duration(seconds: 1),
              tween: Tween(begin: 0, end: 1),
              builder: (context, value, child) {
                return Opacity(
                  opacity: value,
                  child: Transform.scale(
                    scale: 0.5 + (value * 0.5),
                    child: ShaderMask(
                      shaderCallback: (bounds) => LinearGradient(
                        colors: isNational
                            ? [Colors.amber, Colors.orangeAccent]
                            : [
                                const Color(0xFF00D1FF),
                                const Color(0xFFB44BFF),
                              ],
                      ).createShader(bounds),
                      child: Text(
                        'RANK UP!',
                        style: TextStyle(
                          fontSize: 70,
                          fontWeight: FontWeight.w900,
                          fontStyle: FontStyle.italic,
                          color: Colors.white,
                          shadows: [
                            Shadow(
                              color: isNational
                                  ? Colors.amber
                                  : const Color(0xFFB44BFF),
                              blurRadius: 30,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                manager.rankDescription,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 1.2,
                ),
              ),
            ),
            const SizedBox(height: 60),
            GestureDetector(
              onTap: () => manager.dismissRankUp(),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 50,
                  vertical: 18,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF0A0E0E),
                  border: Border.all(
                    color: isNational ? Colors.amber : const Color(0xFFB44BFF),
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color:
                          (isNational ? Colors.amber : const Color(0xFFB44BFF))
                              .withValues(alpha: 0.4),
                      blurRadius: 20,
                    ),
                  ],
                ),
                child: Text(
                  isNational ? "ASCEND" : "ACCEPT EVOLUTION",
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGlobalJobChangeOverlay(
    BuildContext context,
    PlayerDataManager manager,
  ) {
    return Container(
      color: Colors.black.withValues(alpha: 0.95),
      width: double.infinity,
      height: double.infinity,
      child: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: GridPainter())),
          Center(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 30),
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    manager.pendingJobColor,
                    manager.pendingJobColor.withValues(alpha: 0.5),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: manager.pendingJobColor.withValues(alpha: 0.3),
                    blurRadius: 30,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 40,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF0A0E0E),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "A NEW PATH HAS OPENED",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: manager.pendingJobColor,
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        fontStyle: FontStyle.italic,
                        letterSpacing: 2,
                        shadows: [
                          Shadow(
                            color: manager.pendingJobColor,
                            blurRadius: 20,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      "CLASS EVOLUTION SUCCESSFUL",
                      style: TextStyle(
                        color: Colors.white54,
                        fontSize: 10,
                        letterSpacing: 3,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 35),
                    Text(
                      manager.pendingJobTitle.toUpperCase(),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.5,
                        shadows: [
                          Shadow(
                            color: manager.pendingJobColor,
                            blurRadius: 15,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 25),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Text(
                        manager.pendingJobDescription,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 16,
                          height: 1.5,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 50),
                    GestureDetector(
                      onTap: () => manager.dismissJobChange(),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          color: Colors.black,
                          border: Border.all(
                            color: manager.pendingJobColor,
                            width: 2.0,
                          ),
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: [
                            BoxShadow(
                              color: manager.pendingJobColor.withValues(
                                alpha: 0.3,
                              ),
                              blurRadius: 15,
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Text(
                            "CLAIM POWER",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 3,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildJobQuestOverlay(
    BuildContext context,
    PlayerDataManager manager,
  ) {
    final config = manager.currentJobQuestConfig;
    final Color themeColor = config['color'];

    return Container(
      color: Colors.black.withValues(alpha: 0.98),
      width: double.infinity,
      height: double.infinity,
      child: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 30),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedBuilder(
                  animation: _pulsateController,
                  builder: (context, child) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black,
                        border: Border.all(
                          color: themeColor,
                          width: 2.0 + (_pulsateController.value * 2.0),
                        ),
                        borderRadius: BorderRadius.circular(4),
                        boxShadow: [
                          BoxShadow(
                            color: themeColor.withValues(alpha: 0.6),
                            blurRadius: 15 * _pulsateController.value,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: child,
                    );
                  },
                  child: Text(
                    config['header'],
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: themeColor,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2,
                      fontSize: 14,
                    ),
                  ),
                ),
                const SizedBox(height: 50),
                Text(
                  config['description'],
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                    height: 1.6,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 80),
                GestureDetector(
                  onTap: () => manager.acceptJobQuest(),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    decoration: BoxDecoration(
                      color: Colors.black,
                      border: Border.all(color: themeColor, width: 2.5),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: themeColor.withValues(alpha: 0.4),
                          blurRadius: 20,
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        config['buttonText'],
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 4,
                          fontSize: 18,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildJobQuestSuccessOverlay(
    BuildContext context,
    PlayerDataManager manager,
  ) {
    return Container(
      color: Colors.black.withValues(alpha: 0.98),
      width: double.infinity,
      height: double.infinity,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Column(
              children: [
                Text(
                  'JOB CHANGE',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: const Color(0xFF9D00FF),
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    fontStyle: FontStyle.italic,
                    letterSpacing: 2,
                    shadows: [
                      Shadow(
                        color: const Color(0xFF9D00FF).withValues(alpha: 0.8),
                        blurRadius: 20,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'COMPLETE',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: const Color(0xFF9D00FF),
                    fontSize: 44,
                    fontWeight: FontWeight.w900,
                    fontStyle: FontStyle.italic,
                    letterSpacing: 4,
                    shadows: [
                      Shadow(
                        color: const Color(0xFF9D00FF).withValues(alpha: 0.8),
                        blurRadius: 30,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 40),
            const Text(
              "You have survived the trial.",
              style: TextStyle(color: Colors.white70, fontSize: 18),
            ),
            const SizedBox(height: 60),
            GestureDetector(
              onTap: () => manager.dismissJobQuestSuccess(),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 60,
                  vertical: 18,
                ),
                decoration: BoxDecoration(
                  color: Colors.black,
                  border: Border.all(color: const Color(0xFF9D00FF), width: 2),
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF9D00FF).withValues(alpha: 0.4),
                      blurRadius: 15,
                    ),
                  ],
                ),
                child: const Text(
                  "EVOLVE",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 3,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    final isActive = _selectedIndex == index;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _onItemTapped(index),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              if (isActive)
                Container(
                  width: 35,
                  height: 35,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF00D1FF).withValues(alpha: 0.7),
                        blurRadius: 25,
                        spreadRadius: 8,
                      ),
                    ],
                  ),
                ),
              Icon(
                icon,
                color: isActive ? const Color(0xFF00D1FF) : Colors.white24,
                size: 28,
                shadows: isActive
                    ? [Shadow(color: const Color(0xFF00D1FF), blurRadius: 15)]
                    : null,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              color: isActive ? Colors.white : Colors.white24,
              fontSize: 10,
              fontWeight: isActive ? FontWeight.w900 : FontWeight.bold,
              letterSpacing: 1.0,
            ),
          ),
        ],
      ),
    );
  }
}

// Placeholder Screens
class DungeonScreen extends StatelessWidget {
  const DungeonScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'System Alert: Dungeon Screen',
        style: TextStyle(
          color: Color(0xFF00D1FF),
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF00D1FF).withValues(alpha: 0.04)
      ..strokeWidth = 1;

    const spacing = 40.0;
    for (double i = 0; i < size.width; i += spacing) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), paint);
    }
    for (double i = 0; i < size.height; i += spacing) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
