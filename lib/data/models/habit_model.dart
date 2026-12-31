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

  // Interval Scheduling Fields
  final bool isIntervalHabit;
  final TimeOfDay? startTime;
  final TimeOfDay? endTime;
  final Duration? reminderInterval;
  final int waterIntake;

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
    this.isIntervalHabit = false,
    this.startTime,
    this.endTime,
    this.reminderInterval,
    this.waterIntake = 0,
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

  static const Object _unset = Object();

  HabitModel copyWith({
    String? name,
    HabitType? type,
    HabitDifficulty? difficulty,
    Object? reminderTime = _unset,
    List<int>? repeatDays,
    IconData? icon,
    int? streak,
    List<DateTime>? completionDates,
    Map<String, int>? attributeRewards,
    bool? isNotificationEnabled,
    bool? isIntervalHabit,
    Object? startTime = _unset,
    Object? endTime = _unset,
    Object? reminderInterval = _unset,
    int? waterIntake,
  }) {
    return HabitModel(
      id: id,
      name: name ?? this.name,
      type: type ?? this.type,
      difficulty: difficulty ?? this.difficulty,
      reminderTime: identical(reminderTime, _unset)
          ? this.reminderTime
          : reminderTime as TimeOfDay?,
      repeatDays: repeatDays ?? this.repeatDays,
      icon: icon ?? this.icon,
      streak: streak ?? this.streak,
      completionDates: completionDates ?? this.completionDates,
      attributeRewards: attributeRewards ?? this.attributeRewards,
      isNotificationEnabled:
          isNotificationEnabled ?? this.isNotificationEnabled,
      isIntervalHabit: isIntervalHabit ?? this.isIntervalHabit,
      startTime: identical(startTime, _unset)
          ? this.startTime
          : startTime as TimeOfDay?,
      endTime: identical(endTime, _unset)
          ? this.endTime
          : endTime as TimeOfDay?,
      reminderInterval: identical(reminderInterval, _unset)
          ? this.reminderInterval
          : reminderInterval as Duration?,
      waterIntake: waterIntake ?? this.waterIntake,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type.index,
      'difficulty': difficulty.index,
      'reminderTime': reminderTime != null
          ? {'hour': reminderTime!.hour, 'minute': reminderTime!.minute}
          : null,
      'repeatDays': repeatDays,
      'icon': icon.codePoint,
      'streak': streak,
      'completionDates': completionDates
          .map((e) => e.toIso8601String())
          .toList(),
      'attributeRewards': attributeRewards,
      'isNotificationEnabled': isNotificationEnabled,
      'isIntervalHabit': isIntervalHabit,
      'startTime': startTime != null
          ? {'hour': startTime!.hour, 'minute': startTime!.minute}
          : null,
      'endTime': endTime != null
          ? {'hour': endTime!.hour, 'minute': endTime!.minute}
          : null,
      'reminderInterval': reminderInterval?.inMinutes,
      'waterIntake': waterIntake,
    };
  }

  factory HabitModel.fromJson(Map<String, dynamic> json) {
    return HabitModel(
      id: json['id'],
      name: json['name'],
      type: HabitType.values[json['type'] ?? 0],
      difficulty: HabitDifficulty.values[json['difficulty'] ?? 1],
      reminderTime: json['reminderTime'] != null
          ? TimeOfDay(
              hour: json['reminderTime']['hour'],
              minute: json['reminderTime']['minute'],
            )
          : null,
      repeatDays: List<int>.from(json['repeatDays'] ?? [1, 2, 3, 4, 5, 6, 7]),
      icon: IconData(json['icon'] ?? 0xe0b7, fontFamily: 'MaterialIcons'),
      streak: json['streak'] ?? 0,
      completionDates: (json['completionDates'] as List? ?? [])
          .map((e) => DateTime.parse(e))
          .toList(),
      attributeRewards: Map<String, int>.from(json['attributeRewards'] ?? {}),
      isNotificationEnabled: json['isNotificationEnabled'] ?? false,
      isIntervalHabit: json['isIntervalHabit'] ?? false,
      startTime: json['startTime'] != null
          ? TimeOfDay(
              hour: json['startTime']['hour'],
              minute: json['startTime']['minute'],
            )
          : null,
      endTime: json['endTime'] != null
          ? TimeOfDay(
              hour: json['endTime']['hour'],
              minute: json['endTime']['minute'],
            )
          : null,
      reminderInterval: json['reminderInterval'] != null
          ? Duration(minutes: json['reminderInterval'])
          : null,
      waterIntake: json['waterIntake'] ?? 0,
    );
  }
}
