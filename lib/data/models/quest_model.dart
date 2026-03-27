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
  });
}
