import 'package:flutter/material.dart';
import 'dart:ui';
import 'dart:async';
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/services/gym_split_service.dart';

class GymWorkoutScreen extends StatefulWidget {
  final String rank;
  final WorkoutSplit split;

  const GymWorkoutScreen({super.key, required this.rank, required this.split});

  @override
  State<GymWorkoutScreen> createState() => _GymWorkoutScreenState();
}

class _GymWorkoutScreenState extends State<GymWorkoutScreen> {
  late List<Map<String, dynamic>> _exercises;
  late Map<String, List<Map<String, dynamic>>> _setsLogged;
  int? _activeExerciseIndex;
  final Map<int, int?> _countdownValues = {};
  final Map<int, Timer?> _timers = {};
  bool _isLoading = true;

  String get _storageKey {
    final date = DateTime.now().toIso8601String().split('T')[0];
    return 'workout_log_gym_${widget.rank}_$date';
  }

  @override
  void initState() {
    super.initState();
    _exercises = GymSplitService.instance.getExercisesForRank(
      widget.rank,
      widget.split,
    );
    _initializeSets();
    _loadProgress();
  }

  void _initializeSets() {
    _setsLogged = {
      for (var ex in _exercises)
        ex['name']: List.generate(
          ex['sets'] as int,
          (i) => {"setNum": i + 1, "weight": 0.0, "isDone": false},
        ),
    };
  }

  Future<void> _loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final savedData = prefs.getString(_storageKey);
    if (savedData != null) {
      try {
        final Map<String, dynamic> decoded = jsonDecode(savedData);
        setState(() {
          for (var entry in decoded.entries) {
            if (_setsLogged.containsKey(entry.key)) {
              _setsLogged[entry.key] = List<Map<String, dynamic>>.from(
                entry.value.map((s) => Map<String, dynamic>.from(s)),
              );
            }
          }
          _isLoading = false;
        });
      } catch (e) {
        debugPrint("Error loading workout progress: $e");
        setState(() => _isLoading = false);
      }
    } else {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _saveProgress() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, jsonEncode(_setsLogged));
  }

  @override
  void dispose() {
    for (var timer in _timers.values) {
      timer?.cancel();
    }
    super.dispose();
  }

  void _startQuest(int index) {
    setState(() {
      _activeExerciseIndex = index;
      _countdownValues[index] = 45;
    });
    _startTimer(index);
  }

  void _startNextSet(int index) {
    setState(() {
      _countdownValues[index] = 45;
    });
    _startTimer(index);
  }

  void _showWeightInput(int exerciseIndex, int setIndex) async {
    final name = _exercises[exerciseIndex]['name'];
    final sets = _setsLogged[name]!;

    if (setIndex > 0 && !sets[setIndex - 1]['isDone']) {
      return;
    }

    HapticFeedback.lightImpact();

    final result = await showDialog<double>(
      context: context,
      barrierColor: Colors.black87,
      builder: (context) => WeightInputDialog(
        setIndex: setIndex,
        initialWeight: sets[setIndex]['weight'],
      ),
    );

    if (result != null && mounted) {
      setState(() {
        sets[setIndex]['weight'] = result;
        sets[setIndex]['isDone'] = true;

        if (sets.every((s) => s['isDone'])) {
          _activeExerciseIndex = null;
          _countdownValues.remove(exerciseIndex);
        } else {
          _countdownValues[exerciseIndex] = null;
        }
      });
      _saveProgress();
    }
  }

  void _startTimer(int index) {
    _timers[index]?.cancel();
    _timers[index] = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          if (_countdownValues[index] != null && _countdownValues[index]! > 0) {
            _countdownValues[index] = _countdownValues[index]! - 1;
          } else {
            _countdownValues[index] = 0;
            timer.cancel();
          }
        });
      } else {
        timer.cancel();
      }
    });
  }

  int get _totalCompletedSets {
    return _setsLogged.values
        .expand((sets) => sets)
        .where((s) => s['isDone'])
        .length;
  }

  int get _totalSets {
    return _setsLogged.values.expand((sets) => sets).length;
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFF020507),
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFF00D1FF)),
        ),
      );
    }

    final splitLabel = GymSplitService.instance.getSplitLabel(widget.split);
    final restRules = GymSplitService.instance.getRestRules(widget.split);

    Color themeColor;
    switch (widget.rank) {
      case 'S':
        themeColor = const Color(0xFFFF4B6B);
        break;
      case 'C':
        themeColor = const Color(0xFFFFD700);
        break;
      default:
        themeColor = const Color(0xFF00D1FF);
    }

    return Scaffold(
      backgroundColor: const Color(0xFF020507),
      body: Stack(
        children: [
          Positioned(
            top: -100,
            right: -50,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: themeColor.withValues(alpha: 0.1),
              ),
            ),
          ),

          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(25, 60, 25, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            splitLabel,
                            style: TextStyle(
                              color: themeColor,
                              fontSize: 32,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1,
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(
                              Icons.close,
                              color: Colors.white54,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${_exercises.length} Exercises',
                            style: const TextStyle(
                              color: Colors.white54,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '$_totalCompletedSets / $_totalSets Sets Completed',
                            style: const TextStyle(
                              color: Colors.white54,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 500),
                          height: 6,
                          child: LinearProgressIndicator(
                            value: _totalSets > 0
                                ? _totalCompletedSets / _totalSets
                                : 0.0,
                            backgroundColor: Colors.white.withValues(
                              alpha: 0.05,
                            ),
                            color: themeColor,
                            minHeight: 6,
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),
                      Row(
                        children: [
                          const Text(
                            'Rest Rules:',
                            style: TextStyle(
                              color: Colors.white38,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 20),
                          ...restRules.entries.map((e) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    e.key,
                                    style: const TextStyle(
                                      color: Colors.white24,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    e.value,
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final ex = _exercises[index];
                    final String name = ex['name'];
                    final List<Map<String, dynamic>> sets = _setsLogged[name]!;
                    final bool isCompleted = sets.every((s) => s['isDone']);

                    final bool isLocked =
                        _activeExerciseIndex != null &&
                        _activeExerciseIndex != index &&
                        !isCompleted;

                    return IgnorePointer(
                      ignoring: isLocked,
                      child: Opacity(
                        opacity: isLocked ? 0.4 : 1.0,
                        child: _buildExerciseCard(
                          index,
                          ex,
                          sets,
                          isCompleted,
                          themeColor,
                        ),
                      ),
                    );
                  }, childCount: _exercises.length),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 40)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildExerciseCard(
    int index,
    Map<String, dynamic> ex,
    List<Map<String, dynamic>> sets,
    bool isCompleted,
    Color themeColor,
  ) {
    final bool isActive = _activeExerciseIndex == index;
    final int? countdown = _countdownValues[index];

    final Color cardAccent = isCompleted
        ? const Color(0xFF00FF94)
        : isActive
        ? themeColor
        : Colors.white10;

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: const Color(0xFF0D1216).withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isCompleted
              ? const Color(0xFF00FF94).withValues(alpha: 0.5)
              : isActive
              ? themeColor.withValues(alpha: 0.4)
              : Colors.white.withValues(alpha: 0.05),
          width: 1.5,
        ),
        boxShadow: [
          if (isActive || isCompleted)
            BoxShadow(
              color: cardAccent.withValues(alpha: 0.1),
              blurRadius: 15,
              spreadRadius: 2,
            ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            ex['name'],
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            ex['target'],
                            style: TextStyle(
                              color: cardAccent.withValues(alpha: 0.6),
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        _buildInfoTag(
                          '${ex['sets']} Sets × ${ex['reps']} Reps',
                          themeColor.withValues(alpha: 0.2),
                          Colors.white70,
                        ),
                        const SizedBox(height: 6),
                        _buildInfoTag(
                          'RPE ${ex['rpe']}',
                          Colors.black,
                          const Color(0xFFFF8A00),
                          hasBorder: true,
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const Text(
                  'Set Progress',
                  style: TextStyle(
                    color: Colors.white38,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: List.generate(sets.length, (i) {
                        final bool isDone = sets[i]['isDone'];
                        final double weight = sets[i]['weight'];
                        final bool isNext =
                            isActive &&
                            (countdown == 0) &&
                            (i == 0 || sets[i - 1]['isDone']) &&
                            !isDone;

                        final bool isEditable = isDone || isNext;

                        String displayWeight = (weight % 1 == 0)
                            ? weight.toInt().toString()
                            : weight.toString();

                        return GestureDetector(
                          onTap: isEditable
                              ? () => _showWeightInput(index, i)
                              : null,
                          child: Container(
                            margin: const EdgeInsets.only(right: 8),
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isDone ? themeColor : Colors.transparent,
                              border: Border.all(
                                color: isDone
                                    ? Colors.transparent
                                    : isNext
                                    ? themeColor
                                    : Colors.white24,
                                width: 1.5,
                              ),
                              boxShadow: isDone
                                  ? [
                                      BoxShadow(
                                        color: themeColor.withValues(
                                          alpha: 0.3,
                                        ),
                                        blurRadius: 8,
                                      ),
                                    ]
                                  : null,
                            ),
                            child: Center(
                              child: isDone
                                  ? FittedBox(
                                      child: Padding(
                                        padding: const EdgeInsets.all(4.0),
                                        child: Text(
                                          displayWeight,
                                          style: const TextStyle(
                                            color: Colors.black,
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    )
                                  : null,
                            ),
                          ),
                        );
                      }),
                    ),
                    _buildActionButton(index, isCompleted, isActive, countdown),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton(
    int index,
    bool isCompleted,
    bool isActive,
    int? countdown,
  ) {
    if (isCompleted) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: Colors.white24),
        ),
        child: const Text(
          '[ ⚔️ INSTANCE CLEARED ]',
          style: TextStyle(
            color: Color(0xFF00FF94),
            fontSize: 10,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.5,
          ),
        ),
      );
    }

    if (!isActive) {
      return GestureDetector(
        onTap: () => _startQuest(index),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFF00D1FF).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: const Color(0xFF00D1FF)),
          ),
          child: const Text(
            '[ START QUEST ]',
            style: TextStyle(
              color: Color(0xFF00D1FF),
              fontSize: 10,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      );
    }

    if (countdown == null) {
      return GestureDetector(
        onTap: () => _startNextSet(index),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFF00D1FF).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: const Color(0xFF00D1FF)),
          ),
          child: const Text(
            '[ START NEXT SET ]',
            style: TextStyle(
              color: Color(0xFF00D1FF),
              fontSize: 10,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      );
    }

    if (countdown > 0) {
      return Text(
        '[ PERFORMING SET... ${countdown}S ]',
        style: const TextStyle(
          color: Colors.white24,
          fontSize: 10,
          fontWeight: FontWeight.w900,
        ),
      );
    }

    return const Text(
      '[ SELECT SET TO LOG ]',
      style: TextStyle(
        color: Color(0xFF00FF94),
        fontSize: 10,
        fontWeight: FontWeight.w900,
      ),
    );
  }

  Widget _buildInfoTag(
    String text,
    Color bgColor,
    Color textColor, {
    bool hasBorder = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(4),
        border: hasBorder
            ? Border.all(color: textColor.withValues(alpha: 0.5))
            : null,
      ),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          color: textColor,
          fontSize: 9,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class WeightInputDialog extends StatefulWidget {
  final int setIndex;
  final double initialWeight;
  const WeightInputDialog({
    super.key,
    required this.setIndex,
    this.initialWeight = 0.0,
  });

  @override
  State<WeightInputDialog> createState() => _WeightInputDialogState();
}

class _WeightInputDialogState extends State<WeightInputDialog> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.initialWeight > 0 ? widget.initialWeight.toString() : "",
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: const Color(0xFF0A0E12),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF00D1FF), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF00D1FF).withValues(alpha: 0.2),
              blurRadius: 20,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '[ UPDATE STATS: SET ${widget.setIndex + 1} ]',
              style: const TextStyle(
                color: Color(0xFF00D1FF),
                fontSize: 12,
                fontWeight: FontWeight.w900,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _controller,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.w900,
                fontFamily: 'Courier',
              ),
              decoration: const InputDecoration(
                suffixText: 'KG',
                suffixStyle: TextStyle(color: Colors.white38, fontSize: 14),
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.white10),
                ),
                focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFF00D1FF)),
                ),
              ),
            ),
            const SizedBox(height: 32),
            GestureDetector(
              onTap: () {
                final weight = double.tryParse(_controller.text) ?? 0.0;
                Navigator.pop(context, weight);
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFF00D1FF).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFF00D1FF)),
                ),
                child: const Center(
                  child: Text(
                    '[ COMMIT ATTRIBUTES ]',
                    style: TextStyle(
                      color: Color(0xFF00D1FF),
                      fontWeight: FontWeight.w900,
                      fontSize: 12,
                    ),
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
