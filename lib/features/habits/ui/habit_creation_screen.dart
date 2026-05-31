import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/models/habit_model.dart';
import '../../status/logic/user_provider.dart';

class HabitCreationScreen extends StatefulWidget {
  const HabitCreationScreen({super.key});

  @override
  State<HabitCreationScreen> createState() => _HabitCreationScreenState();
}

class _HabitCreationScreenState extends State<HabitCreationScreen> {
  final TextEditingController _titleController = TextEditingController();
  HabitType _selectedType = HabitType.weekly;
  HabitDifficulty _selectedDifficulty = HabitDifficulty.normal;
  TimeOfDay _selectedTime = const TimeOfDay(hour: 8, minute: 0);
  final List<int> _selectedDays = [1, 2, 3, 4, 5, 6, 7];
  IconData _selectedIcon = Icons.auto_awesome;

  // Interval Mode State
  bool _isIntervalMode = false;
  TimeOfDay _startTime = const TimeOfDay(hour: 6, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 22, minute: 0);
  Duration _selectedInterval = const Duration(hours: 1);

  final Map<String, IconData> _keywordIcons = {
    'run': Icons.fitness_center,
    'workout': Icons.fitness_center,
    'gym': Icons.fitness_center,
    'book': Icons.menu_book,
    'read': Icons.menu_book,
    'study': Icons.menu_book,
    'water': Icons.water_drop,
    'drink': Icons.water_drop,
    'meditate': Icons.self_improvement,
    'yoga': Icons.self_improvement,
    'eat': Icons.restaurant,
    'food': Icons.restaurant,
    'breakfast': Icons.breakfast_dining,
  };

  @override
  void initState() {
    super.initState();
    _titleController.addListener(_onTitleChanged);
  }

  void _onTitleChanged() {
    String text = _titleController.text.toLowerCase();

    // Smart Hydration Detection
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

    for (var entry in _keywordIcons.entries) {
      if (text.contains(entry.key)) {
        setState(() {
          _selectedIcon = entry.value;
        });
        break;
      }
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
      default:
        return {'DISCIPLINE': 1};
    }
  }

  Color get _glowColor {
    switch (_selectedDifficulty) {
      case HabitDifficulty.easy:
        return const Color(0xFF00FF94);
      case HabitDifficulty.normal:
        return const Color(0xFF00D1FF);
      case HabitDifficulty.hard:
        return const Color(0xFFFF4B6B);
      default:
        return const Color(0xFF00FF94);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.topCenter,
            radius: 1.5,
            colors: [_glowColor.withValues(alpha: 0.05), Colors.black],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSectionHeader('INPUT DIAGNOSTICS'),
                      _buildTitleInput(),
                      const SizedBox(height: 25),
                      _buildQuestTypeMatrix(),
                      const SizedBox(height: 25),
                      _buildDifficultyEvaluator(),
                      const SizedBox(height: 40),
                      _buildSectionHeader('TACTICAL SCHEDULERS'),
                      _isIntervalMode
                          ? _buildIntervalMatrix()
                          : _buildReminderModule(),
                      if (_selectedType == HabitType.weekly) ...[
                        const SizedBox(height: 25),
                        _buildRepeatDaysSelector(),
                      ],
                      const SizedBox(height: 25),
                      _buildIconPicker(),
                      const SizedBox(height: 40),
                      _buildSectionHeader('EVALUATION'),
                      _buildRewardsCard(),
                    ],
                  ),
                ),
              ),
              _buildBottomActions(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Text(
        '[ $title ]',
        style: TextStyle(
          color: _glowColor.withValues(alpha: 0.5),
          fontSize: 12,
          fontWeight: FontWeight.w900,
          letterSpacing: 2,
        ),
      ),
    );
  }

  Widget _buildTitleInput() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _glowColor, width: 2),
        boxShadow: [
          BoxShadow(color: _glowColor.withValues(alpha: 0.2), blurRadius: 10),
        ],
      ),
      child: TextField(
        controller: _titleController,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.5,
        ),
        decoration: InputDecoration(
          hintText: '[ INPUT QUEST TITLE ]',
          hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.2)),
          prefixIcon: Icon(_selectedIcon, color: _glowColor),
          contentPadding: const EdgeInsets.all(16),
          border: InputBorder.none,
        ),
      ),
    );
  }

  Widget _buildQuestTypeMatrix() {
    return Row(
      children: [
        Expanded(child: _buildTypeChip('⚡ Daily', HabitType.daily)),
        const SizedBox(width: 15),
        Expanded(child: _buildTypeChip('📅 Weekly', HabitType.weekly)),
      ],
    );
  }

  Widget _buildTypeChip(String label, HabitType type) {
    final isSelected = _selectedType == type;
    const purpleGlow = Color(0xFFB44BFF);
    return GestureDetector(
      onTap: () => setState(() => _selectedType = type),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? purpleGlow.withValues(alpha: 0.1)
              : Colors.white.withValues(alpha: 0.05),
          border: Border.all(
            color: isSelected
                ? purpleGlow
                : Colors.white.withValues(alpha: 0.1),
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(4),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: purpleGlow.withValues(alpha: 0.3),
                    blurRadius: 8,
                  ),
                ]
              : null,
        ),
        child: Text(
          label.toUpperCase(),
          style: TextStyle(
            color: isSelected ? purpleGlow : Colors.white38,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildDifficultyEvaluator() {
    final difficulties = [
      HabitDifficulty.easy,
      HabitDifficulty.normal,
      HabitDifficulty.hard,
    ];
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: difficulties.map((diff) {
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
          default:
            color = Colors.white;
        }

        return Expanded(
          child: GestureDetector(
            onTap: () => setState(() => _selectedDifficulty = diff),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: isSelected
                    ? color.withValues(alpha: 0.1)
                    : Colors.white.withValues(alpha: 0.05),
                border: Border.all(
                  color: isSelected ? color : Colors.transparent,
                ),
                borderRadius: BorderRadius.circular(4),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: color.withValues(alpha: 0.2),
                          blurRadius: 10,
                        ),
                      ]
                    : null,
              ),
              child: Center(
                child: Text(
                  diff.name.toUpperCase(),
                  style: TextStyle(
                    color: isSelected ? color : Colors.white24,
                    fontWeight: FontWeight.w900,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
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

  Widget _buildReminderModule() {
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
            color: const Color(0xFF121818),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.white10),
          ),
          child: Text(
            '[ ${_selectedTime.format(context)} ]',
            style: const TextStyle(
              color: Color(0xFF00D1FF),
              fontFamily: 'Courier',
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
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
              width: 40,
              height: 40,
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
                  color: isActive ? _glowColor : Colors.transparent,
                  width: 2,
                ),
                boxShadow: isActive
                    ? [
                        BoxShadow(
                          color: _glowColor.withValues(alpha: 0.4),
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
                  ),
                ),
              ),
            ),
          );
        }),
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
      Icons.code,
      Icons.brush,
      Icons.music_note,
      Icons.bedtime,
      Icons.cleaning_services,
    ];
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 5,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
      ),
      itemCount: icons.length,
      itemBuilder: (context, index) {
        final icon = icons[index];
        final isSelected = _selectedIcon == icon;
        return GestureDetector(
          onTap: () => setState(() => _selectedIcon = icon),
          child: Container(
            decoration: BoxDecoration(
              color: isSelected
                  ? _glowColor.withValues(alpha: 0.1)
                  : Colors.white.withValues(alpha: 0.05),
              border: Border.all(
                color: isSelected ? _glowColor : Colors.transparent,
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: isSelected ? _glowColor : Colors.white24),
          ),
        );
      },
    );
  }

  Widget _buildRewardsCard() {
    final rewards = _calculatedRewards;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF0A0E0E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _glowColor.withValues(alpha: 0.3),
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          Text(
            '[ PREVIEW EVALUATION REWARDS ]',
            style: TextStyle(
              color: _glowColor,
              fontWeight: FontWeight.bold,
              fontSize: 10,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 15),
          Wrap(
            spacing: 20,
            children: rewards.entries.map((e) {
              return Text(
                '+${e.value} ${e.key}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                  letterSpacing: 1.5,
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActions() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 18),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: const Color(0xFFFF4B6B).withValues(alpha: 0.5),
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Center(
                  child: Text(
                    '[ ABORT ]',
                    style: TextStyle(
                      color: Color(0xFFFF4B6B),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: _HighImpactButton(
              label: '[ INITIALIZE QUEST PROTOCOL ]',
              onTap: _saveHabit,
            ),
          ),
        ],
      ),
    );
  }

  void _saveHabit() {
    if (_titleController.text.isEmpty) return;

    final List<int> repeatDays = _selectedType == HabitType.daily
        ? [1, 2, 3, 4, 5, 6, 7]
        : List.from(_selectedDays);

    final newHabit = HabitModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: _titleController.text,
      type: _selectedType,
      difficulty: _selectedDifficulty,
      reminderTime: _isIntervalMode ? null : _selectedTime,
      repeatDays: repeatDays,
      icon: _selectedIcon,
      attributeRewards: _calculatedRewards,
      isNotificationEnabled: true,
      isIntervalHabit: _isIntervalMode,
      startTime: _isIntervalMode ? _startTime : null,
      endTime: _isIntervalMode ? _endTime : null,
      reminderInterval: _isIntervalMode ? _selectedInterval : null,
    );

    context.read<UserProvider>().addHabit(newHabit);
    Navigator.pop(context);
  }
}

class _HighImpactButton extends StatefulWidget {
  final String label;
  final VoidCallback onTap;
  const _HighImpactButton({required this.label, required this.onTap});

  @override
  State<_HighImpactButton> createState() => _HighImpactButtonState();
}

class _HighImpactButtonState extends State<_HighImpactButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final glow = const Color(
            0xFF00D1FF,
          ).withValues(alpha: 0.3 + (_controller.value * 0.4));
          return Container(
            padding: const EdgeInsets.symmetric(vertical: 18),
            decoration: BoxDecoration(
              color: const Color(0xFF00D1FF),
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: glow,
                  blurRadius: 15 * _controller.value,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  widget.label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.w900,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
