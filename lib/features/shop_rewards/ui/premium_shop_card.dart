import 'dart:ui';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/mana_crystal_icon.dart';
import '../data/shop_item.dart';
import '../../../core/providers/player_data_manager.dart';

class PremiumShopCard extends StatelessWidget {
  final ShopItem item;
  final PlayerDataManager playerData;
  final VoidCallback onTap;

  const PremiumShopCard({
    super.key,
    required this.item,
    required this.playerData,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isOwned = playerData.isItemOwned(item.id);
    final isLocked = item.minLevel != null && playerData.level < item.minLevel!;
    final canAfford = playerData.canAfford(item.price);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: item.rarityColor.withAlpha(150),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: item.rarityColor.withAlpha(30),
              blurRadius: 15,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Image Container with Badge
            Stack(
              children: [
                Container(
                  height:
                      200, // Slightly increased container height for better presence
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(11),
                    ),
                    gradient: RadialGradient(
                      colors: [
                        AppColors.purple.withAlpha(50),
                        Colors.transparent,
                      ],
                      radius: 0.8,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(11),
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Subtle Particle Effect
                        ...List.generate(15, (index) {
                          final double top = (index * 17) % 200;
                          final double left = (index * 31) % 400;
                          return Positioned(
                            top: top,
                            left: left,
                            child: Container(
                              width: 2,
                              height: 2,
                              decoration: BoxDecoration(
                                color: AppColors.purple.withAlpha(100),
                                shape: BoxShape.circle,
                              ),
                            ),
                          );
                        }),
                        // Item Image
                        Padding(
                          padding: const EdgeInsets.all(
                            8.0,
                          ), // Reduced padding to make image larger
                          child: item.imageUrl.isNotEmpty
                              ? Transform.rotate(
                                  angle: item.id == 'vulcans_rage'
                                      ? math.pi
                                      : 0,
                                  child: Image.asset(
                                    item.imageUrl,
                                    fit: BoxFit.contain,
                                    errorBuilder:
                                        (context, error, stackTrace) => Icon(
                                          Icons.broken_image,
                                          color: item.rarityColor,
                                          size: 80,
                                        ),
                                  ),
                                )
                              : Icon(
                                  _getCategoryIcon(item.category),
                                  color: item.rarityColor,
                                  size: 100,
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Legendary Badge
                Positioned(
                  top: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withAlpha(200),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: item.rarityColor, width: 1.5),
                      boxShadow: [
                        BoxShadow(
                          color: item.rarityColor.withAlpha(100),
                          blurRadius: 5,
                        ),
                      ],
                    ),
                    child: Text(
                      item.rarity.name.toUpperCase(),
                      style: TextStyle(
                        color: item.rarityColor,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // 2. Details Section
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name.toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  if (item.stats.isNotEmpty)
                    Text(
                      item.stats.entries
                          .map((e) => '${e.key} +${e.value}')
                          .join(' | '),
                      style: const TextStyle(
                        color: AppColors.purple,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        shadows: [
                          Shadow(color: AppColors.purple, blurRadius: 8),
                        ],
                      ),
                    ),
                ],
              ),
            ),

            // 3. Dynamic Action Buttons
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(5),
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(12),
                ),
              ),
              child: Row(
                children: [
                  // Price Tag
                  Expanded(
                    child: Row(
                      children: [
                        const ManaCrystalIcon(size: 24),
                        const SizedBox(width: 8),
                        Text(
                          _formatPrice(item.price),
                          style: const TextStyle(
                            color: AppColors.gold,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Action Button
                  _buildActionButton(isOwned, isLocked, canAfford),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(bool isOwned, bool isLocked, bool canAfford) {
    if (isOwned) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withAlpha(20),
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: Colors.white38),
        ),
        child: const Text(
          'OWNED',
          style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold),
        ),
      );
    }

    if (isLocked) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.red.withAlpha(40),
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: Colors.redAccent),
        ),
        child: const Row(
          children: [
            Icon(Icons.lock_outline, color: Colors.redAccent, size: 16),
            SizedBox(width: 6),
            Text(
              'LOCKED',
              style: TextStyle(
                color: Colors.redAccent,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.cyan, Color(0xFF0088AA)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(4),
        boxShadow: [
          BoxShadow(
            color: AppColors.cyan.withAlpha(100),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: const Text(
        'PURCHASE',
        style: TextStyle(
          color: Colors.black,
          fontWeight: FontWeight.w900,
          letterSpacing: 1,
        ),
      ),
    );
  }

  String _formatPrice(int price) {
    return price.toString().replaceAllMapped(
      RegExp(r"(\d{1,3})(?=(\d{3})+(?!\d))"),
      (Match m) => "${m[1]},",
    );
  }

  IconData _getCategoryIcon(ItemCategory category) {
    switch (category) {
      case ItemCategory.weapon:
        return Icons.colorize;
      case ItemCategory.armor:
        return Icons.shield;
      case ItemCategory.skill:
        return Icons.auto_fix_high;
      case ItemCategory.consumable:
        return Icons.local_pharmacy;
    }
  }
}
