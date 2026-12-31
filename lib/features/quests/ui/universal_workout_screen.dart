import 'package:flutter/material.dart';
import 'dart:ui';
import 'dart:async';
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import '../../status/logic/user_provider.dart';
import '../../../core/providers/player_data_manager.dart';
import '../../../core/services/workout_rest_provider.dart';
import 'exercise_editor_sheet.dart';
import 'new_exercise_modal.dart';

class UniversalWorkoutScreen extends StatefulWidget {
  final int dayIndex;
  final String routineType; // 'BLUE_GATE', 'DARK_GATE', or 'RED_GATE'

  const UniversalWorkoutScreen({
    super.key,
    required this.dayIndex,
    required this.routineType,
  });

  @override
  State<UniversalWorkoutScreen> createState() => _UniversalWorkoutScreenState();
}

class _UniversalWorkoutScreenState extends State<UniversalWorkoutScreen> {
  late Map<String, List<Map<String, dynamic>>> _setsLogged;
  bool _initialized = false;
  int? _activeExerciseIndex;
  bool _isLoading = true;

  Color get _themeColor {
    switch (widget.routineType) {
      case 'BLUE_GATE':
        return const Color(0xFF00D1FF);
      case 'DARK_GATE':
        return const Color(0xFFB44BFF);
      case 'RED_GATE':
        return const Color(0xFFFF4B6B);
      default:
        return const Color(0xFF00D1FF);
    }
  }

  String get _storageKey {
    final date = DateTime.now().toIso8601String().split('T')[0];
    return 'workout_log_${widget.routineType}_${widget.dayIndex}_$date';
  }

  @override
  void initState() {
    super.initState();
    // 1. Enter Immersive Mode
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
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
    final Map<String, dynamic>? todayData;
    switch (widget.routineType) {
      case 'BLUE_GATE':
        todayData = UserProvider.rankEWorkoutRoutine[widget.dayIndex];
        break;
      case 'DARK_GATE':
        todayData = UserProvider.darkGateWorkoutRoutine[widget.dayIndex];
        break;
      case 'RED_GATE':
        todayData = UserProvider.redGateWorkoutRoutine[widget.dayIndex];
        break;
      default:
        todayData = null;
    }

    if (todayData != null) {
      final List<dynamic> exercises =
          todayData['exercises'] as List<dynamic>? ?? [];
      final List<dynamic> coreExercises =
          todayData['coreExercises'] as List<dynamic>? ?? [];
      final List<dynamic> allExercises = [...exercises, ...coreExercises];

      _setsLogged = {
        for (var ex in allExercises)
          ex['name'].toString(): List.generate(
            _parseSets(ex),
            (i) => {"setNum": i + 1, "weight": 0.0, "isDone": false},
          ),
      };
    }
  }

  int _parseSets(Map<String, dynamic> ex) {
    if (ex.containsKey('sets')) return ex['sets'] as int;
    try {
      final setsReps = ex['sets_reps'].toString();
      return int.parse(setsReps.split('×')[0].trim());
    } catch (e) {
      return 3;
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
        debugPrint("Error loading progress: $e");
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
    // 2. Restore System UI
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: SystemUiOverlay.values,
    );
    super.dispose();
  }

  void _startQuest(int index) {
    setState(() {
      _activeExerciseIndex = index;
    });
    Provider.of<WorkoutRestProvider>(context, listen: false).startRest(45);
  }

  void _startNextSet(int index) {
    Provider.of<WorkoutRestProvider>(context, listen: false).startRest(45);
  }

  void _showWeightInput(int index, int setIndex, String exerciseName) async {
    final sets = _setsLogged[exerciseName]!;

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
        themeColor: _themeColor,
      ),
    );

    if (result != null && mounted) {
      setState(() {
        sets[setIndex]['weight'] = result;
        sets[setIndex]['isDone'] = true;

        if (sets.every((s) => s['isDone'])) {
          _activeExerciseIndex = null;
          Provider.of<WorkoutRestProvider>(context, listen: false).stopRest();

          // Check if all exercises are done to allow exit
          if (_totalCompletedSets == _totalSets) {
            _showClearSuccess();
          }
        } else {
          Provider.of<WorkoutRestProvider>(context, listen: false).stopRest();
        }
      });
      _saveProgress();
    }
  }

  void _showClearSuccess() {
    HapticFeedback.heavyImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('[ SYSTEM MESSAGE: DUNGEON CLEARED. SEAL LIFTED. ]'),
        backgroundColor: Color(0xFF00FF94),
      ),
    );
  }

  Future<void> _executeEscapePenaltyProtocol() async {
    final playerData = Provider.of<PlayerDataManager>(context, listen: false);
    final restProvider = Provider.of<WorkoutRestProvider>(
      context,
      listen: false,
    );

    // 1. Apply Penalty
    playerData.applyPenalty();

    // 2. Heavy Haptic Feedback
    HapticFeedback.heavyImpact();
    await Future.delayed(const Duration(milliseconds: 100));
    HapticFeedback.heavyImpact();

    // 3. Cleanup
    restProvider.stopRest();
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: SystemUiOverlay.values,
    );

    // 4. Force Pop to Home
    if (mounted) {
      Navigator.of(context).popUntil((route) => route.isFirst);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            '[ STATUS UPDATE: PENALTY ENFORCED. USER HAS BEEN DEMOTED! ]',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          backgroundColor: Color(0xFFFF0033),
          duration: Duration(seconds: 5),
        ),
      );
    }
  }

  void _showForcedExitWarning() {
    HapticFeedback.vibrate();
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.9),
      transitionDuration: const Duration(milliseconds: 400),
      pageBuilder: (context, anim1, anim2) {
        return _ForcedExitModal(
          onContinue: () => Navigator.pop(context),
          onAbandon: () {
            Navigator.pop(context); // Close modal
            _executeEscapePenaltyProtocol();
          },
        );
      },
    );
  }

  void _openExerciseEditor(int index, Map<String, dynamic> ex) async {
    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) =>
          ExerciseEditorSheet(exercise: ex, accentColor: _themeColor),
    );

    if (result != null && mounted) {
      // 1. Update Provider
      await Provider.of<UserProvider>(
        context,
        listen: false,
      ).updateCustomExercise(
        widget.routineType,
        widget.dayIndex,
        index,
        result,
      );

      // 2. Sync Local _setsLogged state
      setState(() {
        final String oldName = ex['name'];
        final String newName = result['name'];
        final int newSetsCount = result['sets'];

        List<Map<String, dynamic>> oldSetsData =
            _setsLogged.remove(oldName) ?? [];
        List<Map<String, dynamic>> newSetsData = List.generate(newSetsCount, (
          i,
        ) {
          if (i < oldSetsData.length) {
            return oldSetsData[i];
          } else {
            return {"setNum": i + 1, "weight": 0.0, "isDone": false};
          }
        });

        _setsLogged[newName] = newSetsData;
      });

      _saveProgress();
    }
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

  void _handleAddNewDirective() async {
    HapticFeedback.mediumImpact();
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => NewExerciseModal(accentColor: _themeColor),
    );

    if (result != null && mounted) {
      await Provider.of<UserProvider>(
        context,
        listen: false,
      ).appendNewExerciseToRoutine(widget.routineType, widget.dayIndex, result);

      setState(() {
        _setsLogged[result['name']] = List.generate(
          result['sets'],
          (i) => {"setNum": i + 1, "weight": 0.0, "isDone": false},
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: const Color(0xFF020507),
        body: Center(child: CircularProgressIndicator(color: _themeColor)),
      );
    }

    final Map<String, dynamic>? todayData;
    switch (widget.routineType) {
      case 'BLUE_GATE':
        todayData = UserProvider.rankEWorkoutRoutine[widget.dayIndex];
        break;
      case 'DARK_GATE':
        todayData = UserProvider.darkGateWorkoutRoutine[widget.dayIndex];
        break;
      case 'RED_GATE':
        todayData = UserProvider.redGateWorkoutRoutine[widget.dayIndex];
        break;
      default:
        todayData = null;
    }

    if (todayData == null) {
      return _buildLoadingGate();
    }

    final String screenTitle =
        todayData['title']?.toString() ?? "SYSTEM PROTOCOL";
    final String restCompound =
        todayData['rest_compound']?.toString() ?? "90–120s";
    final String restIsolation =
        todayData['rest_isolation']?.toString() ?? "45–60s";
    final bool isSunday = todayData['isRest'] ?? false;
    final List<dynamic> exercises =
        todayData['exercises'] as List<dynamic>? ?? [];
    final bool hasCore = todayData['hasCore'] ?? false;
    final List<dynamic> coreExercises =
        todayData['coreExercises'] as List<dynamic>? ?? [];

    final bool isCleared = _totalCompletedSets == _totalSets && _totalSets > 0;
    final bool canExit = isCleared || isSunday;

    return PopScope(
      canPop: canExit,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _showForcedExitWarning();
        }
      },
      child: Scaffold(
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
                  color: _themeColor.withValues(alpha: 0.1),
                ),
              ),
            ),

            CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                // Header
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
                                style: TextStyle(
                                  color: _themeColor,
                                  fontSize: 24,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1,
                                ),
                              ),
                            ),
                            if (canExit)
                              IconButton(
                                onPressed: () => Navigator.pop(context),
                                icon: const Icon(
                                  Icons.close,
                                  color: Colors.white54,
                                ),
                              )
                            else
                              IconButton(
                                onPressed: _showForcedExitWarning,
                                icon: const Icon(
                                  Icons.close,
                                  color: Colors.redAccent,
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
                                '${exercises.length + coreExercises.length} Exercises',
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
                                color: _themeColor,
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

                // Standard Exercises List + Add Button
                if (!isSunday)
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate((context, index) {
                        if (index == exercises.length) {
                          return _buildCentralAddExerciseButton();
                        }
                        final ex = exercises[index] as Map<String, dynamic>;
                        return _buildExerciseRow(index, ex);
                      }, childCount: exercises.length + 1),
                    ),
                  ),

                // Core Upgrade Header
                if (!isSunday && hasCore)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 30, 20, 15),
                      child: _buildCoreHeader(),
                    ),
                  ),

                // Core Exercises List
                if (!isSunday && hasCore)
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate((context, index) {
                        final ex = coreExercises[index] as Map<String, dynamic>;
                        // Offset index to avoid collision with standard exercises for state tracking
                        final int globalIndex = exercises.length + index;
                        return _buildExerciseRow(globalIndex, ex);
                      }, childCount: coreExercises.length),
                    ),
                  ),

                if (isSunday)
                  SliverToBoxAdapter(child: _buildSundayLockCard(todayData)),

                const SliverToBoxAdapter(child: SizedBox(height: 40)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCentralAddExerciseButton() {
    return GestureDetector(
      onTap: _handleAddNewDirective,
      child: Container(
        margin: const EdgeInsets.only(top: 10, bottom: 20),
        padding: const EdgeInsets.symmetric(vertical: 24),
        decoration: BoxDecoration(
          color: _themeColor.withValues(alpha: 0.03),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _themeColor.withValues(alpha: 0.5),
            width: 1.5,
            style: BorderStyle.solid,
          ),
          boxShadow: [
            BoxShadow(
              color: _themeColor.withValues(alpha: 0.05),
              blurRadius: 10,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_circle_outline, color: _themeColor, size: 20),
                  const SizedBox(width: 12),
                  Text(
                    '[ REGISTER NEW SYSTEM DIRECTIVE ]',
                    style: TextStyle(
                      color: _themeColor,
                      fontFamily: 'Courier',
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5,
                      shadows: [
                        Shadow(
                          color: _themeColor.withValues(alpha: 0.5),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCoreHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFFB44BFF).withValues(alpha: 0.1),
            border: Border.all(color: const Color(0xFFB44BFF)),
            borderRadius: BorderRadius.circular(4),
          ),
          child: const Text(
            '[ EXTRA PROTOCOL: SYSTEM CORE UPGRADE ]',
            style: TextStyle(
              color: Color(0xFFB44BFF),
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 1,
            ),
          ),
        ),
        const SizedBox(height: 10),
        const Divider(color: Colors.white10),
      ],
    );
  }

  Widget _buildExerciseRow(int index, Map<String, dynamic> ex) {
    final String name = ex['name'];
    final List<Map<String, dynamic>>? sets = _setsLogged[name];

    // Safety check for newly added exercises that might not have logged state yet
    if (sets == null) return const SizedBox.shrink();

    final bool isCompleted = sets.every((s) => s['isDone']);

    final bool isLocked =
        _activeExerciseIndex != null &&
        _activeExerciseIndex != index &&
        !isCompleted;

    return IgnorePointer(
      ignoring: isLocked,
      child: Opacity(
        opacity: isLocked ? 0.4 : 1.0,
        child: _buildExerciseCard(index, ex, sets, isCompleted),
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
  ) {
    final bool isActive = _activeExerciseIndex == index;
    final restProvider = Provider.of<WorkoutRestProvider>(context);
    final int? countdown = isActive
        ? (restProvider.isIdle ? null : restProvider.secondsRemaining)
        : null;

    final Color cardAccent = isCompleted
        ? const Color(0xFF00FF94)
        : isActive
        ? _themeColor
        : Colors.white10;

    return GestureDetector(
      onTap: () => _openExerciseEditor(index, ex),
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        decoration: BoxDecoration(
          color: const Color(0xFF0D1216).withValues(alpha: 0.8),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isCompleted
                ? const Color(0xFF00FF94).withValues(alpha: 0.5)
                : isActive
                ? _themeColor.withValues(alpha: 0.4)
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
                            '${ex['sets'] ?? ex['sets_reps']} ${ex.containsKey('reps') ? '× ${ex['reps']}' : ''}',
                            _themeColor.withValues(alpha: 0.2),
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
                  GestureDetector(
                    onTap: () {}, // Block propagation to editor
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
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
                                      ? () => _showWeightInput(
                                          index,
                                          i,
                                          ex['name'],
                                        )
                                      : null,
                                  child: Container(
                                    margin: const EdgeInsets.only(right: 6),
                                    width: 28,
                                    height: 28,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: isDone
                                          ? _themeColor
                                          : Colors.transparent,
                                      border: Border.all(
                                        color: isDone
                                            ? Colors.transparent
                                            : isNext
                                            ? _themeColor
                                            : Colors.white24,
                                        width: 1.5,
                                      ),
                                      boxShadow: isDone
                                          ? [
                                              BoxShadow(
                                                color: _themeColor.withValues(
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
                                                padding: const EdgeInsets.all(
                                                  4.0,
                                                ),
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
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: GestureDetector(
                            onTap: () {}, // Block propagation to editor
                            child: _buildActionButton(
                              index,
                              isCompleted,
                              isActive,
                              countdown,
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
            color: _themeColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: _themeColor),
          ),
          child: const Text(
            '[ START QUEST ]',
            style: TextStyle(
              color: Colors.white,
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
            color: _themeColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: _themeColor),
          ),
          child: const Text(
            '[ START NEXT SET ]',
            style: TextStyle(
              color: Colors.white,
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
            CircularProgressIndicator(color: _themeColor),
            const SizedBox(height: 20),
            Text(
              "[ SYSTEM DIRECTIVE: LOADING GATE INSTANCE ]",
              style: TextStyle(
                color: _themeColor.withValues(alpha: 0.7),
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

class _ForcedExitModal extends StatefulWidget {
  final VoidCallback onContinue;
  final VoidCallback onAbandon;

  const _ForcedExitModal({required this.onContinue, required this.onAbandon});

  @override
  State<_ForcedExitModal> createState() => _ForcedExitModalState();
}

class _ForcedExitModalState extends State<_ForcedExitModal>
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
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.8),
                    border: Border.all(color: crimson, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: crimson.withValues(alpha: 0.3),
                        blurRadius: 20,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: const Text(
                    '[ EMERGENCY SYSTEM DECREE: DESERTION DETECTED ]',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: crimson,
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 40),

              // Threat Description
              Container(
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.9),
                  border: Border.all(color: Colors.white10, width: 1.5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  "YOU ARE ATTEMPTING TO LEAVE AN ACTIVE DUNGEON WINDOW. FORCING EXIT WILL RESULT IN AN IMMEDIATE LEVEL DEGRADATION PENALTY.\n\nDO YOU WISH TO ABANDON THE QUEST?",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Courier',
                    height: 1.6,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const SizedBox(height: 50),

              // Control Buttons
              Column(
                children: [
                  GestureDetector(
                    onTap: widget.onContinue,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      decoration: BoxDecoration(
                        color: neonCyan.withValues(alpha: 0.1),
                        border: Border.all(color: neonCyan, width: 2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Center(
                        child: Text(
                          '[ CONTINUE GRINDING ]',
                          style: TextStyle(
                            color: neonCyan,
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 2,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  GestureDetector(
                    onTap: widget.onAbandon,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      decoration: BoxDecoration(
                        color: Colors.transparent,
                        border: Border.all(
                          color: crimson.withValues(alpha: 0.5),
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Center(
                        child: Text(
                          '[ ABANDON INSTANCE ]',
                          style: TextStyle(
                            color: crimson,
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 2,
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

class WeightInputDialog extends StatefulWidget {
  final int setIndex;
  final double initialWeight;
  final Color themeColor;
  const WeightInputDialog({
    super.key,
    required this.setIndex,
    this.initialWeight = 0.0,
    required this.themeColor,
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
          border: Border.all(color: widget.themeColor, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: widget.themeColor.withValues(alpha: 0.2),
              blurRadius: 20,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '[ UPDATE STATS: SET ${widget.setIndex + 1} ]',
              style: TextStyle(
                color: widget.themeColor,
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
                  color: widget.themeColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: widget.themeColor),
                ),
                child: Center(
                  child: Text(
                    '[ COMMIT ATTRIBUTES ]',
                    style: TextStyle(
                      color: widget.themeColor,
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
