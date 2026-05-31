import 'package:flutter/material.dart';

class GymGateModel {
  final String id;
  final String rank;
  final String title;
  final String description;
  final String reward;
  final Color color;
  final bool isMenacing;

  GymGateModel({
    required this.id,
    required this.rank,
    required this.title,
    required this.description,
    required this.reward,
    required this.color,
    this.isMenacing = false,
  });
}
