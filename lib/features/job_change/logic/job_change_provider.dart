import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum JobQuestStatus { notAvailable, available, inProgress, completed, failed }

class JobChangeProvider with ChangeNotifier {
  JobQuestStatus _status = JobQuestStatus.notAvailable;
  DateTime? _startTime;
  Timer? _countdownTimer;
  Duration _remainingTime = Duration.zero;

  // Quest Requirements (Example: tasks completed)
  final int _requiredTasks = 20; // Double the normal amount
  int _currentTasks = 0;

  JobQuestStatus get status => _status;
  DateTime? get startTime => _startTime;
  Duration get remainingTime => _remainingTime;
  int get requiredTasks => _requiredTasks;
  int get currentTasks => _currentTasks;

  double get questProgress => (_currentTasks / _requiredTasks).clamp(0.0, 1.0);

  JobChangeProvider() {
    _loadState();
  }

  Future<void> _loadState() async {
    final prefs = await SharedPreferences.getInstance();
    final statusIndex = prefs.getInt('job_quest_status') ?? 0;
    _status = JobQuestStatus.values[statusIndex];

    final startTimeStr = prefs.getString('job_quest_start_time');
    if (startTimeStr != null) {
      _startTime = DateTime.parse(startTimeStr);
      _startTimer();
    }

    _currentTasks = prefs.getInt('job_quest_current_tasks') ?? 0;
    notifyListeners();
  }

  Future<void> _saveState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('job_quest_status', _status.index);
    if (_startTime != null) {
      await prefs.setString(
        'job_quest_start_time',
        _startTime!.toIso8601String(),
      );
    }
    await prefs.setInt('job_quest_current_tasks', _currentTasks);
  }

  void checkAvailability(int level) {
    if (_status == JobQuestStatus.notAvailable && level >= 40) {
      _status = JobQuestStatus.available;
      _saveState();
      notifyListeners();
    }
  }

  void startQuest() {
    if (_status == JobQuestStatus.available) {
      _status = JobQuestStatus.inProgress;
      _startTime = DateTime.now();
      _currentTasks = 0;
      _startTimer();
      _saveState();
      notifyListeners();
    }
  }

  void _startTimer() {
    _countdownTimer?.cancel();
    _updateRemainingTime();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _updateRemainingTime();
      if (_remainingTime.isNegative || _remainingTime == Duration.zero) {
        _handleQuestTimeout();
      }
    });
  }

  void _updateRemainingTime() {
    if (_startTime == null) return;
    final endTime = _startTime!.add(const Duration(hours: 72));
    _remainingTime = endTime.difference(DateTime.now());
    notifyListeners();
  }

  void _handleQuestTimeout() {
    _countdownTimer?.cancel();
    if (_currentTasks >= _requiredTasks) {
      _status = JobQuestStatus.completed;
    } else {
      _status = JobQuestStatus.failed;
    }
    _saveState();
    notifyListeners();
  }

  void incrementProgress() {
    if (_status == JobQuestStatus.inProgress) {
      _currentTasks++;
      if (_currentTasks >= _requiredTasks) {
        // Quest can either auto-complete or wait for timer
        // For dynamic UI, we might wait for user to finish or timer to end
      }
      _saveState();
      notifyListeners();
    }
  }

  void completeQuest() {
    _status = JobQuestStatus.completed;
    _countdownTimer?.cancel();
    _saveState();
    notifyListeners();
  }

  void resetQuest() {
    _status = JobQuestStatus.available;
    _startTime = null;
    _currentTasks = 0;
    _countdownTimer?.cancel();
    _saveState();
    notifyListeners();
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }
}
