import 'package:flutter/material.dart';

class HunterClass {
  final String id;
  final String name;
  final String focus;
  final IconData icon;
  final int strBoost;
  final int vitBoost;
  final int agiBoost;
  final int intBoost;

  const HunterClass({
    required this.id,
    required this.name,
    required this.focus,
    required this.icon,
    required this.strBoost,
    required this.vitBoost,
    required this.agiBoost,
    required this.intBoost,
  });

  /// Exact 6 starting classes shared across registration and profile screens.
  static const List<HunterClass> all = [
    HunterClass(
      id: 'TANK',
      name: 'Tank',
      focus: 'Heavy Strength / Defense',
      icon: Icons.shield_outlined,
      strBoost: 15,
      vitBoost: 15,
      agiBoost: 2,
      intBoost: 2,
    ),
    HunterClass(
      id: 'ASSASSIN',
      name: 'Assassin',
      focus: 'Speed / HIIT',
      icon: Icons.flash_on_outlined,
      strBoost: 5,
      vitBoost: 5,
      agiBoost: 20,
      intBoost: 2,
    ),
    HunterClass(
      id: 'FIGHTER',
      name: 'Fighter',
      focus: 'Power / Endurance',
      icon: Icons.sports_mma_outlined,
      strBoost: 10,
      vitBoost: 10,
      agiBoost: 10,
      intBoost: 2,
    ),
    HunterClass(
      id: 'MAGE',
      name: 'Mage',
      focus: 'Focus / Mental Mastery',
      icon: Icons.auto_awesome,
      strBoost: 2,
      vitBoost: 2,
      agiBoost: 5,
      intBoost: 25,
    ),
    HunterClass(
      id: 'RANGER',
      name: 'Ranger',
      focus: 'Precision / Agility',
      icon: Icons.track_changes,
      strBoost: 5,
      vitBoost: 10,
      agiBoost: 15,
      intBoost: 2,
    ),
    HunterClass(
      id: 'HEALER',
      name: 'Healer',
      focus: 'Recovery / Vitality',
      icon: Icons.favorite_outline,
      strBoost: 2,
      vitBoost: 20,
      agiBoost: 2,
      intBoost: 10,
    ),
  ];

  static HunterClass? fromId(String id) {
    final normalized = id.trim().toUpperCase();
    for (final hunterClass in all) {
      if (hunterClass.id == normalized) return hunterClass;
    }
    return null;
  }
}
