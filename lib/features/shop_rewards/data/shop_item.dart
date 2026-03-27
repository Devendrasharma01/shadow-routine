import 'package:flutter/material.dart';

enum ItemCategory { weapon, armor, skill, consumable }

enum ItemRarity { rare, epic, legendary }

class ShopItem {
  final String id;
  final String name;
  final String description;
  final ItemCategory category;
  final ItemRarity rarity;
  final int price;
  final Map<String, int> stats; // e.g., {'ATK': 500, 'VIT': 20}
  final String imageUrl;
  final int? minLevel;

  ShopItem({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.rarity,
    required this.price,
    required this.stats,
    this.imageUrl = '',
    this.minLevel,
  });

  Color get rarityColor {
    switch (rarity) {
      case ItemRarity.rare:
        return const Color(0xFF00D1FF); // Cyan
      case ItemRarity.epic:
        return const Color(0xFFB44BFF); // Purple
      case ItemRarity.legendary:
        return const Color(0xFFFFD700); // Gold
    }
  }
}
