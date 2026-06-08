import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/log_storage_service.dart';
import '../../quests/data/quest_list.dart';
import '../../../data/models/quest_model.dart';
import '../../../data/models/habit_model.dart';
import '../../../data/models/gym_gate_model.dart';
import '../../../core/services/notification_service.dart';
import 'stats_provider.dart';

class UserProvider with ChangeNotifier {
  Map<DateTime, bool> _streakData = {};
  int _longestStreak = 0;
  double _currentMultiplier = 1.0;
  int _continuousStreakDays = 0;
  bool _isRewardReadyToClaim = false;

  final List<HabitModel> _customHabitsList = [];
  final List<GymGateModel> _customGymList = [];
  Map<String, List<Map<String, dynamic>>> _habitHistory = {};

  static final Map<int, Map<String, dynamic>> rankEWorkoutRoutine = {
    1: {
      // Monday
      'title': 'DAY 1 — PUSH A (Chest Focus)',
      'rest_compound': '90–120 sec',
      'rest_isolation': '45–60 sec',
      'exercises': [
        {
          'name': 'Barbell Bench Press',
          'target': 'Chest',
          'sets_reps': '4 × 6–8',
          'rpe': 8,
          'type': 'compound',
        },
        {
          'name': 'Incline Dumbbell Press',
          'target': 'Upper Chest',
          'sets_reps': '4 × 8–10',
          'rpe': 8,
          'type': 'compound',
        },
        {
          'name': 'Seated Dumbbell Shoulder Press',
          'target': 'Front Delts',
          'sets_reps': '3 × 8–10',
          'rpe': 7,
          'type': 'compound',
        },
        {
          'name': 'Dumbbell Lateral Raises',
          'target': 'Side Delts',
          'sets_reps': '3 × 12–15',
          'rpe': 8,
          'type': 'isolation',
        },
        {
          'name': 'Cable Chest Fly',
          'target': 'Chest Stretch',
          'sets_reps': '3 × 12–15',
          'rpe': 8,
          'type': 'isolation',
        },
        {
          'name': 'Rope Tricep Pushdown',
          'target': 'Triceps',
          'sets_reps': '3 × 10–12',
          'rpe': 8,
          'type': 'isolation',
        },
      ],
    },
    2: {
      // Tuesday
      'title': 'DAY 2 — PULL A (Back Thickness Focus)',
      'exercises': [
        {
          'name': 'Deadlift',
          'target': 'Full Back + Posterior Chain',
          'sets_reps': '3 × 5–6',
          'rpe': 8,
          'type': 'compound',
        },
        {
          'name': 'Lat Pulldown',
          'target': 'Lats',
          'sets_reps': '4 × 8–10',
          'rpe': 8,
          'type': 'compound',
        },
        {
          'name': 'Barbell Bent Over Row',
          'target': 'Mid Back',
          'sets_reps': '4 × 8–10',
          'rpe': 8,
          'type': 'compound',
        },
        {
          'name': 'Seated Cable Row',
          'target': 'Back Thickness',
          'sets_reps': '3 × 10–12',
          'rpe': 8,
          'type': 'isolation',
        },
        {
          'name': 'Face Pulls',
          'target': 'Rear Delts',
          'sets_reps': '3 × 12–15',
          'rpe': 7,
          'type': 'isolation',
        },
        {
          'name': 'EZ Bar Curl',
          'target': 'Biceps',
          'sets_reps': '3 × 10–12',
          'rpe': 8,
          'type': 'isolation',
        },
      ],
    },
    3: {
      // Wednesday
      'title': 'DAY 3 — LEGS A (Quad Focus)',
      'exercises': [
        {
          'name': 'Barbell Squat',
          'target': 'Quads + Glutes',
          'sets_reps': '4 × 6–8',
          'rpe': 8,
          'type': 'compound',
        },
        {
          'name': 'Leg Press',
          'target': 'Quads',
          'sets_reps': '4 × 10',
          'rpe': 8,
          'type': 'compound',
        },
        {
          'name': 'Romanian Deadlift',
          'target': 'Hamstrings',
          'sets_reps': '3 × 8–10',
          'rpe': 8,
          'type': 'compound',
        },
        {
          'name': 'Walking Lunges',
          'target': 'Glutes + Quads',
          'sets_reps': '3 × 12 steps',
          'rpe': 7,
          'type': 'isolation',
        },
        {
          'name': 'Leg Extension',
          'target': 'Quads',
          'sets_reps': '3 × 12–15',
          'rpe': 8,
          'type': 'isolation',
        },
        {
          'name': 'Standing Calf Raise',
          'target': 'Calves',
          'sets_reps': '4 × 15',
          'rpe': 8,
          'type': 'isolation',
        },
      ],
    },
    4: {
      // Thursday
      'title': 'DAY 4 — PUSH B (Shoulder Focus)',
      'exercises': [
        {
          'name': 'Incline Barbell Bench Press',
          'target': 'Upper Chest',
          'sets_reps': '4 × 6–8',
          'rpe': 8,
          'type': 'compound',
        },
        {
          'name': 'Flat Dumbbell Press',
          'target': 'Chest',
          'sets_reps': '3 × 8–10',
          'rpe': 8,
          'type': 'compound',
        },
        {
          'name': 'Arnold Press',
          'target': 'Shoulders',
          'sets_reps': '4 × 8–10',
          'rpe': 8,
          'type': 'compound',
        },
        {
          'name': 'Cable Lateral Raises',
          'target': 'Side Delts',
          'sets_reps': '3 × 12–15',
          'rpe': 8,
          'type': 'isolation',
        },
        {
          'name': 'Pec Deck Fly',
          'target': 'Chest Isolation',
          'sets_reps': '3 × 12–15',
          'rpe': 7,
          'type': 'isolation',
        },
        {
          'name': 'Overhead Tricep Extension',
          'target': 'Long Head Triceps',
          'sets_reps': '3 × 10–12',
          'rpe': 8,
          'type': 'isolation',
        },
      ],
    },
    5: {
      // Friday
      'title': 'DAY 5 — PULL B (Back Width Focus)',
      'exercises': [
        {
          'name': 'Pull-Ups / Assisted Pull-Ups',
          'target': 'Lats',
          'sets_reps': '4 × 6–10',
          'rpe': 8,
          'type': 'compound',
        },
        {
          'name': 'Chest Supported Row',
          'target': 'Upper Back',
          'sets_reps': '4 × 8–10',
          'rpe': 8,
          'type': 'compound',
        },
        {
          'name': 'One Arm Dumbbell Row',
          'target': 'Lats',
          'sets_reps': '3 × 10',
          'rpe': 8,
          'type': 'compound',
        },
        {
          'name': 'Straight Arm Pulldown',
          'target': 'Lats',
          'sets_reps': '3 × 12–15',
          'rpe': 7,
          'type': 'isolation',
        },
        {
          'name': 'Dumbbell Hammer Curl',
          'target': 'Biceps + Forearms',
          'sets_reps': '3 × 10–12',
          'rpe': 8,
          'type': 'isolation',
        },
        {
          'name': 'Preacher Curl',
          'target': 'Biceps Peak',
          'sets_reps': '3 × 12',
          'rpe': 8,
          'type': 'isolation',
        },
      ],
    },
    6: {
      // Saturday
      'title': 'DAY 6 — LEGS B (Hamstring + Glute Focus)',
      'exercises': [
        {
          'name': 'Romanian Deadlift',
          'target': 'Hamstrings',
          'sets_reps': '4 × 8',
          'rpe': 8,
          'type': 'compound',
        },
        {
          'name': 'Front Squat / Goblet Squat',
          'target': 'Quads',
          'sets_reps': '4 × 8–10',
          'rpe': 8,
          'type': 'compound',
        },
        {
          'name': 'Bulgarian Split Squat',
          'target': 'Glutes + Quads',
          'sets_reps': '3 × 10 each leg',
          'rpe': 8,
          'type': 'compound',
        },
        {
          'name': 'Lying Leg Curl',
          'target': 'Hamstrings',
          'sets_reps': '3 × 12',
          'rpe': 8,
          'type': 'isolation',
        },
        {
          'name': 'Hip Thrust',
          'target': 'Glutes',
          'sets_reps': '3 × 10–12',
          'rpe': 8,
          'type': 'isolation',
        },
        {
          'name': 'Seated Calf Raise',
          'target': 'Calves',
          'sets_reps': '4 × 15',
          'rpe': 8,
          'type': 'isolation',
        },
      ],
    },
    7: {
      // Sunday
      'title': 'DAY 7 — REST DAY',
      'isRest': true,
      'activities': [
        'Light walking',
        'Stretching',
        'Foam rolling',
        'Hydration',
        'Good sleep',
      ],
    },
  };

  UserProvider() {
    _initData();
  }

  Future<void> _initData() async {
    await LogStorageService.purgeExpiredLogs();
    await _loadFromPrefs();
    await purgeObsoleteSystemLogs();
    _checkWaterHabitCompletion();
    _evaluateRollingStreak();
  }

  int get continuousStreakDays => _continuousStreakDays;
  bool get isRewardReadyToClaim => _isRewardReadyToClaim;

  /// Universal Static Blueprint & Alternate Day Rotation
  /// Returns 6 active daily tasks regardless of rotation
  List<QuestModel> get dailyQuests {
    final bool isDayOne = DateTime.now().day % 2 == 0;
    return isDayOne ? day1Quests : day2Quests;
  }

  void _evaluateRollingStreak() {
    final now = _normalizeDate(DateTime.now());
    final yesterday = now.subtract(const Duration(days: 1));

    // If yesterday was not perfect, and it's not today's first perfection, streak is broken
    // Exception: If we just claimed, don't reset until a new day passes
    if (!isDayPerfect(yesterday) && !isDayPerfect(now)) {
      _continuousStreakDays = 0;
      _isRewardReadyToClaim = false;
    }

    // Safety: If today is perfect and it was already at 3, don't change
    if (isDayPerfect(now) && _continuousStreakDays < 3) {
      // This is handled in updateTaskCompletion
    }

    notifyListeners();
  }

  DateTime _normalizeDate(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  Future<void> _loadFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _longestStreak = prefs.getInt('user_longest_streak') ?? 0;
      _currentMultiplier = prefs.getDouble('user_multiplier') ?? 1.0;
      _continuousStreakDays = prefs.getInt('user_continuous_streak_days') ?? 0;
      _isRewardReadyToClaim = prefs.getBool('user_reward_ready') ?? false;

      // Load custom habits
      final String? habitsJson = prefs.getString('user_habits_vault');
      if (habitsJson != null) {
        final List<dynamic> decoded = jsonDecode(habitsJson);
        _customHabitsList.clear();
        _customHabitsList.addAll(
          decoded.map((item) => HabitModel.fromJson(item)).toList(),
        );
      }

      // Load habit history
      final String? historyJson = prefs.getString('habit_history_vault');
      if (historyJson != null) {
        final Map<String, dynamic> decoded = jsonDecode(historyJson);
        _habitHistory = decoded.map(
          (key, value) => MapEntry(key, List<Map<String, dynamic>>.from(value)),
        );
      }

      final logs = await LogStorageService.loadLogs();
      _streakData = {
        for (var log in logs)
          DateTime.parse(log['date']): log['isPerfectClear'] as bool,
      };

      notifyListeners();
    } catch (e) {
      debugPrint("Error loading user data: $e");
    }
  }

  Future<void> _saveData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('user_longest_streak', _longestStreak);
      await prefs.setDouble('user_multiplier', _currentMultiplier);
      await prefs.setInt('user_continuous_streak_days', _continuousStreakDays);
      await prefs.setBool('user_reward_ready', _isRewardReadyToClaim);

      // Save custom habits
      final String habitsJson = jsonEncode(
        _customHabitsList.map((h) => h.toJson()).toList(),
      );
      await prefs.setString('user_habits_vault', habitsJson);

      final List<Map<String, dynamic>> logs = historicalLog;
      await LogStorageService.saveLogs(logs);
      await LogStorageService.purgeExpiredLogs();
    } catch (e) {
      debugPrint("Error saving user data: $e");
    }
  }

  Future<void> hardReset() async {
    _streakData.clear();
    _longestStreak = 0;
    _currentMultiplier = 1.0;
    _continuousStreakDays = 0;
    _isRewardReadyToClaim = false;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_longest_streak');
    await prefs.remove('user_multiplier');
    await prefs.remove('user_continuous_streak_days');
    await prefs.remove('user_reward_ready');
    await LogStorageService.clearAllLogs();

    notifyListeners();
  }

  /// Returns the last 7 days of the current calendar week
  List<DateTime> get currentWeekDays {
    final now = DateTime.now();
    int daysToSubtract = now.weekday - 1;
    final monday = now.subtract(Duration(days: daysToSubtract));

    return List.generate(7, (index) {
      return _normalizeDate(monday.add(Duration(days: index)));
    });
  }

  bool isDayPerfect(DateTime date) {
    return _streakData[_normalizeDate(date)] ?? false;
  }

  double get currentMultiplier => _currentMultiplier;

  bool get hasEarnedWeeklyBonus {
    int currentStreak = 0;
    final days = currentWeekDays;

    for (final day in days) {
      if (isDayPerfect(day)) {
        currentStreak++;
        if (currentStreak >= 3) return true;
      } else {
        currentStreak = 0;
      }
    }
    return false;
  }

  int get currentContinuousStreak {
    int streak = 0;
    final days = currentWeekDays;
    final today = _normalizeDate(DateTime.now());
    for (int i = days.length - 1; i >= 0; i--) {
      if (days[i].isAfter(today)) continue;
      if (isDayPerfect(days[i])) {
        streak++;
      } else if (days[i].isBefore(today)) {
        break;
      }
    }
    return streak;
  }

  void resetWeeklyProgress() {
    final days = currentWeekDays;
    for (final day in days) {
      _streakData.remove(day);
    }
    _saveData();
    notifyListeners();
  }

  void updateTaskCompletion(DateTime date, int completed, int total) {
    final normalizedDate = _normalizeDate(date);
    // Logic: Perfect Clear is achieved when ALL assigned tasks for the day are completed
    bool isAllTasksCompletedToday = completed >= total && total > 0;

    if (isAllTasksCompletedToday) {
      if (_streakData[normalizedDate] != true) {
        _streakData[normalizedDate] = true;

        // Rolling Streak Logic (e.g., for 3-day rewards)
        if (!_isRewardReadyToClaim) {
          _continuousStreakDays++;
          if (_continuousStreakDays >= 3) {
            _continuousStreakDays = 3;
            _isRewardReadyToClaim = true;
          }
        }

        _updateLongestStreak();
        _saveData();
        // Immediately notify to update UI
        notifyListeners();
      }
    }
  }

  void claimRollingReward() {
    _continuousStreakDays = 0;
    _isRewardReadyToClaim = false;
    _saveData();
    notifyListeners();
  }

  void _updateLongestStreak() {
    int current = currentStreak;
    if (current > _longestStreak) {
      _longestStreak = current;
    }
  }

  // Analytics Logic
  int get currentStreak {
    int streak = 0;
    final now = _normalizeDate(DateTime.now());
    DateTime checkDate = now;

    if (_streakData[checkDate] == true) {
      streak++;
      checkDate = checkDate.subtract(const Duration(days: 1));
      while (_streakData[checkDate] == true) {
        streak++;
        checkDate = checkDate.subtract(const Duration(days: 1));
      }
    } else {
      // If today is not perfect, check from yesterday
      checkDate = now.subtract(const Duration(days: 1));
      while (_streakData[checkDate] == true) {
        streak++;
        checkDate = checkDate.subtract(const Duration(days: 1));
      }
    }

    return streak;
  }

  int get longestStreak => _longestStreak;

  /// Dynamic 30-day filtering for Perfect Clears
  int get perfectClearsCount {
    final thirtyDaysAgo = DateTime.now().subtract(const Duration(days: 30));
    return historicalLog.where((log) {
      final logDate = DateTime.parse(log['date']);
      return logDate.isAfter(thirtyDaysAgo) && log['isPerfectClear'] == true;
    }).length;
  }

  /// Returns total 3-day reward cycles completed in the last 30 days
  int get streakCyclesLast30Days {
    int totalCycles = 0;
    int currentConsecutive = 0;

    // Check last 30 days in chronological order (from 30 days ago to today)
    for (int i = 30; i >= 0; i--) {
      final date = _normalizeDate(DateTime.now().subtract(Duration(days: i)));
      if (isDayPerfect(date)) {
        currentConsecutive++;
        if (currentConsecutive == 3) {
          totalCycles++;
          currentConsecutive = 0; // Cycle complete
        }
      } else {
        currentConsecutive = 0;
      }
    }

    return totalCycles;
  }

  int get totalPerfectClears => _streakData.values.where((v) => v).length;

  List<HabitModel> get customHabitsList => _customHabitsList;
  List<HabitModel> get activeDailyHabits => _customHabitsList;
  List<GymGateModel> get customGymList => _customGymList;

  void addHabit(HabitModel habit) {
    _customHabitsList.add(habit);
    if (habit.isNotificationEnabled) {
      NotificationService.instance.scheduleHabitNotification(habit);
    }
    _saveData();
    notifyListeners();
  }

  void updateHabit(HabitModel updatedHabit) {
    final index = _customHabitsList.indexWhere((h) => h.id == updatedHabit.id);
    if (index != -1) {
      NotificationService.instance.cancelHabitNotification(
        _customHabitsList[index],
      );
      _customHabitsList[index] = updatedHabit;
      if (updatedHabit.isNotificationEnabled) {
        NotificationService.instance.scheduleHabitNotification(updatedHabit);
      }
      _saveData();
      notifyListeners();
    }
  }

  void deleteHabit(String habitId) {
    final index = _customHabitsList.indexWhere((h) => h.id == habitId);
    if (index != -1) {
      NotificationService.instance.cancelHabitNotification(
        _customHabitsList[index],
      );
      _customHabitsList.removeAt(index);
      _saveData();
      notifyListeners();
    }
  }

  void addGymGate(GymGateModel gate) {
    _customGymList.add(gate);
    notifyListeners();
  }

  bool isHabitCompletedToday(String habitId) {
    final habit = _customHabitsList.firstWhere((h) => h.id == habitId);
    final today = _normalizeDate(DateTime.now());

    // specialized Water Logic: Auto-complete based on End Time
    if (habit.name.toLowerCase().contains('water') || habit.isIntervalHabit) {
      if (habit.endTime != null) {
        final now = DateTime.now();
        final endDateTime = DateTime(
          now.year,
          now.month,
          now.day,
          habit.endTime!.hour,
          habit.endTime!.minute,
        );
        if (now.isAfter(endDateTime)) return true;
      }
      return false; // Water habit is never "Completed" by user action before end time
    }

    return habit.completionDates.any((date) => _normalizeDate(date) == today);
  }

  void incrementWaterIntake(String habitId) {
    final index = _customHabitsList.indexWhere((h) => h.id == habitId);
    if (index != -1) {
      final habit = _customHabitsList[index];
      _customHabitsList[index] = habit.copyWith(
        waterIntake: habit.waterIntake + 1,
      );
      _saveData();
      notifyListeners();
    }
  }

  void toggleHabitCompletion(String habitId, StatsProvider stats) {
    final index = _customHabitsList.indexWhere((h) => h.id == habitId);
    if (index != -1) {
      final habit = _customHabitsList[index];
      final today = _normalizeDate(DateTime.now());
      final isCompleted = habit.completionDates.any(
        (date) => _normalizeDate(date) == today,
      );

      List<DateTime> newDates = List.from(habit.completionDates);
      if (isCompleted) {
        newDates.removeWhere((date) => _normalizeDate(date) == today);
      } else {
        newDates.add(today);
        // Award attributes only on completion
        stats.addAttributeReward(habit.attributeRewards);

        // LOG TO HISTORY (Normal Habits)
        _logHabitToHistory(habit);
      }

      _customHabitsList[index] = habit.copyWith(completionDates: newDates);
      _saveData();
      notifyListeners();
    }
  }

  void _logHabitToHistory(HabitModel habit, {String status = 'completed'}) {
    final todayStr = _normalizeDate(
      DateTime.now(),
    ).toIso8601String().split('T')[0];
    final logEntry = {
      'habitId': habit.id,
      'name': habit.name.toUpperCase(),
      'status': status,
      if (habit.name.toLowerCase().contains('water'))
        'intake': habit.waterIntake,
    };

    _habitHistory.putIfAbsent(todayStr, () => []);

    // Prevent duplicate logs for the same habit on the same day
    _habitHistory[todayStr]!.removeWhere(
      (entry) => entry['habitId'] == habit.id,
    );
    _habitHistory[todayStr]!.add(logEntry);

    _saveHistory();
  }

  Future<void> _saveHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('habit_history_vault', jsonEncode(_habitHistory));
    } catch (e) {
      debugPrint("Error saving habit history: $e");
    }
  }

  Future<void> purgeObsoleteSystemLogs() async {
    final today = _normalizeDate(DateTime.now());
    final keysToRemove = <String>[];

    _habitHistory.forEach((dateKey, logs) {
      try {
        final logDate = DateTime.parse(dateKey);
        if (today.difference(logDate).inDays.abs() > 30) {
          keysToRemove.add(dateKey);
        }
      } catch (e) {
        keysToRemove.add(dateKey); // Remove invalid keys
      }
    });

    if (keysToRemove.isNotEmpty) {
      for (final key in keysToRemove) {
        _habitHistory.remove(key);
      }
      await _saveHistory();
    }
  }

  void _checkWaterHabitCompletion() {
    // This logic auto-logs water habits if their end time has passed
    // but they haven't been logged for "today" yet.
    final now = DateTime.now();
    for (var habit in _customHabitsList) {
      if (habit.name.toLowerCase().contains('water') || habit.isIntervalHabit) {
        if (habit.endTime != null) {
          final endDateTime = DateTime(
            now.year,
            now.month,
            now.day,
            habit.endTime!.hour,
            habit.endTime!.minute,
          );
          if (now.isAfter(endDateTime)) {
            _logHabitToHistory(habit, status: 'end_reached');
          }
        }
      }
    }
  }

  List<Map<String, dynamic>> getLogsForPast30Days() {
    // Flattens the history map into a chronological list
    final List<Map<String, dynamic>> flatLogs = [];
    final sortedKeys = _habitHistory.keys.toList()
      ..sort((a, b) => b.compareTo(a));

    for (var dateKey in sortedKeys) {
      for (var log in _habitHistory[dateKey]!) {
        flatLogs.add({'date': dateKey, ...log});
      }
    }
    return flatLogs;
  }

  List<Map<String, dynamic>> get historicalLog {
    return _streakData.entries.map((e) {
      return LogStorageService.createEntry(e.key, e.value);
    }).toList()..sort(
      (a, b) => DateTime.parse(b['date']).compareTo(DateTime.parse(a['date'])),
    );
  }
}
