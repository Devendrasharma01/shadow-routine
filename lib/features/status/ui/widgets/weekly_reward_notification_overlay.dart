import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/player_data_manager.dart';
import 'package:shadowroutine/features/status/logic/user_provider.dart';

class WeeklyRewardNotificationOverlay extends StatelessWidget {
  const WeeklyRewardNotificationOverlay({super.key});

  static void show(BuildContext context) {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.94),
      transitionDuration: const Duration(milliseconds: 500),
      pageBuilder: (context, anim1, anim2) {
        return const WeeklyRewardNotificationOverlay();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    const neonPurple = Color(0xFF9D00FF);
    const neonCyan = Color(0xFF00D1FF);
    const neonGold = Color(0xFFFFD700);
    const neonCrimson = Color(0xFFFF0033);

    final playerData = Provider.of<PlayerDataManager>(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // Background Glowing Lines (Simplified representation)
          Positioned.fill(
            child: CustomPaint(
              painter: GridPainter(neonPurple.withValues(alpha: 0.1)),
            ),
          ),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Header Box
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(color: neonGold, width: 1.5),
                      borderRadius: BorderRadius.circular(4),
                      boxShadow: [
                        BoxShadow(
                          color: neonGold.withValues(alpha: 0.2),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        "[ WEEKLY PERFORMANCE EVALUATION ]",
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.visible,
                        style: TextStyle(
                          color: neonGold,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.1,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                  // Main Title
                  const Text(
                    '[ RARE STREAK BONUS UNLOCKED ]',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      fontStyle: FontStyle.italic,
                      color: Colors.white,
                      shadows: [
                        Shadow(color: neonCyan, blurRadius: 20),
                        Shadow(color: neonPurple, blurRadius: 40),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'For maintaining 3+ days of continuous high-intensity training, the System grants you an absolute reward.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 40),
                  // Central Reward Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(25),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0D0D0D),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(
                        color: neonPurple.withValues(alpha: 0.5),
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: neonPurple.withValues(alpha: 0.3),
                          blurRadius: 30,
                          spreadRadius: -10,
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.auto_awesome,
                          color: neonCyan,
                          size: 60,
                        ),
                        const SizedBox(height: 20),
                        _buildRewardItem(
                          '+${(playerData.level * 50).clamp(0, 1500)} XP BOOST',
                          neonCyan,
                        ),
                        const SizedBox(height: 10),
                        _buildRewardItem('+50 MONARCH COINS', neonGold),
                      ],
                    ),
                  ),
                  const SizedBox(height: 60),
                  // Action Button
                  GestureDetector(
                    onTap: () {
                      final playerData = Provider.of<PlayerDataManager>(
                        context,
                        listen: false,
                      );
                      final userProvider = Provider.of<UserProvider>(
                        context,
                        listen: false,
                      );

                      // Claim Rewards while preserving streak history analytics
                      if (userProvider.isRewardReadyToClaim) {
                        final int dynamicXp = (playerData.level * 50).clamp(
                          0,
                          1500,
                        );
                        playerData.claimQuestRewards(dynamicXp, 50);
                        userProvider.claimRollingReward();
                      }

                      Navigator.of(context).pop();
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2A004F),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: neonCrimson, width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: neonCrimson.withValues(alpha: 0.4),
                            blurRadius: 15,
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: const Text(
                        "CLAIM OVERWHELMING POWER",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRewardItem(String text, Color color) {
    return Text(
      text,
      style: TextStyle(
        color: color,
        fontSize: 18,
        fontWeight: FontWeight.w900,
        letterSpacing: 1.5,
        shadows: [Shadow(color: color, blurRadius: 10)],
      ),
    );
  }
}

class GridPainter extends CustomPainter {
  final Color color;
  GridPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    for (double i = 0; i < size.width; i += 40) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), paint);
    }
    for (double i = 0; i < size.height; i += 40) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
