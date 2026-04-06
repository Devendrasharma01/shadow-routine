import 'dart:ui';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/player_data_manager.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/mana_crystal_icon.dart';
import '../data/shop_item.dart';
import '../data/shop_repository.dart';
import 'item_details_modal.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  ItemCategory _selectedCategory = ItemCategory.weapon;

  void _showItemDetails(
    BuildContext context,
    ShopItem item,
    PlayerDataManager playerData,
  ) {
    final isOwned = playerData.isItemOwned(item.id);

    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Item Details',
      barrierColor: Colors.black.withValues(alpha: 0.75),
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, anim1, anim2) {
        return ItemDetailsModal(
          item: item,
          isShopContext: true,
          onAction: isOwned
              ? null
              : () {
                  if (playerData.canAfford(item.price)) {
                    playerData.purchaseItem(
                      item.id,
                      item.category.name,
                      item.stats,
                      item.price,
                    );
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Purchased ${item.name}!'),
                        backgroundColor: AppColors.gold,
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Not enough Mana Crystals!'),
                        backgroundColor: AppColors.red,
                      ),
                    );
                  }
                },
          onClose: () => Navigator.pop(context),
        );
      },
      transitionBuilder: (context, anim1, anim2, child) {
        return FadeTransition(
          opacity: anim1,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.9, end: 1.0).animate(
              CurvedAnimation(parent: anim1, curve: Curves.easeOutBack),
            ),
            child: child,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final playerData = context.watch<PlayerDataManager>();
    final filteredItems = ShopRepository.items
        .where((item) => item.category == _selectedCategory)
        .toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Hexagonal Grid Background
          Positioned.fill(child: CustomPaint(painter: HexagonGridPainter())),

          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(playerData.manaCrystals),
                const SizedBox(height: 20),
                _buildCategoryTabs(),
                const SizedBox(height: 10),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    itemCount: filteredItems.length,
                    itemBuilder: (context, index) {
                      return _buildItemCard(filteredItems[index], playerData);
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(int manaCrystals) {
    const neonBlue = Color(0xFF00E5FF);
    final mcString = manaCrystals.toString().replaceAllMapped(
      RegExp(r"(\d{1,3})(?=(\d{3})+(?!\d))"),
      (Match m) => "${m[1]},",
    );

    // Responsive Font Size: decrease if MC value is more than 7 digits
    final double mcFontSize = manaCrystals.toString().length > 7 ? 13 : 16;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Header Layout Refactor: SYSTEM SHOP Text with priority and auto-scaling
          Expanded(
            flex: 3,
            child: Align(
              alignment: Alignment.centerLeft,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: const Text(
                  'SYSTEM SHOP',
                  style: TextStyle(
                    color: AppColors.cyan,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                    shadows: [Shadow(color: AppColors.cyan, blurRadius: 10)],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          // Mana Crystal Counter with Flexible constraint and auto-scaling
          Flexible(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.black.withAlpha(127),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: neonBlue.withAlpha(127)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const ManaCrystalIcon(size: 22),
                  const SizedBox(width: 8),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '$mcString MC',
                        style: TextStyle(
                          color: neonBlue,
                          fontWeight: FontWeight.bold,
                          fontSize: mcFontSize,
                          shadows: const [
                            Shadow(color: neonBlue, blurRadius: 5),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryTabs() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: ItemCategory.values.map((category) {
          final isSelected = _selectedCategory == category;
          return Padding(
            padding: const EdgeInsets.only(right: 10),
            child: GestureDetector(
              onTap: () => setState(() => _selectedCategory = category),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.cyan.withAlpha(51)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(5),
                  border: Border.all(
                    color: isSelected ? AppColors.cyan : Colors.white24,
                    width: 1.5,
                  ),
                ),
                child: Text(
                  category.name.toUpperCase(),
                  style: TextStyle(
                    color: isSelected ? AppColors.cyan : Colors.white70,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildItemCard(ShopItem item, PlayerDataManager playerData) {
    final isOwned = playerData.isItemOwned(item.id);
    final canAfford = playerData.canAfford(item.price);
    final isLocked = item.minLevel != null && playerData.level < item.minLevel!;
    const neonBlue = Color(0xFF00E5FF);

    return GestureDetector(
      onTap: () => _showItemDetails(context, item, playerData),
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: item.rarityColor.withAlpha(25),
              blurRadius: 10,
              spreadRadius: 2,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(15),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(12),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.white.withAlpha(25)),
              ),
              child: Row(
                children: [
                  // Item Image Placeholder with Glow
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: AppColors.cardBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: item.rarityColor.withAlpha(127),
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: item.rarityColor.withAlpha(76),
                          blurRadius: 8,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                    child: Center(
                      child: Icon(
                        _getCategoryIcon(item.category),
                        color: item.rarityColor,
                        size: 40,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Item Details
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (item.stats.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              item.stats.entries
                                  .map((e) => '${e.key} +${e.value}')
                                  .join(', '),
                              style: const TextStyle(
                                color: AppColors.cyan,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        const SizedBox(height: 4),
                        Text(
                          item.description,
                          style: const TextStyle(
                            color: Colors.white60,
                            fontSize: 12,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${item.price.toString().replaceAllMapped(RegExp(r"(\d{1,3})(?=(\d{3})+(?!\d))"), (Match m) => "${m[1]},")} MC',
                              style: const TextStyle(
                                color: neonBlue,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                shadows: [
                                  Shadow(color: neonBlue, blurRadius: 5),
                                ],
                              ),
                            ),
                            _buildPurchaseButton(
                              item,
                              isOwned,
                              canAfford,
                              isLocked,
                              playerData,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPurchaseButton(
    ShopItem item,
    bool isOwned,
    bool canAfford,
    bool isLocked,
    PlayerDataManager playerData,
  ) {
    String label = 'PURCHASE';
    Color btnColor = const Color(0xFF00E5FF);
    IconData? icon;

    if (isOwned) {
      label = 'OWNED';
      btnColor = Colors.grey;
    } else if (isLocked) {
      label = 'LOCKED';
      btnColor = Colors.redAccent;
      icon = Icons.lock;
    } else if (!canAfford) {
      btnColor = Colors.white24;
    }

    return ElevatedButton(
      onPressed: (isOwned || isLocked || !canAfford)
          ? null
          : () => _showItemDetails(context, item, playerData),
      style: ElevatedButton.styleFrom(
        backgroundColor: btnColor,
        foregroundColor: Colors.black,
        disabledBackgroundColor: btnColor.withAlpha(76),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
        minimumSize: const Size(100, 36),
        shadowColor: btnColor,
        elevation: isOwned || isLocked || !canAfford ? 0 : 8,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 16, color: Colors.white70),
            const SizedBox(width: 4),
          ],
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  IconData _getCategoryIcon(ItemCategory category) {
    switch (category) {
      case ItemCategory.weapon:
        return Icons.colorize; // Representing a dagger/sword
      case ItemCategory.armor:
        return Icons.shield;
      case ItemCategory.skill:
        return Icons.auto_fix_high;
      case ItemCategory.consumable:
        return Icons.local_pharmacy;
    }
  }
}

class HexagonGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withAlpha(12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    const double radius = 30;
    final double hexWidth = radius * math.sqrt(3);
    final double hexHeight = radius * 2;

    for (double y = 0; y < size.height + hexHeight; y += hexHeight * 0.75) {
      for (double x = 0; x < size.width + hexWidth; x += hexWidth) {
        double xOffset = (y / (hexHeight * 0.75)).floor() % 2 == 0
            ? 0
            : hexWidth / 2;
        _drawHexagon(canvas, Offset(x + xOffset, y), radius, paint);
      }
    }
  }

  void _drawHexagon(Canvas canvas, Offset center, double radius, Paint paint) {
    final path = Path();
    for (int i = 0; i < 6; i++) {
      double angle = (i * 60 - 30) * math.pi / 180;
      double x = center.dx + radius * math.cos(angle);
      double y = center.dy + radius * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
