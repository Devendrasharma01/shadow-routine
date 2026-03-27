import 'package:flutter/material.dart';

class GlobalStateProvider with ChangeNotifier {
  int _totalStatPoints = 0;

  int get totalStatPoints => _totalStatPoints;

  void addStatPoint() {
    _totalStatPoints++;
    notifyListeners();
  }
}
