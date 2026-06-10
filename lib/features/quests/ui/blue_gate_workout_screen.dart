import 'package:flutter/material.dart';
import 'dart:ui';
import 'dart:async';
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../status/logic/user_provider.dart';

class BlueGateWorkoutScreen extends StatefulWidget {
  final int dayIndex;

  const BlueGateWorkoutScreen({super.key, required this.dayIndex});

  @override
  State<BlueGateWorkoutScreen> createState() => _BlueGateWorkoutScreenState();
}

class _BlueGateWorkoutScreenState extends State<BlueGateWorkoutScreen> {
  late Map<String, List<Map<String, dynamic>>> _setsLogged;
  bool _initialized = false;
  int? _activeExerciseIndex;
  final Map<int, int?> _countdownValues = {};
  final Map<int, Timer?> _timers = {};
  bool _isLoading = true;
  static const neonBlue = Color(0xFF00D1FF);

  String get _storageKey {
    final date = DateTime.now().toIso8601String().split('T')[0];
    return 'workout_log_blue_gate_${widget.dayIndex}_$date';
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initializeSets();
      _loadProgress();
      _initialized = true;
    }
  }

  void _initializeSets() {
    final todayData = UserProvider.rankEWorkoutRoutine[widget.dayIndex];
    if (todayData != null && todayData['exercises'] != null) {
      final exercises = todayData['exercises'] as List<dynamic>;
      _setsLogged = {
        for (var ex in exercises)
          ex['name'].toString(): List.generate(
            _parseSets(ex['sets_reps'].toString()),
            (i) => {"setNum": i + 1, "weight": 0.0, "isDone": false},
          ),
      };
    }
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
        debugPrint("Error loading blue gate progress: $e");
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

  int _parseSets(String setsReps) {
    try {
      return int.parse(setsReps.split('×')[0].trim());
    } catch (e) {
      return 3;
    }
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

  void _showWeightInput(
    int index,
    int setIndex,
    List<dynamic> exercises,
  ) async {
    final name = exercises[index]['name'];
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
          _countdownValues.remove(index);
        } else {
          _countdownValues[index] = null;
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
        body: Center(child: CircularProgressIndicator(color: neonBlue)),
      );
    }

    final todayData = UserProvider.rankEWorkoutRoutine[widget.dayIndex];

    if (todayData == null) {
      return _buildLoadingGate();
    }

    final String screenTitle =
        todayData['title']?.toString() ?? "SYSTEM PROTOCOL";
    final String restCompound =
        todayData['rest_compound']?.toString() ?? "90–120s";
    final String restIsolation =
        todayData['rest_isolation']?.toString() ?? "45–60s";
    final bool isSunday = widget.dayIndex == 7;
    final List<dynamic> exercises =
        todayData['exercises'] as List<dynamic>? ?? [];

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
                color: neonBlue.withValues(alpha: 0.1),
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
                          Expanded(
                            child: Text(
                              screenTitle,
                              style: const TextStyle(
                                color: neonBlue,
                                fontSize: 28,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1,
                              ),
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
                      if (!isSunday)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${exercises.length} Exercises',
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
                      if (!isSunday)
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
                              color: neonBlue,
                              minHeight: 6,
                            ),
                          ),
                        ),
                      const SizedBox(height: 30),
                      if (!isSunday)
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
                            _buildRestRule('Compound', restCompound),
                            _buildRestRule('Isolation', restIsolation),
                          ],
                        ),
                    ],
                  ),
                ),
              ),

              if (!isSunday)
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final ex = exercises[index] as Map<String, dynamic>;
                      final String name = ex['name'];
                      final List<Map<String, dynamic>> sets =
                          _setsLogged[name]!;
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
                            exercises,
                          ),
                        ),
                      );
                    }, childCount: exercises.length),
                  ),
                ),

              if (isSunday)
                SliverToBoxAdapter(child: _buildSundayLockCard(todayData)),

              const SliverToBoxAdapter(child: SizedBox(height: 40)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRestRule(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(right: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.white24,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 11,
              fontWeight: FontWeight.w900,
            ),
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
    List<dynamic> exercises,
  ) {
    final bool isActive = _activeExerciseIndex == index;
    final int? countdown = _countdownValues[index];

    final Color cardAccent = isCompleted
        ? const Color(0xFF00FF94)
        : isActive
        ? neonBlue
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
              ? neonBlue.withValues(alpha: 0.4)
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
                            ex['name'].toString().toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            ex['target'].toString().toUpperCase(),
                            style: TextStyle(
                              color: cardAccent.withValues(alpha: 0.6),
                              fontSize: 10,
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
                          ex['sets_reps'].toString(),
                          neonBlue.withValues(alpha: 0.2),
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
                              ? () => _showWeightInput(index, i, exercises)
                              : null,
                          child: Container(
                            margin: const EdgeInsets.only(right: 8),
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isDone ? neonBlue : Colors.transparent,
                              border: Border.all(
                                color: isDone
                                    ? Colors.transparent
                                    : isNext
                                    ? neonBlue
                                    : Colors.white24,
                                width: 1.5,
                              ),
                              boxShadow: isDone
                                  ? [
                                      BoxShadow(
                                        color: neonBlue.withValues(alpha: 0.3),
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
                    _buildActionButton(
                      index,
                      isCompleted,
                      isActive,
                      countdown,
                      exercises,
                    ),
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
    List<dynamic> exercises,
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
            color: neonBlue.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: neonBlue),
          ),
          child: const Text(
            '[ START QUEST ]',
            style: TextStyle(
              color: neonBlue,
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
            color: neonBlue.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: neonBlue),
          ),
          child: const Text(
            '[ START NEXT SET ]',
            style: TextStyle(
              color: neonBlue,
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

  Widget _buildLoadingGate() {
    return Scaffold(
      backgroundColor: const Color(0xFF020507),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(color: neonBlue),
            const SizedBox(height: 20),
            Text(
              "[ SYSTEM DIRECTIVE: LOADING GATE INSTANCE ]",
              style: TextStyle(
                color: neonBlue.withValues(alpha: 0.7),
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSundayLockCard(Map<String, dynamic> data) {
    final List<String> activities =
        (data['activities'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toList() ??
        [];

    return Center(
      child: Container(
        margin: const EdgeInsets.all(30),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white10, width: 1.5),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.battery_charging_full,
              color: Color(0xFF00FF94),
              size: 48,
            ),
            const SizedBox(height: 20),
            const Text(
              '[ SYSTEM NOTICE: CORE REGENERATION REST DAY ]',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 14,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 30),
            ...activities.map(
              (activity) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    const Icon(
                      Icons.check_circle_outline,
                      color: Color(0xFF00FF94),
                      size: 16,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      activity.toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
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
