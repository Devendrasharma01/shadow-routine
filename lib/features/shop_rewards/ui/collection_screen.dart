import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/player_data_manager.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/mana_crystal_icon.dart';
import '../data/shop_item.dart';

class CollectionScreen extends StatefulWidget {
  const CollectionScreen({super.key});

  @override
  State<CollectionScreen> createState() => _CollectionScreenState();
}

class _CollectionScreenState extends State<CollectionScreen> {
  ItemCategory _selectedCategory = ItemCategory.weapon;

  @override
  Widget build(BuildContext context) {
    final playerData = context.watch<PlayerDataManager>();
    final ownedItems = playerData.purchasedItems
        .where((item) => item.category == _selectedCategory)
        .toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(playerData.manaCrystals),
            const SizedBox(height: 20),
            _buildCategoryTabs(),
            const SizedBox(height: 10),
            Expanded(
              child: ownedItems.isEmpty
                  ? _buildEmptyState()
                  : _buildCollectionGrid(ownedItems, playerData),
            ),
          ],
        ),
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
                  'MY INVENTORY',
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

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inventory_2_outlined,
              size: 80,
              color: AppColors.cyan.withValues(alpha: 0.2),
            ),
            const SizedBox(height: 20),
            Text(
              '[ SYSTEM: NO ${_selectedCategory.name.toUpperCase()} ITEMS IN INVENTORY. ]',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.cyan,
                fontSize: 14,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCollectionGrid(
    List<ShopItem> items,
    PlayerDataManager playerData,
  ) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.75,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        return _buildInventoryItem(items[index], playerData);
      },
    );
  }

  Widget _buildInventoryItem(ShopItem item, PlayerDataManager playerData) {
    final isEquipped = playerData.isEquipped(item.id);
    final canEquip =
        item.category == ItemCategory.weapon ||
        item.category == ItemCategory.armor;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: isEquipped ? AppColors.cyan : item.rarityColor.withAlpha(76),
          width: isEquipped ? 2 : 1,
        ),
        boxShadow: [
          if (isEquipped)
            BoxShadow(
              color: AppColors.cyan.withAlpha(51),
              blurRadius: 10,
              spreadRadius: 2,
            ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Center(
                      child: Icon(
                        _getCategoryIcon(item.category),
                        color: item.rarityColor,
                        size: 48,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item.name.toUpperCase(),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (item.stats.isNotEmpty)
                    Text(
                      item.stats.entries
                          .map((e) => '${e.key} +${e.value}')
                          .join(', '),
                      style: const TextStyle(
                        color: AppColors.cyan,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  const SizedBox(height: 10),
                  if (canEquip)
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => playerData.toggleEquip(item.id),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isEquipped
                              ? AppColors.cyan.withAlpha(51)
                              : Colors.transparent,
                          foregroundColor: isEquipped
                              ? AppColors.cyan
                              : Colors.white70,
                          side: BorderSide(
                            color: isEquipped ? AppColors.cyan : Colors.white24,
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          isEquipped ? 'UNEQUIP' : 'EQUIP',
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (isEquipped)
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: const BoxDecoration(
                    color: AppColors.cyan,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check, color: Colors.black, size: 12),
                ),
              ),
          ],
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
