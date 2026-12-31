import 'dart:async';
import 'package:flutter/material.dart';

enum RestTimerStatus { idle, running, completed }

class WorkoutRestProvider with ChangeNotifier {
  int _secondsRemaining = 0;
  RestTimerStatus _status = RestTimerStatus.idle;

  int get secondsRemaining => _secondsRemaining;
  RestTimerStatus get status => _status;
  bool get isActive => _status == RestTimerStatus.running;
  bool get isCompleted => _status == RestTimerStatus.completed;
  bool get isIdle => _status == RestTimerStatus.idle;

  Timer? _timer;

  void startRest(int seconds) {
    _timer?.cancel();
    _timer = null;

    if (seconds <= 0) {
      _secondsRemaining = 0;
      _status = RestTimerStatus.completed;
      notifyListeners();
      return;
    }

    _secondsRemaining = seconds;
    _status = RestTimerStatus.running;
    notifyListeners();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 1) {
        _secondsRemaining--;
        notifyListeners();
      } else {
        timer.cancel();
        _timer = null;
        _secondsRemaining = 0;
        _status = RestTimerStatus.completed;
        notifyListeners();
      }
    });
  }

  void stopRest() {
    if (_timer == null &&
        _secondsRemaining == 0 &&
        _status == RestTimerStatus.idle) {
      return;
    }
    _timer?.cancel();
    _timer = null;
    _secondsRemaining = 0;
    _status = RestTimerStatus.idle;
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
