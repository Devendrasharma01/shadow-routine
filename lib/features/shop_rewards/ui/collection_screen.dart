import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/player_data_manager.dart';
import '../../../core/theme/app_colors.dart';
import '../data/shop_item.dart';

class CollectionScreen extends StatefulWidget {
  const CollectionScreen({super.key});

  @override
  State<CollectionScreen> createState() => _CollectionScreenState();
}

class _CollectionScreenState extends State<CollectionScreen> {
  String? _expandedItemId;

  @override
  Widget build(BuildContext context) {
    final playerData = context.watch<PlayerDataManager>();
    final ownedItems = playerData.purchasedItems;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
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

  Widget _buildHeader() {
    return const Padding(
      padding: EdgeInsets.fromLTRB(24, 20, 24, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'MY INVENTORY',
            style: TextStyle(
              color: AppColors.cyan,
              fontSize: 28,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
              shadows: [Shadow(color: AppColors.cyan, blurRadius: 10)],
            ),
          ),
          SizedBox(height: 4),
          Text(
            'MANAGE YOUR GEAR AND SKILLS',
            style: TextStyle(
              color: Colors.white38,
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
            ),
          ),
        ],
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
            const Text(
              '[ SYSTEM: NO ITEMS IN INVENTORY. VISIT THE SHOP TO ACQUIRE GEAR. ]',
              textAlign: TextAlign.center,
              style: TextStyle(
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
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: items.length,
      itemBuilder: (context, index) {
        return _buildItemCard(items[index], playerData);
      },
    );
  }

  Widget _buildItemCard(ShopItem item, PlayerDataManager playerData) {
    final isEquipped = playerData.isEquipped(item.id);
    final isExpanded = _expandedItemId == item.id;
    final canEquip =
        item.category == ItemCategory.weapon ||
        item.category == ItemCategory.armor;

    return GestureDetector(
      onTap: () {
        setState(() {
          _expandedItemId = isExpanded ? null : item.id;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isEquipped
                ? AppColors.cyan
                : item.rarityColor.withValues(alpha: 0.3),
            width: isEquipped ? 2 : 1,
          ),
          boxShadow: [
            if (isEquipped)
              BoxShadow(
                color: AppColors.cyan.withValues(alpha: 0.2),
                blurRadius: 10,
                spreadRadius: 2,
              )
            else
              BoxShadow(
                color: item.rarityColor.withValues(alpha: 0.1),
                blurRadius: 5,
              ),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                Icon(
                  _getCategoryIcon(item.category),
                  color: item.rarityColor,
                  size: 32,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name.toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (item.stats.isNotEmpty)
                        Text(
                          item.stats.entries
                              .map((e) => '${e.key} +${e.value}')
                              .join(', '),
                          style: const TextStyle(
                            color: AppColors.cyan,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                ),
                if (isEquipped)
                  const Icon(
                    Icons.check_circle,
                    color: AppColors.cyan,
                    size: 20,
                  ),
              ],
            ),
            if (isExpanded) ...[
              const SizedBox(height: 16),
              const Divider(color: Colors.white10),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  item.description,
                  style: const TextStyle(
                    color: AppColors.cyan,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Compact Stats Comparison (placeholder for horizontal bar chart)
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "STATS INCREASE",
                  style: TextStyle(
                    color: AppColors.textDim,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              _buildCompactStatBar("STR", 0.1, 0.8),

              const SizedBox(height: 16),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "COLLECTION RECORD",
                  style: TextStyle(
                    color: AppColors.textDim,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              _buildRecordRow("ACQUIRED", "2023-10-27"),
              _buildRecordRow("SOURCE", "E-Rank Dungeon Boss"),
              _buildRecordRow("STATUS", isEquipped ? "EQUIPPED" : "UNEQUIPPED"),

              const SizedBox(height: 16),
              if (canEquip)
                GestureDetector(
                  onTap: () => playerData.toggleEquip(item.id),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: isEquipped
                          ? AppColors.cyan.withValues(alpha: 0.1)
                          : Colors.transparent,
                      border: Border.all(
                        color: isEquipped ? AppColors.cyan : Colors.white24,
                      ),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Text(
                      isEquipped ? 'UNEQUIP' : 'EQUIP',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: isEquipped ? AppColors.cyan : Colors.white70,
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () => setState(() => _expandedItemId = null),
                child: const Text(
                  "CLOSE VIEW",
                  style: TextStyle(
                    color: Colors.white38,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCompactStatBar(
    String label,
    double oldProgress,
    double newProgress,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 10),
        ),
        const SizedBox(height: 4),
        Stack(
          children: [
            Container(
              height: 4,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white10,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            FractionallySizedBox(
              widthFactor: newProgress,
              child: Container(
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.cyan.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            FractionallySizedBox(
              widthFactor: oldProgress,
              child: Container(
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.cyan,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRecordRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.white38, fontSize: 10),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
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
