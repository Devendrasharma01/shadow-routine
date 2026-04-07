import 'dart:math' as math;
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
                  : _buildMixedCollection(ownedItems, playerData),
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
              color: AppColors.cyan.withAlpha(51),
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

  Widget _buildMixedCollection(
    List<ShopItem> allItems,
    PlayerDataManager playerData,
  ) {
    // Separate Legendary items for List view
    final legendaryItems = allItems
        .where((i) => i.rarity == ItemRarity.legendary)
        .toList();
    // Others for Grid view
    final otherItems = allItems
        .where((i) => i.rarity != ItemRarity.legendary)
        .toList();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: CustomScrollView(
        slivers: [
          if (legendaryItems.isNotEmpty) ...[
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.only(bottom: 15, left: 4),
                child: Text(
                  'LEGENDARY GEAR',
                  style: TextStyle(
                    color: AppColors.gold,
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2,
                  ),
                ),
              ),
            ),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) =>
                    _buildInventoryListItem(legendaryItems[index], playerData),
                childCount: legendaryItems.length,
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 20)),
          ],
          if (otherItems.isNotEmpty) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 15, left: 4),
                child: Text(
                  'STANDARD EQUIPMENT',
                  style: TextStyle(
                    color: AppColors.cyan.withAlpha(200),
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2,
                  ),
                ),
              ),
            ),
            SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.75,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) =>
                    _buildInventoryGridItem(otherItems[index], playerData),
                childCount: otherItems.length,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInventoryListItem(ShopItem item, PlayerDataManager playerData) {
    final isEquipped = playerData.isEquipped(item.id);
    final canEquip =
        item.category == ItemCategory.weapon ||
        item.category == ItemCategory.armor;

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isEquipped ? AppColors.cyan : item.rarityColor.withAlpha(150),
          width: isEquipped ? 2 : 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: isEquipped
                ? AppColors.cyan.withAlpha(50)
                : item.rarityColor.withAlpha(30),
            blurRadius: 15,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              Container(
                height: 180,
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
                      ...List.generate(15, (index) {
                        final double top = (index * 17) % 180;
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
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: item.imageUrl.isNotEmpty
                            ? Transform.rotate(
                                angle: item.id == 'vulcans_rage' ? math.pi : 0,
                                child: Image.asset(
                                  item.imageUrl,
                                  fit: BoxFit.contain,
                                  errorBuilder: (context, error, stackTrace) =>
                                      Icon(
                                        _getCategoryIcon(item.category),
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
              Positioned(top: 12, right: 12, child: _buildRarityBadge(item)),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name.toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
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
                      shadows: [Shadow(color: AppColors.purple, blurRadius: 8)],
                    ),
                  ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(5),
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(12),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (canEquip) _buildEquipButton(item, isEquipped, playerData),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInventoryGridItem(ShopItem item, PlayerDataManager playerData) {
    final isEquipped = playerData.isEquipped(item.id);
    final canEquip =
        item.category == ItemCategory.weapon ||
        item.category == ItemCategory.armor;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isEquipped ? AppColors.cyan : item.rarityColor.withAlpha(80),
          width: isEquipped ? 2 : 1,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(11),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Container(
                    width: double.infinity,
                    color: Colors.black45,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(12.0),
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
                                          _getCategoryIcon(item.category),
                                          color: item.rarityColor,
                                          size: 30,
                                        ),
                                  ),
                                )
                              : Icon(
                                  _getCategoryIcon(item.category),
                                  color: item.rarityColor,
                                  size: 40,
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 4),
                      if (item.stats.isNotEmpty)
                        Text(
                          item.stats.entries
                              .map((e) => '${e.key} +${e.value}')
                              .take(1)
                              .join(''),
                          style: TextStyle(
                            color: item.rarityColor,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      const SizedBox(height: 8),
                      if (canEquip)
                        SizedBox(
                          width: double.infinity,
                          height: 30,
                          child: _buildEquipButton(
                            item,
                            isEquipped,
                            playerData,
                            isSmall: true,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            Positioned(
              top: 4,
              right: 4,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.black87,
                  borderRadius: BorderRadius.circular(3),
                  border: Border.all(color: item.rarityColor, width: 0.5),
                ),
                child: Text(
                  item.rarity.name.toUpperCase(),
                  style: TextStyle(
                    color: item.rarityColor,
                    fontSize: 7,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRarityBadge(ShopItem item) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withAlpha(200),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: item.rarityColor, width: 1.5),
        boxShadow: [
          BoxShadow(color: item.rarityColor.withAlpha(100), blurRadius: 5),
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
    );
  }

  Widget _buildEquipButton(
    ShopItem item,
    bool isEquipped,
    PlayerDataManager playerData, {
    bool isSmall = false,
  }) {
    return GestureDetector(
      onTap: () => playerData.toggleEquip(item.id),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: isSmall ? 8 : 24,
          vertical: isSmall ? 4 : 10,
        ),
        decoration: BoxDecoration(
          gradient: isEquipped
              ? null
              : const LinearGradient(
                  colors: [AppColors.cyan, Color(0xFF0088AA)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
          color: isEquipped ? Colors.white.withAlpha(20) : null,
          borderRadius: BorderRadius.circular(4),
          border: isEquipped ? Border.all(color: Colors.white38) : null,
          boxShadow: [
            if (!isEquipped)
              BoxShadow(
                color: AppColors.cyan.withAlpha(100),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
          ],
        ),
        child: Center(
          child: Text(
            isEquipped ? 'EQUIPPED' : 'EQUIP',
            style: TextStyle(
              color: isEquipped ? Colors.white70 : Colors.black,
              fontWeight: FontWeight.w900,
              fontSize: isSmall ? 9 : 12,
              letterSpacing: isSmall ? 0.5 : 1,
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
