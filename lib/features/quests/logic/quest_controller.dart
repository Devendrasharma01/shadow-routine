import 'dart:async';
import 'package:flutter/material.dart';

enum QuestStatus { inactive, active, readyToClaim, completed }

class QuestState {
  QuestStatus status;
  int secondsRemaining;
  Timer? timer;

  QuestState({
    this.status = QuestStatus.inactive,
    this.secondsRemaining = 0,
    this.timer,
  });
}

class QuestController with ChangeNotifier {
  // Set this to true to convert all 10-minute timers to 10 seconds for testing
  bool isTestMode = true;

  final Map<String, QuestState> _questStates = {};

  QuestStatus getStatus(String questId) =>
      _questStates[questId]?.status ?? QuestStatus.inactive;

  int getSecondsRemaining(String questId) =>
      _questStates[questId]?.secondsRemaining ?? 0;

  String getTimerString(String questId) {
    int totalSeconds = getSecondsRemaining(questId);
    int minutes = totalSeconds ~/ 60;
    int seconds = totalSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  void startQuest(String questId, int durationInMinutes) {
    if (getStatus(questId) != QuestStatus.inactive) return;

    // Convert minutes to seconds, adjusting for Test Mode
    int durationInSeconds = isTestMode
        ? durationInMinutes
        : (durationInMinutes * 60);

    _questStates[questId] = QuestState(
      status: QuestStatus.active,
      secondsRemaining: durationInSeconds,
    );
    notifyListeners();

    _questStates[questId]?.timer = Timer.periodic(const Duration(seconds: 1), (
      timer,
    ) {
      final state = _questStates[questId];
      if (state != null) {
        if (state.secondsRemaining > 0) {
          state.secondsRemaining--;
          notifyListeners();
        } else {
          timer.cancel();
          state.status = QuestStatus.readyToClaim;
          notifyListeners();
        }
      }
    });
  }

  void claimReward(String questId) {
    final state = _questStates[questId];
    if (state != null && state.status == QuestStatus.readyToClaim) {
      state.status = QuestStatus.completed;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    for (var state in _questStates.values) {
      state.timer?.cancel();
    }
    super.dispose();
  }
}
