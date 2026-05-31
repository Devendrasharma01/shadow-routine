import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:math';
import 'package:flutter/services.dart';
import '../../status/logic/user_provider.dart';
import '../../status/logic/stats_provider.dart';
import '../../habits/ui/habit_creation_screen.dart';
import '../../quests/ui/gym_creation_screen.dart';
import '../../quests/ui/gym_workout_screen.dart';
import '../../quests/ui/blue_gate_workout_screen.dart';
import '../../../data/models/habit_model.dart';
import '../../../data/models/gym_gate_model.dart';
import '../../../core/services/gym_split_service.dart';
import '../../../core/providers/player_data_manager.dart';

class DungeonScreen extends StatefulWidget {
  const DungeonScreen({super.key});

  @override
  State<DungeonScreen> createState() => _DungeonScreenState();
}

class _DungeonScreenState extends State<DungeonScreen> {
  void _showHabitAssignmentOverlay(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const HabitCreationScreen(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF020505),
      body: Stack(
        children: [
          _buildAtmosphericGlow(),
          SafeArea(
            child: Consumer3<UserProvider, StatsProvider, PlayerDataManager>(
              builder: (context, userProvider, statsProvider, playerData, child) {
                final activeDailyHabits = userProvider.activeDailyHabits;

                // Requirement 2: Strict formula for total slots
                // totalSlots = createdHabits * 2 (min fallback 4)
                final int totalSlots = max(4, activeDailyHabits.length * 2);
                final int totalPages = (totalSlots / 4).ceil();

                return CustomScrollView(
                  physics: const BouncingScrollPhysics(),
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
                        child: _buildHeader(),
                      ),
                    ),

                    // Section A: DAILY PASSIVE HABITS
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: _buildSectionTitle('DAILY PASSIVE HABITS'),
                      ),
                    ),

                    // Requirement 1: Horizontal PageView with Grid Content
                    SliverToBoxAdapter(
                      child: Container(
                        height: 380,
                        margin: const EdgeInsets.symmetric(vertical: 20),
                        child: PageView.builder(
                          scrollDirection: Axis.horizontal,
                          physics: const PageScrollPhysics(),
                          itemCount: totalPages,
                          itemBuilder: (context, pageIndex) {
                            // Requirement 3: Internal 2x2 Matrix Grid View per Page
                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              child: GridView.count(
                                crossAxisCount: 2,
                                mainAxisSpacing: 10,
                                crossAxisSpacing: 10,
                                physics: const NeverScrollableScrollPhysics(),
                                childAspectRatio: 1.0,
                                children: List.generate(4, (gridIndex) {
                                  // Requirement 4: Positional Index Calculations
                                  final int globalIndex =
                                      (pageIndex * 4) + gridIndex;

                                  if (globalIndex >= totalSlots) {
                                    return const SizedBox.shrink();
                                  }

                                  // Slot Rendering Tree
                                  if (globalIndex == 0) {
                                    return _buildFixedCreateHabitCard(context);
                                  } else if (globalIndex >= 1 &&
                                      globalIndex <= activeDailyHabits.length) {
                                    final habitData =
                                        activeDailyHabits[globalIndex - 1];
                                    final isCompleted = userProvider
                                        .isHabitCompletedToday(habitData.id);
                                    return _HabitMatrixCard(
                                      habit: habitData,
                                      isCompleted: isCompleted,
                                      userProvider: userProvider,
                                      statsProvider: statsProvider,
                                    );
                                  } else {
                                    // globalIndex > activeCount up to totalSlots - 1
                                    return _buildSealedMatrixSlot();
                                  }
                                }),
                              ),
                            );
                          },
                        ),
                      ),
                    ),

                    // Section B: ACTIVE GYM GATES
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
                        child: _buildSectionTitle('ACTIVE GYM GATES'),
                      ),
                    ),
                    _buildGymGatesList(userProvider, playerData),

                    const SliverToBoxAdapter(child: SizedBox(height: 120)),
                  ],
                );
              },
            ),
          ),
        ],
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

  Widget _buildHeader() {
    return Center(
      child: Column(
        children: [
          ShaderMask(
            shaderCallback: (bounds) => const LinearGradient(
              colors: [Color(0xFF00D1FF), Color(0xFF0066FF)],
            ).createShader(bounds),
            child: const Text(
              'CURRENT DUNGEONS',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w900,
                fontStyle: FontStyle.italic,
                color: Colors.white,
                letterSpacing: 3,
                shadows: [Shadow(color: Color(0xFF00D1FF), blurRadius: 15)],
              ),
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'SYSTEM ASSIGNED TRIALS',
            style: TextStyle(
              color: Colors.white24,
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
        ],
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

  Widget _buildGymGatesList(
    UserProvider userProvider,
    PlayerDataManager playerData,
  ) {
    final splitService = GymSplitService.instance;
    final currentSplit = splitService.getCurrentSplit();
    final isRestDay = currentSplit == WorkoutSplit.rest;
    final String userRank = playerData.rank;

    final rankedGates = [
      {
        'model': GymGateModel(
          id: 'rank_e',
          rank: 'E',
          title: '[ INSTANCE GATE: BLUE GATE - RANK E ]',
          description: isRestDay
              ? '[ SYSTEM REST GATE: CORE REGENERATION ]'
              : "Today's Protocol: 6-Day Rotational Muscle Split Matrix",
          reward: 'XP & MC',
          color: Colors.blueAccent,
        ),
        'icon': 'assets/images/blue_gate_icon.png',
        'isLocked': false,
        'lockMessage': '',
      },
      {
        'model': GymGateModel(
          id: 'rank_c',
          rank: 'C-A',
          title: '[ SPECIAL DUNGEON: DARK GATE - RANK C - A ]',
          description: isRestDay
              ? '[ SYSTEM REST GATE: CORE REGENERATION ]'
              : "Today's Protocol: 6-Day Rotational Muscle Split Matrix",
          reward: 'XP & MC',
          color: Colors.deepPurpleAccent,
        ),
        'icon': 'assets/images/dark_gate_icon.png',
        'isLocked': ![
          'C-Rank',
          'B-Rank',
          'A-Rank',
          'S-Rank',
          'SS-Rank',
          'National Level',
        ].contains(userRank),
        'lockMessage': '[ REQUIRES HUNTER RANK C-B TO UNLOCK ]',
      },
      {
        'model': GymGateModel(
          id: 'rank_s',
          rank: 'S',
          title: '[ EMERGENCY CRISIS: RED GATE - RANK S - NATIONAL LEVEL ]',
          description: isRestDay
              ? '[ SYSTEM REST GATE: CORE REGENERATION ]'
              : "Today's Protocol: 6-Day Rotational Muscle Split Matrix",
          reward: 'XP & MC',
          color: Colors.redAccent,
          isMenacing: true,
        ),
        'icon': 'assets/images/red_gate_icon.png',
        'isLocked': !['S-Rank', 'SS-Rank', 'National Level'].contains(userRank),
        'lockMessage': '[ CRITICAL ERROR: REQUIRES NATIONAL LEVEL PROTOCOL ]',
      },
    ];

    return SliverList(
      delegate: SliverChildBuilderDelegate((context, index) {
        if (index == rankedGates.length) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
            child: _buildCreateGymGateCard(context),
          );
        }
        if (index < rankedGates.length) {
          final gateData = rankedGates[index];
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
            child: _GymGateCard(
              gate: gateData['model'] as GymGateModel,
              iconPath: gateData['icon'] as String,
              isRestDay: isRestDay,
              split: currentSplit,
              isRankLocked: gateData['isLocked'] as bool,
              lockMessage: gateData['lockMessage'] as String,
            ),
          );
        }
        return null;
      }, childCount: rankedGates.length + 1),
    );
  }

  Widget _buildCreateGymGateCard(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const GymCreationScreen()),
      ),
      child: Container(
        height: 70,
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: const Color(0xFFFFD700).withValues(alpha: 0.3),
            width: 2,
          ),
        ),
        child: const Center(
          child: Text(
            '[ INITIALIZE PHYSICAL BREAKTHROUGH PROTOCOL ]',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFFFFD700),
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
        ),
      ),
    );
  }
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

class _GymGateCard extends StatefulWidget {
  final GymGateModel gate;
  final String iconPath;
  final bool isRestDay;
  final WorkoutSplit split;
  final bool isRankLocked;
  final String lockMessage;

  const _GymGateCard({
    required this.gate,
    required this.iconPath,
    required this.isRestDay,
    required this.split,
    required this.isRankLocked,
    required this.lockMessage,
  });

  @override
  State<_GymGateCard> createState() => _GymGateCardState();
}

class _GymGateCardState extends State<_GymGateCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _auraController;

  @override
  void initState() {
    super.initState();
    _auraController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _auraController.dispose();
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
                  '❌ [ ACCESS DENIED: YOUR CURRENT ATTRIBUTES ARE INSUFFICIENT FOR THIS DIMENSION ]',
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
    final bool isRankS = gate.id == 'rank_s';
    final bool isRankC = gate.id == 'rank_c';
    final bool isEffectivelyLocked = widget.isRestDay || widget.isRankLocked;
    final Color accentColor = isEffectivelyLocked ? Colors.grey : gate.color;

    // Dimensional Theme Logic
    Color backgroundColor;
    switch (gate.id) {
      case 'rank_e': // Blue Gate
        backgroundColor = const Color(0xFF001A33).withValues(alpha: 0.8);
        break;
      case 'rank_c': // Dark Gate
        backgroundColor = const Color(0xFF0D0214).withValues(alpha: 0.9);
        break;
      case 'rank_s': // Red Gate
        backgroundColor = const Color(0xFF100000);
        break;
      default:
        backgroundColor = Colors.black;
    }

    return GestureDetector(
      onTap: () {
        if (widget.isRestDay) return;
        if (widget.isRankLocked) {
          _showAccessDenied(context);
          return;
        }

        if (gate.id == 'rank_e') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  BlueGateWorkoutScreen(dayIndex: DateTime.now().weekday),
            ),
          );
        } else {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => GymWorkoutScreen(
                rank: gate.rank == 'E-D'
                    ? 'E'
                    : (gate.rank == 'C-A' ? 'C' : gate.rank),
                split: widget.split,
              ),
            ),
          );
        }
      },
      child: Opacity(
        opacity: widget.isRankLocked ? 0.35 : 1.0,
        child: AnimatedBuilder(
          animation: _auraController,
          builder: (context, child) {
            final auraValue = _auraController.value;

            return Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: accentColor.withValues(
                    alpha: (isRankS || isRankC) ? 0.3 + (auraValue * 0.5) : 0.4,
                  ),
                  width: isRankS ? 2.5 : 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: accentColor.withValues(
                      alpha: isRankS
                          ? 0.2 + (auraValue * 0.4)
                          : isRankC
                          ? 0.1 + (auraValue * 0.2)
                          : 0.1,
                    ),
                    blurRadius: isRankS
                        ? 15 + (auraValue * 20)
                        : 10 + (auraValue * 5),
                    spreadRadius: isRankS ? auraValue * 8 : 0,
                  ),
                  if (isRankS && !isEffectivelyLocked)
                    BoxShadow(
                      color: const Color(
                        0xFFFF0000,
                      ).withValues(alpha: 0.15 * auraValue),
                      blurRadius: 30,
                    ),
                ],
              ),
              child: child,
            );
          },
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: accentColor.withValues(alpha: 0.5),
                    width: 1.5,
                  ),
                ),
                child: ClipOval(
                  child: Image.asset(
                    widget.iconPath,
                    width: 44,
                    height: 44,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Center(
                        child: Text(
                          gate.rank,
                          style: TextStyle(
                            color: accentColor,
                            fontWeight: FontWeight.bold,
                            fontSize: gate.rank.length > 1 ? 9 : 12,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      gate.title,
                      style: TextStyle(
                        color: accentColor,
                        fontWeight: FontWeight.w900,
                        fontSize: 11,
                        letterSpacing: 0.2,
                        shadows: [Shadow(color: accentColor, blurRadius: 4)],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.isRankLocked
                          ? widget.lockMessage
                          : gate.description,
                      style: TextStyle(
                        color: widget.isRestDay
                            ? Colors.white24
                            : Colors.white60,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                isEffectivelyLocked ? Icons.lock_outline : Icons.chevron_right,
                color: accentColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
