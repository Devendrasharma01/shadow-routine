import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum JobQuestStatus { inactive, active, completed, failed }

class JobQuestProvider with ChangeNotifier {
  JobQuestStatus _status = JobQuestStatus.inactive;
  DateTime? _endTime;
  Timer? _timer;
  Duration _remainingTime = Duration.zero;

  JobQuestStatus get status => _status;
  Duration get remainingTime => _remainingTime;
  bool get isQuestActive => _status == JobQuestStatus.active;

  JobQuestProvider() {
    _loadQuestState();
  }

  Future<void> _loadQuestState() async {
    final prefs = await SharedPreferences.getInstance();
    final statusIndex = prefs.getInt('job_quest_status') ?? 0;
    _status = JobQuestStatus.values[statusIndex];

    final endTimeStr = prefs.getString('job_quest_end_time');
    if (endTimeStr != null) {
      _endTime = DateTime.parse(endTimeStr);
      if (_status == JobQuestStatus.active) {
        _startTimer();
      }
    }
    notifyListeners();
  }

  void startQuest() async {
    _status = JobQuestStatus.active;
    _endTime = DateTime.now().add(const Duration(hours: 72));

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('job_quest_status', _status.index);
    await prefs.setString('job_quest_end_time', _endTime!.toIso8601String());

    _startTimer();
    notifyListeners();
  }

  void _startTimer() {
    _timer?.cancel();
    _updateRemainingTime();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _updateRemainingTime();
    });
  }

  void _updateRemainingTime() {
    if (_endTime == null) return;
    final now = DateTime.now();
    if (now.isAfter(_endTime!)) {
      _timer?.cancel();
      _remainingTime = Duration.zero;
      _status = JobQuestStatus.failed;
      _saveStatus();
    } else {
      _remainingTime = _endTime!.difference(now);
    }
    notifyListeners();
  }

  Future<void> _saveStatus() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('job_quest_status', _status.index);
  }

  void completeQuest() async {
    _status = JobQuestStatus.completed;
    _timer?.cancel();
    _saveStatus();
    notifyListeners();
  }

  void resetQuest() async {
    _status = JobQuestStatus.inactive;
    _endTime = null;
    _timer?.cancel();
    _remainingTime = Duration.zero;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('job_quest_status');
    await prefs.remove('job_quest_end_time');
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
