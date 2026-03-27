import 'package:flutter/material.dart';

class StatsProvider with ChangeNotifier {
  int _strength = 18;
  int _vitality = 13;
  int _agility = 15;
  int _intelligence = 11;
  int _sense = 10;

  int _availablePoints = 5; // Initial points for testing

  int get strength => _strength;
  int get vitality => _vitality;
  int get agility => _agility;
  int get intelligence => _intelligence;
  int get sense => _sense;
  int get availablePoints => _availablePoints;

  void incrementStat(String statName) {
    if (_availablePoints <= 0) return;

    switch (statName.toUpperCase()) {
      case 'STR':
        _strength++;
        break;
      case 'VIT':
        _vitality++;
        break;
      case 'AGI':
        _agility++;
        break;
      case 'INT':
        _intelligence++;
        break;
      case 'SEN':
        _sense++;
        break;
      default:
        return;
    }
    _availablePoints--;
    notifyListeners();
  }

  void addPoints(int points) {
    _availablePoints += points;
    notifyListeners();
  }
}
