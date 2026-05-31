import 'package:flutter/material.dart';

class QuestModel {
  final String id;
  final String title;
  final String subtitle;
  final String goal;
  final String description;
  final IconData icon;
  final Color glowColor;
  final List<Color> barGradient;
  final int statReward;
  final double initialProgress;
  final String progressText;
  final int durationSeconds;
  bool isCompleted;

  QuestModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.goal,
    required this.description,
    required this.icon,
    required this.glowColor,
    required this.barGradient,
    this.statReward = 1,
    this.initialProgress = 0.0,
    required this.progressText,
    this.durationSeconds = 600, // 10 minutes
    this.isCompleted = false,
  });

  Map<String, dynamic> toJson() => {'id': id, 'isCompleted': isCompleted};

  factory QuestModel.fromJson(Map<String, dynamic> json) {
    // Note: We only need id and isCompleted for state persistence
    // The rest of the quest data is typically loaded from a static list
    return QuestModel(
      id: json['id'],
      title: '', // Placeholder, will be mapped to static list
      subtitle: '',
      goal: '',
      description: '',
      icon: Icons.help,
      glowColor: Colors.transparent,
      barGradient: [],
      progressText: '',
      isCompleted: json['isCompleted'] ?? false,
    );
  }
}
