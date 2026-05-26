import 'dart:async';
import 'package:flutter/material.dart';
import '../../settings/logic/settings_provider.dart';

enum QuestState { initial, running, finished, completed }

class QuestTimerData {
  int secondsRemaining;
  QuestState state;
  Timer? timer;

  QuestTimerData({
    this.secondsRemaining = 600,
    this.state = QuestState.initial,
  });
}

class QuestTimerProvider with ChangeNotifier {
  final Map<String, QuestTimerData> _quests = {};
  SettingsProvider? _settingsProvider;

  // Logic Fix: Track if any quest is currently active
  bool _isAnyQuestActive = false;
  bool get isAnyQuestActive => _isAnyQuestActive;

  int get completedQuestsCount =>
      _quests.values.where((q) => q.state == QuestState.completed).length;

  // Update settings provider reference
  void updateSettings(SettingsProvider settings) {
    _settingsProvider = settings;
  }

  QuestTimerData _getOrInitQuest(String questId) {
    return _quests.putIfAbsent(questId, () => QuestTimerData());
  }

  int getSecondsRemaining(String questId) =>
      _getOrInitQuest(questId).secondsRemaining;
  QuestState getQuestState(String questId) => _getOrInitQuest(questId).state;

  String getTimerText(String questId) {
    final data = _getOrInitQuest(questId);
    if (data.state == QuestState.finished) return 'READY';
    if (data.state == QuestState.completed) return 'COMPLETED';

    final minutes = (data.secondsRemaining / 60).floor().toString().padLeft(
      2,
      '0',
    );
    final seconds = (data.secondsRemaining % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  void startQuest(String questId, {int durationSeconds = 600}) {
    // Only allow starting if no other quest is active
    if (_isAnyQuestActive) return;

    final data = _getOrInitQuest(questId);
    if (data.state != QuestState.initial) return;

    // Debug Mode logic: Use 2 seconds if debug mode is ON
    int actualDuration = (_settingsProvider?.debugMode ?? false)
        ? 2
        : durationSeconds;

    _isAnyQuestActive = true;
    data.state = QuestState.running;
    data.secondsRemaining = actualDuration;
    notifyListeners();

    data.timer?.cancel();
    data.timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (data.secondsRemaining > 0) {
        data.secondsRemaining--;
        notifyListeners();
      } else {
        data.state = QuestState.finished;
        timer.cancel();
        notifyListeners();
      }
    });
  }

  void markAsCompleted(String questId) {
    final data = _getOrInitQuest(questId);
    if (data.state == QuestState.finished) {
      data.state = QuestState.completed;
      // Allow starting new quests again
      _isAnyQuestActive = false;
      notifyListeners();
    }
  }
}
