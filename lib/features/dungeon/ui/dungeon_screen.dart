import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:math';
import 'dart:ui';
import 'package:flutter/services.dart';
import '../../status/logic/user_provider.dart';
import '../../status/logic/stats_provider.dart';
import '../../quests/logic/quest_timer_provider.dart';
import '../../habits/ui/habit_creation_screen.dart';
import '../../quests/ui/universal_workout_screen.dart';
import '../../../data/models/habit_model.dart';
import '../../../data/models/gym_gate_model.dart';
import '../../../core/services/gym_split_service.dart';
import '../../../core/providers/player_data_manager.dart';

class DungeonScreen extends StatefulWidget {
  const DungeonScreen({super.key});

  @override
  State<DungeonScreen> createState() => _DungeonScreenState();
}

class _DungeonScreenState extends State<DungeonScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _particleController;

  @override
  void initState() {
    super.initState();
    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();
  }

  @override
  void dispose() {
    _particleController.dispose();
    super.dispose();
  }

  void _showHabitAssignmentOverlay(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const HabitCreationScreen(),
    );
  }

  void _showDungeonWarningDialog(
    BuildContext context,
    GymGateModel gate,
    WorkoutSplit split,
  ) {
    HapticFeedback.vibrate();
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.95),
      transitionDuration: const Duration(milliseconds: 500),
      pageBuilder: (context, anim1, anim2) {
        return _DungeonBarrierOverlay(
          onAccept: () {
            Navigator.pop(context);
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => UniversalWorkoutScreen(
                  dayIndex: DateTime.now().weekday,
                  routineType: gate.id == 'rank_e'
                      ? 'BLUE_GATE'
                      : gate.id == 'rank_c'
                      ? 'DARK_GATE'
                      : 'RED_GATE',
                ),
              ),
            );
          },
          onReject: () => Navigator.pop(context),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF020505),
      body: Stack(
        children: [
          _buildBackgroundParticles(),
          _buildAtmosphericGlow(),
          SafeArea(
            child:
                Consumer4<
                  UserProvider,
                  StatsProvider,
                  PlayerDataManager,
                  QuestTimerProvider
                >(
                  builder:
                      (
                        context,
                        userProvider,
                        statsProvider,
                        playerData,
                        questTimer,
                        child,
                      ) {
                        return CustomScrollView(
                          physics: const BouncingScrollPhysics(),
                          slivers: [
                            // TOP HEADER
                            SliverToBoxAdapter(
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  20,
                                  20,
                                  20,
                                  10,
                                ),
                                child: _buildRedesignedHeader(),
                              ),
                            ),

                            // PLAYER PROGRESS PANEL
                            SliverToBoxAdapter(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 10,
                                ),
                                child: _buildPlayerProgressPanel(
                                  playerData,
                                  userProvider,
                                  questTimer,
                                ),
                              ),
                            ),

                            // DAILY PASSIVE HABITS Section
                            SliverToBoxAdapter(
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  20,
                                  30,
                                  20,
                                  15,
                                ),
                                child: _buildSectionTitle(
                                  'DAILY PASSIVE HABITS',
                                ),
                              ),
                            ),

                            _buildHabitMatrixSection(
                              userProvider,
                              statsProvider,
                            ),

                            // ACTIVE GYM GATES Section
                            SliverToBoxAdapter(
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  20,
                                  30,
                                  20,
                                  15,
                                ),
                                child: _buildSectionTitle('ACTIVE GYM GATES'),
                              ),
                            ),

                            _buildGymGatesList(
                              userProvider,
                              playerData,
                              questTimer,
                              (gate, split) => _showDungeonWarningDialog(
                                context,
                                gate,
                                split,
                              ),
                            ),

                            const SliverToBoxAdapter(
                              child: SizedBox(height: 120),
                            ),
                          ],
                        );
                      },
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackgroundParticles() {
    return AnimatedBuilder(
      animation: _particleController,
      builder: (context, child) {
        return CustomPaint(
          painter: _ParticlePainter(_particleController.value),
          child: Container(),
        );
      },
    );
  }

  Widget _buildAtmosphericGlow() {
    return Positioned(
      top: -100,
      right: -100,
      child: Container(
        width: 300,
        height: 300,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFF00D1FF).withValues(alpha: 0.05),
        ),
      ),
    );
  }

  Widget _buildRedesignedHeader() {
    return Column(
      children: [
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [Color(0xFF00D1FF), Color(0xFF0066FF)],
          ).createShader(bounds),
          child: const Text(
            'ACTIVE GYM GATES',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w900,
              fontStyle: FontStyle.italic,
              color: Colors.white,
              letterSpacing: 2,
              shadows: [
                Shadow(color: Color(0xFF00D1FF), blurRadius: 15),
                Shadow(color: Color(0xFFB44BFF), blurRadius: 10),
              ],
            ),
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'SYSTEM ASSIGNED TRAINING GATES',
          style: TextStyle(
            color: Colors.white38,
            fontSize: 10,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
      ],
    );
  }

  Widget _buildPlayerProgressPanel(
    PlayerDataManager playerData,
    UserProvider userProvider,
    QuestTimerProvider questTimer,
  ) {
    final int habitTotal = userProvider.activeDailyHabits.length;
    final int habitCompleted = userProvider.activeDailyHabits
        .where((h) => userProvider.isHabitCompletedToday(h.id))
        .length;

    final int questTotal = userProvider.dailyQuests.length;
    final int questCompleted = questTimer.completedQuestsCount;

    final int totalTasks = habitTotal + questTotal;
    final int completedTasks = habitCompleted + questCompleted;
    final double completionPercent = totalTasks > 0
        ? (completedTasks / totalTasks)
        : 0.0;

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: const Color(0xFF00D1FF).withValues(alpha: 0.2),
              width: 1.5,
            ),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFF00D1FF),
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF00D1FF).withValues(alpha: 0.3),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            'LVL',
                            style: TextStyle(
                              color: Colors.white54,
                              fontSize: 8,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            playerData.level.toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              playerData.rank.toUpperCase(),
                              style: const TextStyle(
                                color: Color(0xFF00D1FF),
                                fontWeight: FontWeight.w900,
                                fontSize: 16,
                                letterSpacing: 1,
                              ),
                            ),
                            Text(
                              '${(completionPercent * 100).toInt()}% DAILY COMPLETE',
                              style: const TextStyle(
                                color: Color(0xFF00FF94),
                                fontWeight: FontWeight.bold,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: playerData.maxXp > 0
                                ? (playerData.currentXp / playerData.maxXp)
                                : 0.0,
                            backgroundColor: Colors.white.withValues(
                              alpha: 0.1,
                            ),
                            color: const Color(0xFF00D1FF),
                            minHeight: 8,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'XP: ${playerData.currentXp.toInt()} / ${playerData.maxXp.toInt()}',
                              style: const TextStyle(
                                color: Colors.white38,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Text(
                              'HUNTER RANK',
                              style: TextStyle(
                                color: Colors.white10,
                                fontSize: 8,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 16,
          decoration: BoxDecoration(
            color: const Color(0xFF00D1FF),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF00D1FF).withValues(alpha: 0.5),
                blurRadius: 8,
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w900,
            letterSpacing: 2,
          ),
        ),
      ],
    );
  }

  Widget _buildHabitMatrixSection(
    UserProvider userProvider,
    StatsProvider statsProvider,
  ) {
    final activeDailyHabits = userProvider.activeDailyHabits;
    final int totalSlots = max(4, activeDailyHabits.length * 2);
    final int totalPages = (totalSlots / 4).ceil();

    return SliverToBoxAdapter(
      child: Container(
        height: 380,
        margin: const EdgeInsets.symmetric(vertical: 20),
        child: PageView.builder(
          scrollDirection: Axis.horizontal,
          physics: const PageScrollPhysics(),
          itemCount: totalPages,
          itemBuilder: (context, pageIndex) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: GridView.count(
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 1.0,
                children: List.generate(4, (gridIndex) {
                  final int globalIndex = (pageIndex * 4) + gridIndex;

                  if (globalIndex >= totalSlots) {
                    return const SizedBox.shrink();
                  }

                  if (globalIndex == 0) {
                    return _buildFixedCreateHabitCard(context);
                  } else if (globalIndex >= 1 &&
                      globalIndex <= activeDailyHabits.length) {
                    final habitData = activeDailyHabits[globalIndex - 1];
                    final isCompleted = userProvider.isHabitCompletedToday(
                      habitData.id,
                    );
                    return _HabitMatrixCard(
                      habit: habitData,
                      isCompleted: isCompleted,
                      userProvider: userProvider,
                      statsProvider: statsProvider,
                    );
                  } else {
                    return _buildSealedMatrixSlot();
                  }
                }),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSealedMatrixSlot() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0A1212),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.05),
          width: 1.5,
        ),
      ),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.lock_outline, color: Colors.white10, size: 32),
          SizedBox(height: 12),
          Text(
            'SEALED MATRIX SLOT',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white10,
              fontSize: 8,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFixedCreateHabitCard(BuildContext context) {
    return GestureDetector(
      onTap: () => _showHabitAssignmentOverlay(context),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: const Color(0xFF00D1FF).withValues(alpha: 0.3),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF00D1FF).withValues(alpha: 0.05),
              blurRadius: 10,
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFF00D1FF), width: 1),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF00D1FF).withValues(alpha: 0.2),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: const Icon(Icons.add, color: Color(0xFF00D1FF), size: 32),
            ),
            const SizedBox(height: 15),
            const Text(
              'CREATE HABIT',
              style: TextStyle(
                color: Color(0xFF00D1FF),
                fontSize: 11,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGymGatesList(
    UserProvider userProvider,
    PlayerDataManager playerData,
    QuestTimerProvider questTimer,
    Function(GymGateModel, WorkoutSplit) onEnter,
  ) {
    final List<GymGateModel> gates = [
      GymGateModel(
        id: 'rank_e',
        rank: 'E',
        title: 'BLUE GATE',
        description: 'BASIC PHYSICAL CONDITIONING PROTOCOL',
        reward: 'XP & RECOVERY',
        color: const Color(0xFF00D1FF),
      ),
      GymGateModel(
        id: 'rank_c',
        rank: 'C',
        title: 'VIOLET GATE',
        description: 'ADVANCED STRENGTH PROTOCOL',
        reward: 'HIGH XP & STATS',
        color: const Color(0xFFB44BFF),
      ),
      GymGateModel(
        id: 'rank_b',
        rank: 'B',
        title: 'RED GATE',
        description: 'ELITE COMBAT CONDITIONING',
        reward: 'MASSIVE XP',
        color: const Color(0xFFFF4B6B),
      ),
    ];

    final WorkoutSplit currentSplit = GymSplitService().getCurrentSplit();

    return SliverList(
      delegate: SliverChildBuilderDelegate((context, index) {
        final gate = gates[index];
        final bool isCompleted = questTimer.completedQuestsCount > index;
        final bool isRankLocked = playerData.level < (index * 20);

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: _GymGateCard(
            gate: gate,
            difficulty: 'NORMAL',
            stats: {'XP': (index + 1) * 100},
            exerciseCount: 5,
            isRestDay: currentSplit == WorkoutSplit.rest,
            split: currentSplit,
            isRankLocked: isRankLocked,
            isCompleted: isCompleted,
            onEnter: () => onEnter(gate, currentSplit),
          ),
        );
      }, childCount: gates.length),
    );
  }
}

class _DungeonBarrierOverlay extends StatefulWidget {
  final VoidCallback onAccept;
  final VoidCallback onReject;

  const _DungeonBarrierOverlay({
    required this.onAccept,
    required this.onReject,
  });

  @override
  State<_DungeonBarrierOverlay> createState() => _DungeonBarrierOverlayState();
}

class _DungeonBarrierOverlayState extends State<_DungeonBarrierOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _blinkController;

  @override
  void initState() {
    super.initState();
    _blinkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _blinkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const crimson = Color(0xFFFF0033);
    const neonCyan = Color(0xFF00D1FF);

    return Material(
      color: Colors.transparent,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Blinking Header
              FadeTransition(
                opacity: _blinkController,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: crimson, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: crimson.withValues(alpha: 0.3),
                        blurRadius: 15,
                      ),
                    ],
                  ),
                  child: const Text(
                    '[ WARNING: SYSTEM DIMENSION BARRIER ]',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: crimson,
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 50),

              // Decree Block
              Container(
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.8),
                  border: Border.all(
                    color: neonCyan.withValues(alpha: 0.5),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: neonCyan.withValues(alpha: 0.1),
                      blurRadius: 20,
                    ),
                  ],
                ),
                child: const Text(
                  "A MAGICAL BARRIER HAS SEALED THE EXITS. YOU CANNOT EXIT OR RETURN TO THE MAIN SCREEN UNTIL ALL REGISTERED DIRECTIVES ARE COMPLETELY CLEARED. DISOBEYING WILL RESULT IN THE ATTRIBUTE PENALTY.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: neonCyan,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Courier',
                    height: 1.6,
                    letterSpacing: 1.0,
                  ),
                ),
              ),
              const SizedBox(height: 60),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: widget.onReject,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.white24),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Center(
                          child: Text(
                            '[ REJECT ]',
                            style: TextStyle(
                              color: Colors.white38,
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 2,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: GestureDetector(
                      onTap: widget.onAccept,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          color: Colors.black,
                          border: Border.all(color: neonCyan, width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: neonCyan.withValues(alpha: 0.3),
                              blurRadius: 15,
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Text(
                            '[ ENTER GATE & ACCEPT RISK ]',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: neonCyan,
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GymGateCard extends StatefulWidget {
  final GymGateModel gate;
  final String difficulty;
  final Map<String, int> stats;
  final int exerciseCount;
  final bool isRestDay;
  final WorkoutSplit split;
  final bool isRankLocked;
  final bool isCompleted;
  final VoidCallback onEnter;

  const _GymGateCard({
    required this.gate,
    required this.difficulty,
    required this.stats,
    required this.exerciseCount,
    required this.isRestDay,
    required this.split,
    required this.isRankLocked,
    required this.isCompleted,
    required this.onEnter,
  });

  @override
  State<_GymGateCard> createState() => _GymGateCardState();
}

class _GymGateCardState extends State<_GymGateCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _enterController;

  @override
  void initState() {
    super.initState();
    _enterController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _enterController.dispose();
    super.dispose();
  }

  void _showAccessDenied(BuildContext context) {
    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        content: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF100000).withValues(alpha: 0.95),
            border: Border.all(color: Colors.redAccent, width: 2),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.redAccent.withValues(alpha: 0.2),
                blurRadius: 15,
              ),
            ],
          ),
          child: const Row(
            children: [
              Icon(Icons.error_outline, color: Colors.redAccent),
              SizedBox(width: 15),
              Expanded(
                child: Text(
                  '❌ [ ACCESS DENIED: COMPLETE PREVIOUS GATE TO UNLOCK ]',
                  style: TextStyle(
                    color: Colors.redAccent,
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
        ),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final gate = widget.gate;
    final bool isLocked = widget.isRankLocked;
    final bool isCompleted = widget.isCompleted;
    final Color accentColor = isLocked
        ? Colors.white24
        : isCompleted
        ? const Color(0xFF00FF94)
        : gate.color;

    return GestureDetector(
      onTap: () {
        if (isLocked) {
          _showAccessDenied(context);
          return;
        }
        widget.onEnter();
      },
      child: AnimatedBuilder(
        animation: _enterController,
        builder: (context, child) {
          return Container(
            decoration: BoxDecoration(
              color: const Color(0xFF121818).withValues(alpha: 0.8),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isCompleted
                    ? const Color(0xFF00FF94).withValues(alpha: 0.5)
                    : isLocked
                    ? Colors.white10
                    : accentColor.withValues(
                        alpha: 0.3 + (_enterController.value * 0.4),
                      ),
                width: 2,
              ),
              boxShadow: [
                if (!isLocked && !isCompleted)
                  BoxShadow(
                    color: accentColor.withValues(
                      alpha: 0.1 + (_enterController.value * 0.2),
                    ),
                    blurRadius: 15,
                    spreadRadius: 2,
                  ),
                if (isCompleted)
                  const BoxShadow(
                    color: Color(0xFF00FF94),
                    blurRadius: 10,
                    spreadRadius: -2,
                  ),
              ],
            ),
            child: child,
          );
        },
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Gate Icon
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: accentColor.withValues(alpha: 0.5),
                            width: 1.5,
                          ),
                          boxShadow: [
                            if (!isLocked)
                              BoxShadow(
                                color: accentColor.withValues(alpha: 0.3),
                                blurRadius: 10,
                              ),
                          ],
                        ),
                        child: Icon(
                          isLocked ? Icons.lock_outline : Icons.blur_circular,
                          color: accentColor,
                          size: 24,
                        ),
                      ),
                      // Difficulty Badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: accentColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: accentColor.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Text(
                          widget.difficulty.toUpperCase(),
                          style: TextStyle(
                            color: accentColor,
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),
                  // Gate Name
                  Text(
                    gate.title.toUpperCase(),
                    style: TextStyle(
                      color: isLocked ? Colors.white24 : Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      fontStyle: FontStyle.italic,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 5),
                  // Workout Details
                  Text(
                    isLocked
                        ? "COMPLETE PREVIOUS GATE TO UNLOCK"
                        : gate.description,
                    style: TextStyle(
                      color: isLocked ? Colors.white10 : Colors.white54,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (!isLocked) ...[
                    const SizedBox(height: 20),
                    // Rewards: Only show XP
                    Row(
                      children: widget.stats.entries
                          .where((e) => e.key == 'XP')
                          .map((e) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 15),
                              child: Text(
                                '+${e.value} ${e.key}',
                                style: const TextStyle(
                                  color: Color(0xFF00FF94),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            );
                          })
                          .toList(),
                    ),
                    const SizedBox(height: 20),
                    // Progress Indicator
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          isCompleted
                              ? 'CLEARED'
                              : '0 / ${widget.exerciseCount} EXERCISES COMPLETED',
                          style: TextStyle(
                            color: isCompleted
                                ? const Color(0xFF00FF94)
                                : Colors.white38,
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        if (isCompleted)
                          const Icon(
                            Icons.check_circle,
                            color: Color(0xFF00FF94),
                            size: 18,
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    // Primary Action Button
                    if (!isCompleted)
                      _buildEnterButton(accentColor)
                    else
                      _buildCompletedButton(),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEnterButton(Color color) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color, width: 2),
        boxShadow: [
          BoxShadow(color: color.withValues(alpha: 0.2), blurRadius: 10),
        ],
      ),
      child: Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'ENTER GATE',
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w900,
                fontSize: 14,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(width: 10),
            Icon(Icons.double_arrow, color: color, size: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildCompletedButton() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF00FF94).withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF00FF94).withValues(alpha: 0.3),
          width: 2,
        ),
      ),
      child: const Center(
        child: Text(
          'PROTOCOL EXECUTED',
          style: TextStyle(
            color: Color(0xFF00FF94),
            fontWeight: FontWeight.w900,
            fontSize: 12,
            letterSpacing: 1.5,
          ),
        ),
      ),
    );
  }
}

class _ParticlePainter extends CustomPainter {
  final double progress;
  _ParticlePainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF00D1FF).withValues(alpha: 0.1)
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2;

    final random = Random(42);
    for (int i = 0; i < 30; i++) {
      final x = random.nextDouble() * size.width;
      final yOffset =
          (random.nextDouble() * size.height + (progress * 100)) % size.height;
      final radius = random.nextDouble() * 2 + 1;
      canvas.drawCircle(Offset(x, yOffset), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class _HabitMatrixCard extends StatefulWidget {
  final HabitModel habit;
  final bool isCompleted;
  final UserProvider userProvider;
  final StatsProvider statsProvider;

  const _HabitMatrixCard({
    required this.habit,
    required this.isCompleted,
    required this.userProvider,
    required this.statsProvider,
  });

  @override
  State<_HabitMatrixCard> createState() => _HabitMatrixCardState();
}

class _HabitMatrixCardState extends State<_HabitMatrixCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _castController;
  bool _isCasting = false;

  @override
  void initState() {
    super.initState();
    _castController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _castController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _onCastComplete();
      }
    });
  }

  @override
  void dispose() {
    _castController.dispose();
    super.dispose();
  }

  void _onCastComplete() {
    final habit = widget.habit;
    final bool isWaterHabit =
        habit.name.toLowerCase().contains('water') || habit.isIntervalHabit;

    if (isWaterHabit) {
      HapticFeedback.mediumImpact();
      widget.userProvider.incrementWaterIntake(habit.id);
    } else {
      HapticFeedback.heavyImpact();
      widget.userProvider.toggleHabitCompletion(habit.id, widget.statsProvider);
    }

    if (mounted) {
      setState(() {
        _isCasting = false;
      });
    }
    _castController.reset();
  }

  @override
  Widget build(BuildContext context) {
    final bool isCompleted = widget.isCompleted;
    final habit = widget.habit;
    final bool isWaterHabit =
        habit.name.toLowerCase().contains('water') || habit.isIntervalHabit;

    return GestureDetector(
      onTap: () {
        if (!isCompleted) {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (context) => _EditHabitSheet(
              habit: habit,
              userProvider: widget.userProvider,
            ),
          );
        }
      },
      onLongPressStart: (_) {
        if (!isCompleted) {
          setState(() => _isCasting = true);
          _castController.forward();
          HapticFeedback.selectionClick();
        }
      },
      onLongPressEnd: (_) {
        if (!isCompleted) {
          setState(() => _isCasting = false);
          _castController.reverse();
        }
      },
      onLongPressCancel: () {
        if (!isCompleted) {
          setState(() => _isCasting = false);
          _castController.reverse();
        }
      },
      child: Opacity(
        opacity: isCompleted ? 0.6 : 1.0,
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF121818),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isCompleted
                  ? const Color(0xFF00FF94).withValues(alpha: 0.3)
                  : habit.glowColor.withValues(alpha: 0.4),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: (isCompleted ? const Color(0xFF00FF94) : habit.glowColor)
                    .withValues(alpha: 0.05),
                blurRadius: 10,
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Casting Progress Ring
              if (_isCasting)
                Positioned.fill(
                  child: AnimatedBuilder(
                    animation: _castController,
                    builder: (context, child) {
                      return CustomPaint(
                        painter: _CastPainter(
                          progress: _castController.value,
                          color: const Color(0xFF00D1FF),
                        ),
                      );
                    },
                  ),
                ),

              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    habit.icon,
                    color: isCompleted
                        ? const Color(0xFF00FF94)
                        : habit.glowColor,
                    size: 32,
                  ),
                  const SizedBox(height: 6),
                  FittedBox(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: Text(
                        habit.name.toUpperCase(),
                        style: TextStyle(
                          color: isCompleted
                              ? const Color(0xFF00FF94)
                              : habit.glowColor,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1,
                          decoration: isCompleted
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (isCompleted)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF00FF94).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                          color: const Color(0xFF00FF94).withValues(alpha: 0.5),
                        ),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.check, color: Color(0xFF00FF94), size: 10),
                          SizedBox(width: 4),
                          Text(
                            'PROTOCOL EXECUTED',
                            style: TextStyle(
                              color: Color(0xFF00FF94),
                              fontSize: 8,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    )
                  else ...[
                    Text(
                      _isCasting
                          ? 'SYNCHRONIZING...'
                          : (isWaterHabit
                                ? '[ CONSUMED: ${habit.waterIntake} GLASSES ]'
                                : 'HOLD TO COMPLETE'),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _isCasting
                            ? const Color(0xFF00D1FF)
                            : Colors.white10,
                        fontSize: 8,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CastPainter extends CustomPainter {
  final double progress;
  final Color color;

  _CastPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final glowPaint = Paint()
      ..color = color.withValues(alpha: 0.3)
      ..strokeWidth = 6
      ..style = PaintingStyle.stroke
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

    final path = Path();
    path.addRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.width, size.height),
        const Radius.circular(16),
      ),
    );

    final pathMetrics = path.computeMetrics().first;
    final extractPath = pathMetrics.extractPath(
      0,
      pathMetrics.length * progress,
    );

    canvas.drawPath(extractPath, glowPaint);
    canvas.drawPath(extractPath, paint);
  }

  @override
  bool shouldRepaint(covariant _CastPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _EditHabitSheet extends StatefulWidget {
  final HabitModel habit;
  final UserProvider userProvider;

  const _EditHabitSheet({required this.habit, required this.userProvider});

  @override
  State<_EditHabitSheet> createState() => _EditHabitSheetState();
}

class _EditHabitSheetState extends State<_EditHabitSheet> {
  late TextEditingController _nameController;
  late TimeOfDay _selectedTime;
  late List<int> _selectedDays;
  late IconData _selectedIcon;
  late HabitType _selectedType;
  late HabitDifficulty _selectedDifficulty;

  // Interval Mode State
  bool _isIntervalMode = false;
  late TimeOfDay _startTime;
  late TimeOfDay _endTime;
  late Duration _selectedInterval;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.habit.name);
    _nameController.addListener(_onTitleChanged);

    _selectedTime =
        widget.habit.reminderTime ?? const TimeOfDay(hour: 8, minute: 0);
    _selectedDays = List.from(widget.habit.repeatDays);
    _selectedIcon = widget.habit.icon;
    _selectedType = widget.habit.type;
    _selectedDifficulty = widget.habit.difficulty;

    _isIntervalMode = widget.habit.isIntervalHabit;
    _startTime = widget.habit.startTime ?? const TimeOfDay(hour: 6, minute: 0);
    _endTime = widget.habit.endTime ?? const TimeOfDay(hour: 22, minute: 0);
    _selectedInterval =
        widget.habit.reminderInterval ?? const Duration(hours: 1);
  }

  void _onTitleChanged() {
    String text = _nameController.text.toLowerCase();
    final hydrationKeywords = [
      'water',
      'drink',
      'pani',
      'hydrate',
      'hydration',
    ];
    bool isHydration = hydrationKeywords.any(
      (keyword) => text.contains(keyword),
    );

    if (isHydration != _isIntervalMode) {
      setState(() {
        _isIntervalMode = isHydration;
      });
    }
  }

  Map<String, int> get _calculatedRewards {
    switch (_selectedDifficulty) {
      case HabitDifficulty.easy:
        return {'DISCIPLINE': 1};
      case HabitDifficulty.normal:
        return {'DISCIPLINE': 2, 'FOCUS': 1};
      case HabitDifficulty.hard:
        return {'DISCIPLINE': 4, 'FOCUS': 2};
      case HabitDifficulty.boss:
        return {'DISCIPLINE': 10, 'WILLPOWER': 5};
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        top: 20,
        left: 20,
        right: 20,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFF0A0E0E),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: Color(0xFF00D1FF), width: 1.5)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Center(
              child: Text(
                '[ SYSTEM INTERFACE: MODIFY ROUTINE ]',
                style: TextStyle(
                  color: Color(0xFFFFD700),
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                ),
              ),
            ),
            const SizedBox(height: 30),
            _buildInputField(
              label: 'HABIT NAME',
              controller: _nameController,
              accentColor: widget.habit.glowColor,
            ),
            const SizedBox(height: 20),
            _buildIconPicker(),
            const SizedBox(height: 25),
            _buildFrequencySelector(),
            if (_selectedType == HabitType.weekly) ...[
              const SizedBox(height: 25),
              _buildRepeatDaysSelector(),
            ],
            const SizedBox(height: 25),
            _buildDifficultyEvaluator(),
            const SizedBox(height: 25),
            _isIntervalMode
                ? _buildIntervalMatrix()
                : _buildReminderAndProtocol(),
            const SizedBox(height: 40),
            Row(
              children: [
                Expanded(
                  child: _buildActionButton(
                    label: '[ TERMINATE PROTOCOL ]',
                    color: const Color(0xFFFF4B6B),
                    onTap: () {
                      HapticFeedback.mediumImpact();
                      widget.userProvider.deleteHabit(widget.habit.id);
                      Navigator.pop(context);
                    },
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: _buildActionButton(
                    label: '[ COMMENCE UPDATE ]',
                    color: const Color(0xFF00D1FF),
                    isPrimary: true,
                    onTap: () {
                      final List<int> repeatDays =
                          _selectedType == HabitType.daily
                          ? [1, 2, 3, 4, 5, 6, 7]
                          : List.from(_selectedDays);

                      final updatedHabit = widget.habit.copyWith(
                        name: _nameController.text,
                        reminderTime: _isIntervalMode ? null : _selectedTime,
                        repeatDays: repeatDays,
                        icon: _selectedIcon,
                        type: _selectedType,
                        difficulty: _selectedDifficulty,
                        attributeRewards: _calculatedRewards,
                        isNotificationEnabled: true,
                        isIntervalHabit: _isIntervalMode,
                        startTime: _isIntervalMode ? _startTime : null,
                        endTime: _isIntervalMode ? _endTime : null,
                        reminderInterval: _isIntervalMode
                            ? _selectedInterval
                            : null,
                      );
                      widget.userProvider.updateHabit(updatedHabit);
                      Navigator.pop(context);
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

  Widget _buildIconPicker() {
    final icons = [
      Icons.breakfast_dining,
      Icons.fitness_center,
      Icons.menu_book,
      Icons.water_drop,
      Icons.self_improvement,
    ];
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: icons.map((icon) {
        final isSelected = _selectedIcon == icon;
        return GestureDetector(
          onTap: () => setState(() => _selectedIcon = icon),
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected
                    ? const Color(0xFF00D1FF)
                    : Colors.transparent,
                width: 2,
              ),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: const Color(0xFF00D1FF).withValues(alpha: 0.3),
                        blurRadius: 10,
                      ),
                    ]
                  : null,
            ),
            child: Icon(
              icon,
              color: isSelected ? const Color(0xFF00D1FF) : Colors.white24,
              size: 24,
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildFrequencySelector() {
    return Row(
      children: [
        _buildTypeChip('⚡ DAILY', HabitType.daily),
        const SizedBox(width: 10),
        _buildTypeChip('📅 WEEKLY', HabitType.weekly),
      ],
    );
  }

  Widget _buildTypeChip(String label, HabitType type) {
    final isSelected = _selectedType == type;
    const purpleGlow = Color(0xFFB44BFF);
    return GestureDetector(
      onTap: () => setState(() => _selectedType = type),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? purpleGlow.withValues(alpha: 0.1)
              : Colors.white.withValues(alpha: 0.05),
          border: Border.all(
            color: isSelected ? purpleGlow : Colors.transparent,
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(4),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: purpleGlow.withValues(alpha: 0.4),
                    blurRadius: 10,
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? purpleGlow : Colors.white24,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildDifficultyEvaluator() {
    final rewards = _calculatedRewards;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: HabitDifficulty.values.map((diff) {
            final isSelected = _selectedDifficulty == diff;
            Color color;
            switch (diff) {
              case HabitDifficulty.easy:
                color = const Color(0xFF00FF94);
                break;
              case HabitDifficulty.normal:
                color = const Color(0xFF00D1FF);
                break;
              case HabitDifficulty.hard:
                color = const Color(0xFFFF4B6B);
                break;
              case HabitDifficulty.boss:
                color = const Color(0xFFB44BFF);
                break;
            }
            return GestureDetector(
              onTap: () => setState(() => _selectedDifficulty = diff),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: isSelected ? color : Colors.transparent,
                  ),
                  borderRadius: BorderRadius.circular(4),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: color.withValues(alpha: 0.3),
                            blurRadius: 8,
                          ),
                        ]
                      : null,
                ),
                child: Text(
                  diff.name.toUpperCase(),
                  style: TextStyle(
                    color: isSelected ? color : Colors.white24,
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: rewards.entries
                .map(
                  (e) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      '+${e.value} ${e.key}',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildReminderAndProtocol() {
    return Center(
      child: GestureDetector(
        onTap: () async {
          final time = await showTimePicker(
            context: context,
            initialTime: _selectedTime,
          );
          if (time != null) setState(() => _selectedTime = time);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.white10),
          ),
          child: Text(
            _selectedTime.format(context),
            style: const TextStyle(
              color: Color(0xFF00D1FF),
              fontFamily: 'Courier',
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIntervalMatrix() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFF0D1616),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF00D1FF).withValues(alpha: 0.3),
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildDigitalSelector(
                  label: 'START',
                  time: _startTime,
                  onTap: () async {
                    final time = await showTimePicker(
                      context: context,
                      initialTime: _startTime,
                    );
                    if (time != null) setState(() => _startTime = time);
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildDigitalSelector(
                  label: 'END',
                  time: _endTime,
                  onTap: () async {
                    final time = await showTimePicker(
                      context: context,
                      initialTime: _endTime,
                    );
                    if (time != null) setState(() => _endTime = time);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          _buildIntervalSelector(),
        ],
      ),
    );
  }

  Widget _buildDigitalSelector({
    required String label,
    required TimeOfDay time,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.white24,
              fontSize: 9,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 5),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
            ),
            child: Center(
              child: Text(
                time.format(context),
                style: const TextStyle(
                  color: Color(0xFF00D1FF),
                  fontFamily: 'Courier',
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIntervalSelector() {
    final intervals = [
      const Duration(minutes: 30),
      const Duration(hours: 1),
      const Duration(minutes: 90),
      const Duration(hours: 2),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'FREQUENCY INTERVAL',
          style: TextStyle(
            color: Colors.white24,
            fontSize: 9,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: intervals.map((interval) {
              final isSelected = _selectedInterval == interval;
              String label = interval.inMinutes == 30
                  ? '30 MIN'
                  : interval.inMinutes == 90
                  ? '1.5 HRS'
                  : '${interval.inHours} ${interval.inHours == 1 ? 'HR' : 'HRS'}';

              return GestureDetector(
                onTap: () => setState(() => _selectedInterval = interval),
                child: Container(
                  margin: const EdgeInsets.only(right: 10),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFF00D1FF).withValues(alpha: 0.1)
                        : Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFF00D1FF)
                          : Colors.white10,
                    ),
                  ),
                  child: Text(
                    label,
                    style: TextStyle(
                      color: isSelected
                          ? const Color(0xFF00D1FF)
                          : Colors.white24,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildInputField({
    required String label,
    required TextEditingController controller,
    required Color accentColor,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: accentColor.withValues(alpha: 0.7),
            fontSize: 10,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: const Color(0xFF00D1FF).withValues(alpha: 0.3),
            ),
          ),
          child: TextField(
            controller: controller,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
            decoration: const InputDecoration(
              contentPadding: EdgeInsets.symmetric(
                horizontal: 15,
                vertical: 12,
              ),
              border: InputBorder.none,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRepeatDaysSelector() {
    final days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(7, (index) {
          final dayNum = index + 1;
          final isActive = _selectedDays.contains(dayNum);
          return GestureDetector(
            onTap: () {
              setState(() {
                if (isActive) {
                  _selectedDays.remove(dayNum);
                } else {
                  _selectedDays.add(dayNum);
                }
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 36,
              height: 36,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              transform: isActive
                  ? Matrix4.diagonal3Values(1.1, 1.1, 1.0)
                  : Matrix4.identity(),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isActive
                    ? Colors.transparent
                    : Colors.white.withValues(alpha: 0.05),
                border: Border.all(
                  color: isActive
                      ? const Color(0xFF00D1FF)
                      : Colors.transparent,
                  width: 2,
                ),
                boxShadow: isActive
                    ? [
                        BoxShadow(
                          color: const Color(0xFF00D1FF).withValues(alpha: 0.4),
                          blurRadius: 10,
                        ),
                      ]
                    : null,
              ),
              child: Center(
                child: Text(
                  days[index],
                  style: TextStyle(
                    color: isActive ? Colors.white : Colors.white24,
                    fontWeight: FontWeight.bold,
                    fontSize: 10,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildActionButton({
    required String label,
    required Color color,
    required VoidCallback onTap,
    bool isPrimary = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: isPrimary ? color : Colors.transparent,
          border: Border.all(color: color, width: 1.5),
          borderRadius: BorderRadius.circular(8),
          boxShadow: isPrimary
              ? [BoxShadow(color: color.withValues(alpha: 0.3), blurRadius: 10)]
              : null,
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: isPrimary ? Colors.black : color,
              fontSize: 11,
              fontWeight: FontWeight.w900,
              letterSpacing: 1,
            ),
          ),
        ),
      ),
    );
  }
}
