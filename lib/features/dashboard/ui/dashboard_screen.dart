import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import '../../../core/providers/player_data_manager.dart';
import '../logic/dashboard_controller.dart';
import '../data/dashboard_repository.dart';
import '../../settings/logic/settings_provider.dart';
import '../../../core/widgets/system_overlay.dart';
import '../../../core/widgets/rank_badge.dart';
import '../../../core/widgets/recovery_dialog.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final DashboardController _controller = DashboardController();
  final DashboardRepository _repository = DashboardRepository();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          _DashboardContent(controller: _controller, repository: _repository),
          const _DashboardOverlays(),
        ],
      ),
    );
  }
}

class _DashboardContent extends StatelessWidget {
  final DashboardController controller;
  final DashboardRepository repository;

  const _DashboardContent({required this.controller, required this.repository});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _DashboardHeader(controller: controller),
            const SizedBox(height: 25),
            _ProfileCard(controller: controller, repository: repository),
            const SizedBox(height: 35),
            const _ProgressSection(),
            const SizedBox(height: 35),
            const _StatPointsCard(),
            const SizedBox(height: 35),
            const Text(
              'ATTRIBUTES',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                letterSpacing: 2.0,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 15),
            const _AttributesGrid(),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  final DashboardController controller;

  const _DashboardHeader({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Selector<SettingsProvider, bool>(
              selector: (_, settings) => settings.debugMode,
              builder: (context, debugMode, child) {
                return GestureDetector(
                  onLongPress: debugMode
                      ? () => context.read<PlayerDataManager>().debugExhaustHp()
                      : null,
                  onDoubleTap: debugMode
                      ? () => context.read<PlayerDataManager>().debugLevelUp()
                      : null,
                  child: child,
                );
              },
              child: ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [Color(0xFFB44BFF), Color(0xFF00D1FF)],
                ).createShader(bounds),
                child: const Text(
                  'STATUS',
                  style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.w900,
                    fontStyle: FontStyle.italic,
                    color: Colors.white,
                    letterSpacing: 2,
                  ),
                ),
              ),
            ),
            const Text(
              'PLAYER INFORMATION',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 11,
                letterSpacing: 1.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        IconButton(
          onPressed: () => controller.navigateToSettings(context),
          icon: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1F1F),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.white10),
            ),
            child: const Icon(Icons.settings, color: Colors.grey, size: 22),
          ),
        ),
      ],
    );
  }
}

class _ProfileCard extends StatelessWidget {
  final DashboardController controller;
  final DashboardRepository repository;

  const _ProfileCard({required this.controller, required this.repository});

  @override
  Widget build(BuildContext context) {
    return Consumer<PlayerDataManager>(
      builder: (context, playerData, child) {
        final isNationalLevel = playerData.level >= 126;
        final isHighRank = playerData.level >= 81;
        final job = playerData.job.toUpperCase();
        final Color jobColor = playerData.jobColor;

        final neonGlowStyle = TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w900,
          color: isNationalLevel
              ? const Color(0xFFFFD700)
              : const Color(0xFF00D1FF),
          letterSpacing: 0.5,
          shadows: [
            Shadow(
              color:
                  (isNationalLevel
                          ? const Color(0xFFFFD700)
                          : const Color(0xFF00D1FF))
                      .withValues(alpha: 0.8),
              blurRadius: 12,
            ),
          ],
        );

        return GestureDetector(
          onTap: () => controller.navigateToProfile(context),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF121818),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: (isNationalLevel ? const Color(0xFFFFD700) : jobColor)
                    .withValues(alpha: 0.3),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: (isNationalLevel ? const Color(0xFFFFD700) : jobColor)
                      .withValues(alpha: 0.1),
                  blurRadius: 20,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    _Avatar(playerData: playerData),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              playerData.name.toUpperCase(),
                              style: neonGlowStyle,
                            ),
                          ),
                          const SizedBox(height: 4),
                          if (isHighRank) ...[
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Row(
                                children: [
                                  Text(
                                    'TITLE: ',
                                    style: neonGlowStyle.copyWith(fontSize: 13),
                                  ),
                                  Text(
                                    playerData.title.toUpperCase(),
                                    style: neonGlowStyle.copyWith(fontSize: 13),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 6),
                            RankBadge(rank: playerData.rank),
                          ] else ...[
                            Row(
                              children: [
                                Expanded(
                                  child: Row(
                                    children: [
                                      Text(
                                        'TITLE: ',
                                        style: neonGlowStyle.copyWith(
                                          fontSize: 13,
                                        ),
                                      ),
                                      Expanded(
                                        child: Text(
                                          playerData.title.toUpperCase(),
                                          style: neonGlowStyle.copyWith(
                                            fontSize: 13,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                RankBadge(rank: playerData.rank),
                              ],
                            ),
                          ],
                          const SizedBox(height: 12),
                          _JobBadge(job: job, color: jobColor),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const _TierProgressBar(),
                if (playerData.isJobQuestActive) ...[
                  const SizedBox(height: 15),
                  const _QuestCountdownTimer(),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _TierProgressBar extends StatefulWidget {
  const _TierProgressBar();

  @override
  State<_TierProgressBar> createState() => _TierProgressBarState();
}

class _TierProgressBarState extends State<_TierProgressBar>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);
    _glowAnimation = Tween<double>(begin: 4.0, end: 12.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final manager = context.watch<PlayerDataManager>();
    final isQuestActive = manager.isJobQuestActive;
    final progress = manager.tierProgress;
    final tierName = manager.tierName;
    final color = isQuestActive ? const Color(0xFFFF0000) : manager.jobColor;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "PROGRESS [$tierName]",
              style: TextStyle(
                color: color.withValues(alpha: 0.8),
                fontSize: 10,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.5,
              ),
            ),
            Text(
              isQuestActive
                  ? 'EVOLUTION IN PROGRESS'
                  : "${(progress * 100).toInt()}%",
              style: TextStyle(
                color: color,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        AnimatedBuilder(
          animation: _glowAnimation,
          builder: (context, child) {
            return Container(
              height: 10,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(5),
                boxShadow: isQuestActive
                    ? [
                        BoxShadow(
                          color: const Color(0xFFFF0000).withValues(alpha: 0.4),
                          blurRadius: _glowAnimation.value,
                          spreadRadius: 1,
                        ),
                        BoxShadow(
                          color: const Color(0xFF9D00FF).withValues(alpha: 0.3),
                          blurRadius: _glowAnimation.value * 1.5,
                          spreadRadius: 2,
                        ),
                      ]
                    : null,
              ),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: progress.clamp(0.0, 1.0),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [color.withValues(alpha: 0.6), color],
                    ),
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _QuestCountdownTimer extends StatefulWidget {
  const _QuestCountdownTimer();

  @override
  State<_QuestCountdownTimer> createState() => _QuestCountdownTimerState();
}

class _QuestCountdownTimerState extends State<_QuestCountdownTimer> {
  Timer? _timer;
  String _timeRemaining = "";

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final manager = context.read<PlayerDataManager>();
      if (manager.isJobQuestActive && manager.jobQuestDeadline != null) {
        final duration = manager.jobQuestDeadline!.difference(DateTime.now());
        if (duration.isNegative) {
          setState(() => _timeRemaining = "00:00:00");
          _timer?.cancel();
        } else {
          String twoDigits(int n) => n.toString().padLeft(2, "0");
          final hours = twoDigits(duration.inHours);
          final minutes = twoDigits(duration.inMinutes.remainder(60));
          final seconds = twoDigits(duration.inSeconds.remainder(60));
          setState(() => _timeRemaining = "$hours:$minutes:$seconds");
        }
      } else {
        _timer?.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.timer, color: Color(0xFFFF0000), size: 14),
        const SizedBox(width: 8),
        const Text(
          "TIME REMAINING: ",
          style: TextStyle(
            color: Colors.white54,
            fontSize: 10,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
        Text(
          _timeRemaining,
          style: const TextStyle(
            color: Color(0xFFFF0000),
            fontSize: 14,
            fontWeight: FontWeight.w900,
            fontFamily: 'Courier', // System/Digital feel
            letterSpacing: 2,
          ),
        ),
      ],
    );
  }
}

class _JobBadge extends StatelessWidget {
  final String job;
  final Color color;

  const _JobBadge({required this.job, required this.color});

  @override
  Widget build(BuildContext context) {
    // Shadow Purple glowing background for NECROMANCER+
    final isNecromancerOrHigher =
        job == 'NECROMANCER' ||
        job == 'SHADOW LORD' ||
        job == 'SHADOW MONARCH' ||
        job == 'THE MONARCH OF SHADOWS';

    return CustomPaint(
      painter: _JobBadgePainter(color: color, isGlowing: isNecromancerOrHigher),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            'JOB: ${job.toUpperCase()}',
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w900,
              fontSize: 12,
              letterSpacing: 2.0,
              shadows: [
                Shadow(color: color.withValues(alpha: 0.8), blurRadius: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _JobBadgePainter extends CustomPainter {
  final Color color;
  final bool isGlowing;
  _JobBadgePainter({required this.color, this.isGlowing = false});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final glowPaint = Paint()
      ..color = color.withValues(alpha: 0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

    if (isGlowing) {
      final backgroundPaint = Paint()
        ..color = const Color(0xFF9D00FF).withValues(alpha: 0.1)
        ..style = PaintingStyle.fill;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, 0, size.width, size.height),
          const Radius.circular(4),
        ),
        backgroundPaint,
      );
    }

    final path = Path();
    path.moveTo(20, 0);
    path.lineTo(0, 0);
    path.lineTo(0, size.height);
    path.lineTo(20, size.height);

    path.moveTo(size.width - 20, 0);
    path.lineTo(size.width, 0);
    path.lineTo(size.width, size.height);
    path.lineTo(size.width - 20, size.height);

    canvas.drawPath(path, glowPaint);
    canvas.drawPath(path, paint);

    final accentPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    canvas.drawLine(const Offset(0, 0), const Offset(0, 10), accentPaint);
    canvas.drawLine(const Offset(0, 0), const Offset(10, 0), accentPaint);

    canvas.drawLine(
      Offset(size.width, size.height),
      Offset(size.width, size.height - 10),
      accentPaint,
    );
    canvas.drawLine(
      Offset(size.width, size.height),
      Offset(size.width - 10, size.height),
      accentPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _Avatar extends StatelessWidget {
  final PlayerDataManager playerData;

  const _Avatar({required this.playerData});

  @override
  Widget build(BuildContext context) {
    final level = playerData.level;
    final isNational = level >= 126;
    final primaryColor = isNational
        ? const Color(0xFFFFD700)
        : const Color(0xFF00D1FF);
    final secondaryColor = isNational
        ? const Color(0xFFFFFFFF)
        : const Color(0xFFB44BFF);

    return Stack(
      children: [
        ClipPath(
          clipper: HexagonClipper(),
          child: Container(
            width: 86,
            height: 96,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [secondaryColor, primaryColor],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(2.5),
              child: ClipPath(
                clipper: HexagonClipper(),
                child: _buildAvatarImage(),
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 2,
          right: 2,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.black,
              border: Border.all(color: secondaryColor),
              borderRadius: BorderRadius.circular(2),
            ),
            child: Text(
              'LV. $level',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: secondaryColor,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAvatarImage() {
    if (playerData.profileImagePath != null) {
      return Image.file(
        File(playerData.profileImagePath!),
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) =>
            Container(color: Colors.black),
      );
    } else if (playerData.currentAvatarAsset != null) {
      return Image.asset(
        playerData.currentAvatarAsset!,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) =>
            Container(color: Colors.black),
      );
    } else {
      return Container(color: Colors.black);
    }
  }
}

class _ProgressSection extends StatelessWidget {
  const _ProgressSection();

  void _showRecoveryDialog(BuildContext context) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Recovery',
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, anim1, anim2) {
        return const RecoveryDialog();
      },
      transitionBuilder: (context, anim1, anim2, child) {
        return ScaleTransition(
          scale: anim1,
          child: FadeTransition(opacity: anim1, child: child),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PlayerDataManager>(
      builder: (context, manager, child) {
        return Column(
          children: [
            InkWell(
              onTap: () => _showRecoveryDialog(context),
              splashColor: Colors.transparent,
              highlightColor: Colors.transparent,
              child: _StatBar(
                label: 'HP',
                value: '${manager.hp.toInt()} / ${manager.maxHp.toInt()}',
                progress: manager.hp / manager.maxHp,
                color: const Color(0xFFFF4B6B),
                isGlowing: manager.isHpRecovering,
              ),
            ),
            const SizedBox(height: 20),
            _StatBar(
              label: 'MP',
              value: '${manager.mp.toInt()} / ${manager.maxMp.toInt()}',
              progress: (manager.mp / manager.maxMp).clamp(0.0, 1.0),
              color: const Color(0xFF00D1FF),
            ),
            const SizedBox(height: 20),
            _XPBar(currentXp: manager.currentXp, maxXp: manager.maxXp),
          ],
        );
      },
    );
  }
}

class _StatBar extends StatelessWidget {
  final String label;
  final String value;
  final double progress;
  final Color color;
  final bool isGlowing;

  const _StatBar({
    required this.label,
    required this.value,
    required this.progress,
    required this.color,
    this.isGlowing = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                color: isGlowing ? const Color(0xFF00FF94) : color,
                fontWeight: FontWeight.w900,
                fontSize: 15,
                letterSpacing: 1,
                shadows: isGlowing
                    ? [const Shadow(color: Color(0xFF00FF94), blurRadius: 10)]
                    : null,
              ),
            ),
            Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          height: 8,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(4),
            boxShadow: isGlowing
                ? [
                    BoxShadow(
                      color: const Color(0xFF00FF94).withValues(alpha: 0.6),
                      blurRadius: 15,
                      spreadRadius: 2,
                    ),
                  ]
                : null,
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: progress.clamp(0.0, 1.0),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 500),
              decoration: BoxDecoration(
                color: isGlowing ? const Color(0xFF00FF94) : color,
                borderRadius: BorderRadius.circular(4),
                boxShadow: [
                  BoxShadow(
                    color: (isGlowing ? const Color(0xFF00FF94) : color)
                        .withValues(alpha: 0.4),
                    blurRadius: 10,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _XPBar extends StatelessWidget {
  final double currentXp;
  final double maxXp;

  const _XPBar({required this.currentXp, required this.maxXp});

  @override
  Widget build(BuildContext context) {
    double progress = (currentXp / maxXp).clamp(0.0, 1.0);
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'XP',
              style: TextStyle(
                color: Color(0xFFB44BFF),
                fontWeight: FontWeight.bold,
                fontSize: 15,
                letterSpacing: 1,
              ),
            ),
            Text(
              '${currentXp.toInt()} / ${maxXp.toInt()}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: TweenAnimationBuilder<double>(
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeInOut,
            tween: Tween<double>(begin: 0, end: progress),
            builder: (context, value, child) => LinearProgressIndicator(
              value: value,
              backgroundColor: Colors.white.withValues(alpha: 0.05),
              valueColor: const AlwaysStoppedAnimation<Color>(
                Color(0xFFB44BFF),
              ),
              minHeight: 8,
            ),
          ),
        ),
      ],
    );
  }
}

class _StatPointsCard extends StatelessWidget {
  const _StatPointsCard();

  @override
  Widget build(BuildContext context) {
    return Consumer<PlayerDataManager>(
      builder: (context, manager, child) {
        return Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
              decoration: BoxDecoration(
                color: const Color(0xFF121818).withValues(alpha: 0.4),
                border: Border.all(
                  color: const Color(0xFF00D1FF).withValues(alpha: 0.3),
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'AVAILABLE STAT POINTS',
                    style: TextStyle(
                      color: Color(0xFF00D1FF),
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                    ),
                  ),
                  Text(
                    '${manager.availableStatPoints}',
                    style: TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFF00D1FF),
                      shadows: [
                        Shadow(
                          color: const Color(0xFF00D1FF).withValues(alpha: 0.8),
                          blurRadius: 15,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (manager.strengthAdded > 0 ||
                manager.vitalityAdded > 0 ||
                manager.agilityAdded > 0 ||
                manager.intelligenceAdded > 0) ...[
              const SizedBox(height: 15),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => manager.cancelStats(),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFF4B6B).withValues(alpha: 0.1),
                          border: Border.all(color: const Color(0xFFFF4B6B)),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Center(
                          child: Text(
                            'CANCEL',
                            style: TextStyle(
                              color: Color(0xFFFF4B6B),
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => manager.confirmStats(),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF00D1FF).withValues(alpha: 0.1),
                          border: Border.all(color: const Color(0xFF00D1FF)),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Center(
                          child: Text(
                            'SAVE CHANGES',
                            style: TextStyle(
                              color: Color(0xFF00D1FF),
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        );
      },
    );
  }
}

class _AttributesGrid extends StatelessWidget {
  const _AttributesGrid();

  @override
  Widget build(BuildContext context) {
    return Consumer<PlayerDataManager>(
      builder: (context, manager, child) {
        return GridView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 15,
            crossAxisSpacing: 15,
            childAspectRatio: 2.5,
          ),
          children: [
            _AttributeCard(
              label: 'STR',
              baseValue: manager.strength,
              addedValue: manager.strengthAdded,
              onTap: () => manager.increaseAttribute('STR'),
            ),
            _AttributeCard(
              label: 'VIT',
              baseValue: manager.vitality,
              addedValue: manager.vitalityAdded,
              onTap: () => manager.increaseAttribute('VIT'),
            ),
            _AttributeCard(
              label: 'AGI',
              baseValue: manager.agility,
              addedValue: manager.agilityAdded,
              onTap: () => manager.increaseAttribute('AGI'),
            ),
            _AttributeCard(
              label: 'INT',
              baseValue: manager.intelligence,
              addedValue: manager.intelligenceAdded,
              onTap: () => manager.increaseAttribute('INT'),
            ),
          ],
        );
      },
    );
  }
}

class _AttributeCard extends StatelessWidget {
  final String label;
  final int baseValue;
  final int addedValue;
  final VoidCallback onTap;

  const _AttributeCard({
    required this.label,
    required this.baseValue,
    required this.addedValue,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        decoration: BoxDecoration(
          color: const Color(0xFF121818),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                color: Colors.grey.withValues(alpha: 0.7),
                fontWeight: FontWeight.bold,
                fontSize: 14,
                letterSpacing: 1.2,
              ),
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  '${baseValue + addedValue}',
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
                if (addedValue > 0)
                  Padding(
                    padding: const EdgeInsets.only(left: 4.0),
                    child: TweenAnimationBuilder<double>(
                      duration: const Duration(milliseconds: 200),
                      tween: Tween(begin: 0.8, end: 1.0),
                      builder: (context, scale, child) {
                        return Transform.scale(
                          scale: scale,
                          child: Text(
                            '+$addedValue',
                            style: const TextStyle(
                              fontSize: 14,
                              color: Color(0xFF00FF94),
                              fontWeight: FontWeight.bold,
                              shadows: [
                                Shadow(color: Color(0xFF00FF94), blurRadius: 8),
                              ],
                            ),
                          ),
                        );
                      },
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

class _DashboardOverlays extends StatelessWidget {
  const _DashboardOverlays();

  @override
  Widget build(BuildContext context) {
    return Consumer<PlayerDataManager>(
      builder: (context, manager, child) {
        return Stack(
          children: [
            if (manager.isLowHp && !manager.isHpExhausted)
              const _CriticalVignette(),
            if (manager.isHpExhausted) _DeathOverlay(manager: manager),
            if (manager.showLevelUpOverlay) _LevelUpOverlay(manager: manager),
            if (manager.showRankUpOverlay)
              SystemOverlay(
                title: '[ SYSTEM NOTIFICATION ]',
                message: manager.rankDescription,
                buttonLabel: 'CONFIRM',
                accentColor: manager.level >= 126
                    ? const Color(0xFFFFD700)
                    : const Color(0xFF00D1FF),
                onConfirm: () => manager.dismissRankUp(),
              ),
            if (manager.showInsufficientPointsOverlay)
              SystemOverlay(
                title: '[ SYSTEM ALERT ]',
                message:
                    'Insufficient Stat Points. Gain more through Level Up to further evolve your attributes.',
                buttonLabel: 'CONFIRM',
                accentColor: const Color(0xFFFF4B4B),
                onConfirm: () => manager.dismissInsufficientPoints(),
              ),
            if (manager.showPointsExhaustedOverlay)
              SystemOverlay(
                title: '[ SYSTEM WARNING ]',
                message:
                    'All available Stat Points have been distributed. Save changes to finalize your evolution.',
                buttonLabel: 'UNDERSTOOD',
                accentColor: const Color(0xFFFFD700),
                onConfirm: () => manager.dismissPointsExhausted(),
              ),
          ],
        );
      },
    );
  }
}

class _CriticalVignette extends StatelessWidget {
  const _CriticalVignette();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            colors: [
              Colors.transparent,
              const Color(0xFFFF0000).withValues(alpha: 0.1),
              const Color(0xFFFF0000).withValues(alpha: 0.4),
            ],
            stops: const [0.6, 0.8, 1.0],
          ),
        ),
      ),
    );
  }
}

class _DeathOverlay extends StatelessWidget {
  final PlayerDataManager manager;

  const _DeathOverlay({required this.manager});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withValues(alpha: 0.95),
      width: double.infinity,
      height: double.infinity,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TweenAnimationBuilder<double>(
              duration: const Duration(milliseconds: 200),
              tween: Tween(begin: 0, end: 1),
              builder: (context, value, child) {
                return Transform.translate(
                  offset: Offset(value * 2, 0),
                  child: const Text(
                    "WARNING",
                    style: TextStyle(
                      color: Color(0xFFFF0000),
                      fontSize: 24,
                      letterSpacing: 8,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
            const Text(
              "HP EXHAUSTED",
              style: TextStyle(
                color: Color(0xFFFF0000),
                fontSize: 40,
                fontWeight: FontWeight.w900,
                fontStyle: FontStyle.italic,
                shadows: [Shadow(color: Color(0xFFFF0000), blurRadius: 20)],
              ),
            ),
            const SizedBox(height: 40),
            GestureDetector(
              onTap: () => manager.restoreHp(manager.maxHp),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 40,
                  vertical: 15,
                ),
                decoration: BoxDecoration(
                  color: Colors.black,
                  border: Border.all(color: const Color(0xFFFF0000), width: 2),
                  borderRadius: BorderRadius.circular(4),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFF0000).withValues(alpha: 0.3),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: const Text(
                  "RESTORE STATUS",
                  style: TextStyle(
                    color: Color(0xFFFF0000),
                    fontWeight: FontWeight.bold,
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
}

class _LevelUpOverlay extends StatelessWidget {
  final PlayerDataManager manager;

  const _LevelUpOverlay({required this.manager});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withValues(alpha: 0.85),
      width: double.infinity,
      height: double.infinity,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            "SYSTEM ALERT",
            style: TextStyle(
              color: Color(0xFF00D1FF),
              letterSpacing: 4,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          ShaderMask(
            shaderCallback: (bounds) => const LinearGradient(
              colors: [Color(0xFFB44BFF), Color(0xFF00D1FF)],
            ).createShader(bounds),
            child: const Text(
              'LEVEL UP',
              style: TextStyle(
                fontSize: 60,
                fontWeight: FontWeight.w900,
                fontStyle: FontStyle.italic,
                color: Colors.white,
              ),
            ),
          ),
          Text(
            "LV. ${manager.level - 1}  →  LV. ${manager.level}",
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 40),
          GestureDetector(
            onTap: () => manager.dismissLevelUp(),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
              decoration: BoxDecoration(
                color: Colors.black,
                border: Border.all(color: const Color(0xFF00D1FF), width: 1.5),
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF00D1FF).withValues(alpha: 0.3),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: const Text(
                "CONFIRM",
                style: TextStyle(
                  color: Color(0xFF00D1FF),
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class HexagonClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.moveTo(size.width * 0.25, 0);
    path.lineTo(size.width * 0.75, 0);
    path.lineTo(size.width, size.height * 0.5);
    path.lineTo(size.width * 0.75, size.height);
    path.lineTo(size.width * 0.25, size.height);
    path.lineTo(0, size.height * 0.5);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
