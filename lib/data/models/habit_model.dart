import 'package:flutter/material.dart';

enum HabitDifficulty { easy, normal, hard, boss }

enum HabitType { daily, weekly, streak, goalBased }

class HabitModel {
  final String id;
  final String name;
  final HabitType type;
  final HabitDifficulty difficulty;
  final TimeOfDay? reminderTime;
  final List<int> repeatDays; // 1-7 (Mon-Sun)
  final IconData icon;
  final int streak;
  final List<DateTime> completionDates;
  final Map<String, int> attributeRewards;
  final bool isNotificationEnabled;

  HabitModel({
    required this.id,
    required this.name,
    this.type = HabitType.daily,
    this.difficulty = HabitDifficulty.normal,
    this.reminderTime,
    this.repeatDays = const [1, 2, 3, 4, 5, 6, 7],
    this.icon = Icons.auto_awesome,
    this.streak = 0,
    this.completionDates = const [],
    this.attributeRewards = const {},
    this.isNotificationEnabled = false,
  });

  Color get glowColor {
    switch (difficulty) {
      case HabitDifficulty.easy:
        return const Color(0xFF00FF94); // Neon Green
      case HabitDifficulty.normal:
        return const Color(0xFF00D1FF); // Neon Blue
      case HabitDifficulty.hard:
        return const Color(0xFFFF4B6B); // Neon Red
      case HabitDifficulty.boss:
        return const Color(0xFFB44BFF); // Neon Purple
    }
  }

  HabitModel copyWith({
    String? name,
    HabitType? type,
    HabitDifficulty? difficulty,
    TimeOfDay? reminderTime,
    List<int>? repeatDays,
    IconData? icon,
    int? streak,
    List<DateTime>? completionDates,
    Map<String, int>? attributeRewards,
    bool? isNotificationEnabled,
  }) {
    return HabitModel(
      id: id,
      name: name ?? this.name,
      type: type ?? this.type,
      difficulty: difficulty ?? this.difficulty,
      reminderTime: reminderTime ?? this.reminderTime,
      repeatDays: repeatDays ?? this.repeatDays,
      icon: icon ?? this.icon,
      streak: streak ?? this.streak,
      completionDates: completionDates ?? this.completionDates,
      attributeRewards: attributeRewards ?? this.attributeRewards,
      isNotificationEnabled:
          isNotificationEnabled ?? this.isNotificationEnabled,
    );
  }
}
