import 'dart:ui';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../data/shop_item.dart';
import '../../../core/widgets/mana_crystal_icon.dart';

class ItemDetailsModal extends StatelessWidget {
  final ShopItem item;
  final VoidCallback? onAction;
  final VoidCallback onClose;
  final bool isShopContext;
  final bool isEquipped;

  const ItemDetailsModal({
    super.key,
    required this.item,
    this.onAction,
    required this.onClose,
    this.isShopContext = true,
    this.isEquipped = false,
  });

  @override
  Widget build(BuildContext context) {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
      child: Material(
        type: MaterialType.transparency,
        child: Container(
          color: Colors.black.withValues(alpha: 0.7),
          child: Center(
            child: SingleChildScrollView(
              child: Container(
                margin: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 40,
                ),
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.cyan.withValues(alpha: 0.5),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.cyan.withValues(alpha: 0.2),
                      blurRadius: 30,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    _buildCornerAccent(top: 0, left: 0, rotation: 0),
                    _buildCornerAccent(top: 0, right: 0, rotation: 1.57),
                    _buildCornerAccent(bottom: 0, left: 0, rotation: 4.71),
                    _buildCornerAccent(bottom: 0, right: 0, rotation: 3.14),

                    Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Align(
                            alignment: Alignment.topRight,
                            child: GestureDetector(
                              onTap: onClose,
                              child: const Icon(
                                Icons.close,
                                color: AppColors.textDim,
                                size: 24,
                              ),
                            ),
                          ),

                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              "${item.name.toUpperCase()} - ITEM DETAILS",
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: AppColors.cyan,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.5,
                                shadows: [
                                  Shadow(color: AppColors.cyan, blurRadius: 10),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            "OFFERED BY: SYSTEM SHOP",
                            style: TextStyle(
                              color: Colors.white38,
                              fontSize: 8,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.2,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            "ITEM CLASS: ${item.rarity.name.toUpperCase()} | TYPE: ${item.category.name.toUpperCase()}",
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1,
                            ),
                          ),

                          const SizedBox(height: 24),

                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: item.rarityColor.withValues(alpha: 0.5),
                                width: 2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: item.rarityColor.withValues(
                                    alpha: 0.3,
                                  ),
                                  blurRadius: 20,
                                ),
                              ],
                            ),
                            child: item.imageUrl.isNotEmpty
                                ? Transform.rotate(
                                    angle: item.id == 'vulcans_rage'
                                        ? math.pi
                                        : 0,
                                    child: Image.asset(
                                      item.imageUrl,
                                      width: 80,
                                      height: 80,
                                      fit: BoxFit.contain,
                                    ),
                                  )
                                : Icon(
                                    _getCategoryIcon(item.category),
                                    color: item.rarityColor,
                                    size: 56,
                                  ),
                          ),

                          const SizedBox(height: 24),

                          const Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              "DESCRIPTION",
                              style: TextStyle(
                                color: AppColors.textDim,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 2,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              item.description,
                              style: const TextStyle(
                                color: AppColors.textMain,
                                fontSize: 13,
                                height: 1.5,
                              ),
                            ),
                          ),

                          const SizedBox(height: 20),

                          if (item.stats.isNotEmpty) ...[
                            const Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                "STATS INCREASE & BUFFS",
                                style: TextStyle(
                                  color: AppColors.cyan,
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.5,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            ...item.stats.entries.map(
                              (e) => Padding(
                                padding: const EdgeInsets.only(bottom: 8.0),
                                child: _buildStatProgressionRow(
                                  e.key,
                                  "BASE",
                                  "+${e.value}",
                                ),
                              ),
                            ),
                          ],

                          if (isShopContext) ...[
                            const SizedBox(height: 24),
                            const Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                "ITEM COST",
                                style: TextStyle(
                                  color: AppColors.cyan,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.5,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.3),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: AppColors.gold.withValues(alpha: 0.3),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const ManaCrystalIcon(size: 20),
                                  const SizedBox(width: 10),
                                  Text(
                                    "${item.price} Mana Crystals",
                                    style: const TextStyle(
                                      color: AppColors.gold,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      shadows: [
                                        Shadow(
                                          color: AppColors.gold,
                                          blurRadius: 10,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],

                          const SizedBox(height: 32),

                          Row(
                            children: [
                              if (onAction != null)
                                Expanded(
                                  child: _buildActionButton(
                                    isShopContext
                                        ? "PURCHASE ITEM"
                                        : (isEquipped
                                              ? "REMOVE"
                                              : "EQUIP ITEM"),
                                    isShopContext
                                        ? AppColors.gold
                                        : (isEquipped
                                              ? AppColors.red
                                              : AppColors.cyan),
                                    onAction!,
                                  ),
                                ),
                              if (onAction != null) const SizedBox(width: 12),
                              Expanded(
                                child: _buildActionButton(
                                  "CLOSE",
                                  AppColors.red,
                                  onClose,
                                  isOutline: true,
                                ),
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
      ),
    );
  }

  Widget _buildCornerAccent({
    double? top,
    double? bottom,
    double? left,
    double? right,
    required double rotation,
  }) {
    return Positioned(
      top: top,
      bottom: bottom,
      left: left,
      right: right,
      child: IgnorePointer(
        child: Transform.rotate(
          angle: rotation,
          child: CustomPaint(
            size: const Size(25, 25),
            painter: CornerPainter(),
          ),
        ),
      ),
    );
  }

  Widget _buildStatProgressionRow(String stat, String oldVal, String newVal) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        children: [
          Text(
            stat,
            style: const TextStyle(
              color: AppColors.textDim,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
          const Spacer(),
          Text(
            oldVal,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: Icon(Icons.arrow_forward, color: AppColors.cyan, size: 14),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.cyan.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              newVal,
              style: const TextStyle(
                color: AppColors.cyan,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(
    String label,
    Color color,
    VoidCallback onPressed, {
    bool isOutline = false,
  }) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          color: isOutline ? Colors.transparent : color.withValues(alpha: 0.1),
          border: Border.all(color: color.withValues(alpha: 0.8), width: 1.5),
          borderRadius: BorderRadius.circular(8),
          boxShadow: isOutline
              ? []
              : [BoxShadow(color: color.withValues(alpha: 0.3), blurRadius: 8)],
        ),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4.0),
              child: Text(
                label,
                style: TextStyle(
                  color: isOutline ? color : Colors.white,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1,
                  fontSize: 12,
                ),
              ),
            ),
          ),
        ),
      ),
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

class CornerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.cyan.withValues(alpha: 0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final path = Path()
      ..moveTo(0, 10)
      ..lineTo(0, 0)
      ..lineTo(10, 0);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

void showItemDetails(
  BuildContext context,
  ShopItem item, {
  bool isFromShop = true,
  bool isEquipped = false,
  VoidCallback? onAction,
}) {
  showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Item Details',
    barrierColor: Colors.black.withValues(alpha: 0.75),
    transitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (context, anim1, anim2) {
      return ItemDetailsModal(
        item: item,
        isShopContext: isFromShop,
        isEquipped: isEquipped,
        onAction: onAction,
        onClose: () => Navigator.pop(context),
      );
    },
    transitionBuilder: (context, anim1, anim2, child) {
      return FadeTransition(
        opacity: anim1,
        child: ScaleTransition(
          scale: Tween<double>(
            begin: 0.9,
            end: 1.0,
          ).animate(CurvedAnimation(parent: anim1, curve: Curves.easeOutBack)),
          child: child,
        ),
      );
    },
  );
}
