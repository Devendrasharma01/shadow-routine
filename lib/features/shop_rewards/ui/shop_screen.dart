import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/player_data_manager.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/mana_crystal_icon.dart';
import '../data/shop_item.dart';
import '../data/shop_repository.dart';
import 'item_details_modal.dart';
import 'premium_shop_card.dart';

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
      barrierColor: Colors.black.withAlpha(191),
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, anim1, anim2) {
        return ItemDetailsModal(
          item: item,
          isShopContext: true,
          onAction: isOwned
              ? null
              : () {
                  if (playerData.purchaseItem(item)) {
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
                      final item = filteredItems[index];
                      return PremiumShopCard(
                        item: item,
                        playerData: playerData,
                        onTap: () =>
                            _showItemDetails(context, item, playerData),
                      );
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

    final double mcFontSize = manaCrystals.toString().length > 7 ? 13 : 16;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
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
