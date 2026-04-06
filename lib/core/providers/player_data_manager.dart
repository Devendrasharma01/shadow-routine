import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../features/shop_rewards/data/shop_item.dart';
import '../../features/shop_rewards/data/shop_repository.dart';

class PlayerDataManager with ChangeNotifier {
  // --- Profile Info ---
  String _name = 'SUNG JIN-WOO';
  String _title = 'NONE';
  bool _isStatPackageApplied = false;
  int _availableStatPoints = 5;
  int _manaCrystals = 12500;

  // --- Leveling System ---
  int _level = 1;
  double _currentXp = 0;
  double _maxXp = 150;

  // --- Rank System ---
  String _rank = 'E-Rank Newcomer';
  bool _showRankUpOverlay = false;

  // --- HP/MP System ---
  double _hp = -1.0;
  double _maxHp = 50.0;
  double _mp = -1.0;
  double _maxMp = 100.0;

  // --- Level Up Stats tracking for Overlay ---
  int _prevLevel = 1;
  double _prevMaxHp = 50.0;

  Timer? _hpDepletionTimer;
  bool _showLevelUpOverlay = false;
  bool _isHpExhausted = false;

  // --- Job Change Logic ---
  bool _showJobChangeOverlay = false;
  String _pendingJobTitle = '';
  Color _pendingJobColor = Colors.white;
  String _pendingJobDescription = '';

  // Persistent Flags for One-Time Notifications
  bool _hasReachedNecromancer = false;
  bool _hasReachedShadowLord = false;
  bool _hasReachedShadowMonarch = false;
  bool _hasReachedMonarchOfShadows = false;
  bool _hasReachedTitanOfTwilight = false;

  // --- Stat Allocation System ---
  int _strBase = 18;
  int _strAdded = 0;
  int _vitBase = 13;
  int _vitAdded = 0;
  int _agiBase = 15;
  int _agiAdded = 0;
  int _intBase = 11;
  int _intAdded = 0;

  bool _showInsufficientPointsOverlay = false;

  // --- Inventory & Shop Logic ---
  final List<String> _ownedItemIds = [];
  String? _equippedWeaponId;
  String? _equippedArmorId;

  // --- Logic Fix: State Lock for Quests ---
  bool _isQuestActive = false;

  // --- Overlay & Tips Logic ---
  final bool _showQuestClaimOverlay = false;
  String _currentTip = '';

  // Tips for Notification
  final List<String> _tips = [
    'Rest 30–60 seconds between sets.',
    'Stay consistent rather than perfect.',
    'Adjust reps if it feels too easy or too hard.',
    'Drink water between every quest',
  ];

  PlayerDataManager() {
    _initData();
  }

  Future<void> _initData() async {
    await _loadFromPrefs();
    _recalculateStats();

    // 3. Background Persistence: Sync HP loss while app was closed
    await _syncBackgroundDepletion();

    // 2. HP Depletion Logic (3-Hour Cycle): Start Timer
    _startHpDepletion();
    _rank = _getRankName(_level);
  }

  Future<void> _loadFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _name = prefs.getString('player_name') ?? _name;
      _title = prefs.getString('player_title') ?? _title;
      _isStatPackageApplied = prefs.getBool('stat_package_applied') ?? false;
      _level = prefs.getInt('player_level') ?? _level;
      _manaCrystals =
          prefs.getInt('player_mana_crystals') ??
          prefs.getInt('player_gold') ??
          _manaCrystals;

      // Realistic XP Scaling
      _maxXp = 150 * pow(1.2, _level - 1).toDouble();
      _currentXp = prefs.getDouble('player_xp') ?? _currentXp;
      if (_currentXp < 0) _currentXp = 0;

      _strBase = prefs.getInt('player_str') ?? _strBase;
      _vitBase = prefs.getInt('player_vit') ?? _vitBase;
      _agiBase = prefs.getInt('player_agi') ?? _agiBase;
      _intBase = prefs.getInt('player_int') ?? _intBase;
      _availableStatPoints =
          prefs.getInt('player_stat_points') ?? _availableStatPoints;

      _hp = prefs.getDouble('player_hp') ?? _hp;
      _mp = prefs.getDouble('player_mp') ?? _mp;

      // Load Progression Flags
      _hasReachedNecromancer = prefs.getBool('reached_necromancer') ?? false;
      _hasReachedShadowLord = prefs.getBool('reached_shadow_lord') ?? false;
      _hasReachedShadowMonarch =
          prefs.getBool('reached_shadow_monarch') ?? false;
      _hasReachedMonarchOfShadows =
          prefs.getBool('reached_monarch_of_shadows') ?? false;
      _hasReachedTitanOfTwilight =
          prefs.getBool('reached_titan_of_twilight') ?? false;

      final ownedItems = prefs.getStringList('player_owned_items') ?? [];
      _ownedItemIds.clear();
      _ownedItemIds.addAll(ownedItems);

      _equippedWeaponId = prefs.getString('player_equipped_weapon');
      _equippedArmorId = prefs.getString('player_equipped_armor');

      notifyListeners();
    } catch (e) {
      debugPrint("Error loading player data: $e");
    }
  }

  Future<void> _saveData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('player_name', _name);
      await prefs.setString('player_title', _title);
      await prefs.setBool('stat_package_applied', _isStatPackageApplied);
      await prefs.setInt('player_level', _level);
      await prefs.setDouble('player_hp', _hp);
      await prefs.setDouble('player_mp', _mp);
      await prefs.setDouble('player_xp', _currentXp);
      await prefs.setInt('player_str', _strBase);
      await prefs.setInt('player_vit', _vitBase);
      await prefs.setInt('player_agi', _agiBase);
      await prefs.setInt('player_int', _intBase);
      await prefs.setInt('player_stat_points', _availableStatPoints);
      await prefs.setInt('player_mana_crystals', _manaCrystals);
      await prefs.setStringList('player_owned_items', _ownedItemIds);

      // Save Progression Flags
      await prefs.setBool('reached_necromancer', _hasReachedNecromancer);
      await prefs.setBool('reached_shadow_lord', _hasReachedShadowLord);
      await prefs.setBool('reached_shadow_monarch', _hasReachedShadowMonarch);
      await prefs.setBool(
        'reached_monarch_of_shadows',
        _hasReachedMonarchOfShadows,
      );
      await prefs.setBool(
        'reached_titan_of_twilight',
        _hasReachedTitanOfTwilight,
      );

      // Save timestamp for background depletion sync
      await prefs.setString('lastLogoutTime', DateTime.now().toIso8601String());

      if (_equippedWeaponId != null) {
        await prefs.setString('player_equipped_weapon', _equippedWeaponId!);
      } else {
        await prefs.remove('player_equipped_weapon');
      }

      if (_equippedArmorId != null) {
        await prefs.setString('player_equipped_armor', _equippedArmorId!);
      } else {
        await prefs.remove('player_equipped_armor');
      }
    } catch (e) {
      debugPrint("Error saving player data: $e");
    }
  }

  // --- Background Persistence Sync ---
  Future<void> _syncBackgroundDepletion() async {
    final prefs = await SharedPreferences.getInstance();
    final lastLogoutStr = prefs.getString('lastLogoutTime');
    if (lastLogoutStr != null) {
      final lastLogout = DateTime.parse(lastLogoutStr);
      final minutesPassed = DateTime.now().difference(lastLogout).inMinutes;

      if (minutesPassed > 0) {
        // Calculate accumulated loss
        double pointsToDeductPerMinute = _maxHp / 180.0;
        double totalLoss = pointsToDeductPerMinute * minutesPassed;

        _hp = (_hp - totalLoss).clamp(0.0, _maxHp);
        if (_hp <= 0) {
          _hp = 0;
          _isHpExhausted = true;
        }
        notifyListeners();
      }
    }
  }

  // --- 1. Mathematical Level-Up Scaling ---
  void _recalculateStats() {
    // Target: Level 45 ~ 637 HP
    // Formula: Max HP = 50 + (Level * 13.05)
    _maxHp = 50 + (_level * 13.05);

    // Max MP = 100 + (Level * 15)
    _maxMp = 100 + (_level * 15.0);

    // If HP/MP haven't been loaded yet (new player), set them to max
    if (_hp == -1.0) _hp = _maxHp;
    if (_mp == -1.0) _mp = _maxMp;

    _hp = _hp.clamp(0, _maxHp);
    _mp = _mp.clamp(0, _maxMp);
  }

  // --- 2. HP Depletion Logic (3-Hour Cycle) ---
  void _startHpDepletion() {
    _hpDepletionTimer?.cancel();
    _hpDepletionTimer = Timer.periodic(const Duration(minutes: 1), (timer) {
      if (_hp > 0) {
        // HP must go from Max to 0 in exactly 180 minutes (3 hours)
        double pointsToDeductPerMinute = _maxHp / 180.0;
        _hp -= pointsToDeductPerMinute;

        if (_hp <= 0) {
          _hp = 0;
          _isHpExhausted = true;
          timer.cancel();
        }
        _saveData();
        // 4. UI Sync
        notifyListeners();
      }
    });
  }

  // --- Level Up Implementation ---
  void _levelUpLogic() {
    _prevLevel = _level;
    _prevMaxHp = _maxHp;

    // XP Overflow Handling
    _currentXp = (_currentXp - _maxXp).clamp(0, double.infinity);
    _level++;

    // Scaling XP Requirement
    _maxXp = 150 * pow(1.2, _level - 1).toDouble();

    // Recalculate new limits
    _recalculateStats();

    // Instant Refill
    _hp = _maxHp;
    _mp = _maxMp;

    _availableStatPoints += 5;
    _isHpExhausted = false;

    // Restart timer to sync with new depletion rate
    _startHpDepletion();

    _checkMilestones();
    _saveData();
    notifyListeners();
  }

  void _checkMilestones() {
    // Rank Change Check (Existing logic preserved)
    String newRank = _getRankName(_level);
    if (newRank != _rank) {
      _rank = newRank;
      _showRankUpOverlay = true;
    }

    // Unified Job Change Check
    updatePlayerStatus(_level);
  }

  void updatePlayerStatus(int level) {
    bool shouldShowOverlay = false;

    if (level >= 126 && !_hasReachedTitanOfTwilight) {
      _hasReachedTitanOfTwilight = true;
      shouldShowOverlay = true;
    } else if (level >= 81 && !_hasReachedMonarchOfShadows) {
      _hasReachedMonarchOfShadows = true;
      shouldShowOverlay = true;
    } else if (level >= 66 && !_hasReachedShadowMonarch) {
      _hasReachedShadowMonarch = true;
      shouldShowOverlay = true;
    } else if (level >= 51 && !_hasReachedShadowLord) {
      _hasReachedShadowLord = true;
      shouldShowOverlay = true;
    } else if (level >= 40 && !_hasReachedNecromancer) {
      _hasReachedNecromancer = true;
      shouldShowOverlay = true;
    }

    if (shouldShowOverlay) {
      _pendingJobTitle = _getJobTitle(level);
      _pendingJobColor = _getJobColor(level);
      _pendingJobDescription = _getJobDescription(level);
      _showJobChangeOverlay = true;
      _saveData();
    }
  }

  void triggerJobChange() {
    if (_level >= 40) {
      _showJobChangeOverlay = true;
      notifyListeners();
    }
  }

  // Getters
  String get name => _name;
  String get playerName => _name;
  String get job => _getJobTitle(_level);
  Color get jobColor => _getJobColor(_level);
  String get title => _title;
  int get availableStatPoints => _availableStatPoints;
  int get level => _level;
  int get prevLevel => _prevLevel;
  double get currentXp => _currentXp;
  double get experience => _currentXp;
  double get maxXp => _maxXp;
  double get requiredExperience => _maxXp;
  double get hp => _hp;
  double get maxHp => _maxHp;
  double get prevMaxHp => _prevMaxHp;
  double get mp => _mp;
  double get maxMp => _maxMp;
  String get rank => _rank;
  int get manaCrystals => _manaCrystals;
  bool get showLevelUpOverlay => _showLevelUpOverlay;
  bool get showRankUpOverlay => _showRankUpOverlay;
  bool get showJobChangeOverlay => _showJobChangeOverlay;
  String get pendingJobTitle => _pendingJobTitle;
  Color get pendingJobColor => _pendingJobColor;
  String get pendingJobDescription => _pendingJobDescription;
  bool get showQuestClaimOverlay => _showQuestClaimOverlay;
  bool get showInsufficientPointsOverlay => _showInsufficientPointsOverlay;
  String get currentTip => _currentTip;
  bool get isHpExhausted => _isHpExhausted;
  bool get isLowHp => (_hp / _maxHp) <= 0.1;
  bool get isQuestActive => _isQuestActive;
  List<String> get ownedItemIds => List.unmodifiable(_ownedItemIds);
  String? get equippedWeaponId => _equippedWeaponId;
  String? get equippedArmorId => _equippedArmorId;

  List<ShopItem> get purchasedItems => ShopRepository.items
      .where((item) => _ownedItemIds.contains(item.id))
      .toList();

  // Attributes with equipment bonuses
  int get strength => _strBase + _getEquipmentBonus('STR');
  int get vitality => _vitBase + _getEquipmentBonus('VIT');
  int get agility => _agiBase + _getEquipmentBonus('AGI');
  int get intelligence => _intBase + _getEquipmentBonus('INT');

  int _getEquipmentBonus(String stat) {
    int bonus = 0;
    for (var id in [_equippedWeaponId, _equippedArmorId]) {
      if (id != null) {
        final item = ShopRepository.items.firstWhere((i) => i.id == id);
        bonus += item.stats[stat] ?? item.stats['ATK'] ?? 0;
      }
    }
    return bonus;
  }

  int get dayType => DateTime.now().day % 2 == 0 ? 1 : 2;

  String get questHeaderDescription {
    String jobTitle = _getJobTitle(_level);
    if (jobTitle == 'PLAYER') return 'BASIC CONDITIONING';
    if (jobTitle == 'NECROMANCER') return 'UNDEAD ENDURANCE TRAINING';
    if (jobTitle == 'SHADOW LORD' || jobTitle == 'SHADOW MONARCH') {
      return 'SHADOW TRAINING';
    }
    return 'ABSOLUTE MONARCH CONDITIONING';
  }

  int get questXpReward => (10 * pow(1.12, _level)).round();

  int get questManaCrystalReward {
    int baseReward = (50 * pow(1.12, _level - 1)).round();
    if (_level >= 80) {
      return baseReward * 2; // National Level Multiplier
    }
    return baseReward;
  }

  String getQuestDifficulty(String questId, String baseGoal) {
    String jobTitle = _getJobTitle(_level);

    if (questId == 'push_ups') {
      if (jobTitle == 'NECROMANCER') {
        return '4 sets of 15–20 reps';
      }
      if (jobTitle == 'SHADOW LORD' || jobTitle == 'SHADOW MONARCH') {
        return '5 sets of 20–30 reps\nAdd 5kg weight';
      }
      if (jobTitle == 'THE MONARCH OF SHADOWS' ||
          jobTitle == 'TITAN OF TWILIGHT') {
        return 'Max reps for 5 sets\n(Explosive variations)';
      }
    }

    if (questId == 'squats_d1' || questId == 'lunges') {
      if (jobTitle == 'NECROMANCER') {
        return '4 sets of 20–25 reps';
      }
      if (jobTitle == 'SHADOW LORD' || jobTitle == 'SHADOW MONARCH') {
        return '5 sets of 30–40 reps\nAdd 10kg weight';
      }
      if (jobTitle == 'THE MONARCH OF SHADOWS' ||
          jobTitle == 'TITAN OF TWILIGHT') {
        return 'Pistol Squats: 4 sets of 12 reps';
      }
    }

    if (jobTitle == 'NECROMANCER') {
      return 'Increase Intensity by 20%';
    }
    if (jobTitle == 'SHADOW LORD' || jobTitle == 'SHADOW MONARCH') {
      return 'Increase Intensity by 50%';
    }

    return baseGoal;
  }

  void restoreHp(double amount) {
    _hp = (_hp + amount).clamp(0, _maxHp);
    if (_hp > 0) {
      _isHpExhausted = false;
      if (_hpDepletionTimer == null || !_hpDepletionTimer!.isActive) {
        _startHpDepletion();
      }
    }
    _saveData();
    notifyListeners();
  }

  void updateProfile({String? name, String? title}) {
    if (name != null) _name = name;
    if (title != null) {
      if (_title == 'NONE' && title != 'NONE' && !_isStatPackageApplied) {
        _applyStatPackage(title);
      }
      _title = title;
    }
    _saveData();
    notifyListeners();
  }

  void _applyStatPackage(String selectedTitle) {
    switch (selectedTitle.toUpperCase()) {
      case 'TANK':
        _strBase += 15;
        _vitBase += 15;
        break;
      case 'ASSASSIN':
        _agiBase += 20;
        break;
      case 'FIGHTER':
        _strBase += 10;
        _vitBase += 10;
        break;
      case 'MAGE':
        _intBase += 25;
        break;
    }
    _isStatPackageApplied = true;
    _recalculateStats();
    _hp = _maxHp;
    _mp = _maxMp;
  }

  void addXp(int points) {
    _currentXp += points.clamp(0, double.infinity);
    bool leveledUp = false;
    while (_currentXp >= _maxXp) {
      _levelUpLogic();
      leveledUp = true;
    }
    if (leveledUp) _showLevelUpOverlay = true;
    _saveData();
    notifyListeners();
  }

  void increaseAttribute(String attrName) {
    if (_availableStatPoints <= 0) {
      _showInsufficientPointsOverlay = true;
      notifyListeners();
      return;
    }
    switch (attrName.toUpperCase()) {
      case 'STR':
      case 'STRENGTH':
        _strAdded++;
        break;
      case 'VIT':
      case 'VITALITY':
        _vitAdded++;
        break;
      case 'AGI':
      case 'AGILITY':
        _agiAdded++;
        break;
      case 'INT':
      case 'INTELLIGENCE':
        _intAdded++;
        break;
    }
    _availableStatPoints--;
    notifyListeners();
  }

  void addStatPoint(String stat) {
    increaseAttribute(stat);
  }

  void removeStatPoint(String stat) {
    switch (stat.toUpperCase()) {
      case 'STR':
      case 'STRENGTH':
        if (_strAdded > 0) {
          _strAdded--;
          _availableStatPoints++;
        }
        break;
      case 'VIT':
      case 'VITALITY':
        if (_vitAdded > 0) {
          _vitAdded--;
          _availableStatPoints++;
        }
        break;
      case 'AGI':
      case 'AGILITY':
        if (_agiAdded > 0) {
          _agiAdded--;
          _availableStatPoints++;
        }
        break;
      case 'INT':
      case 'INTELLIGENCE':
        if (_intAdded > 0) {
          _intAdded--;
          _availableStatPoints++;
        }
        break;
    }
    notifyListeners();
  }

  void confirmStats() {
    _strBase += _strAdded;
    _vitBase += _vitAdded;
    _agiBase += _agiAdded;
    _intBase += _intAdded;
    _strAdded = 0;
    _vitAdded = 0;
    _agiAdded = 0;
    _intAdded = 0;
    _recalculateStats();
    _saveData();
    notifyListeners();
  }

  void cancelStats() {
    _availableStatPoints += (_strAdded + _vitAdded + _agiAdded + _intAdded);
    _strAdded = 0;
    _vitAdded = 0;
    _agiAdded = 0;
    _intAdded = 0;
    notifyListeners();
  }

  void purchaseItem(
    String id,
    String category,
    Map<String, int> stats,
    int price,
  ) {
    if (_manaCrystals >= price && !_ownedItemIds.contains(id)) {
      _manaCrystals -= price;
      if (category != 'consumable') {
        _ownedItemIds.add(id);
      }
      if (id == 'full_recovery_pouch') {
        restoreHp(_maxHp);
        _mp = _maxMp;
      }
      _recalculateStats();
      _saveData();
      notifyListeners();
    }
  }

  void toggleEquip(String itemId) {
    final item = ShopRepository.items.firstWhere((item) => item.id == itemId);
    if (item.category == ItemCategory.weapon) {
      _equippedWeaponId = (_equippedWeaponId == itemId) ? null : itemId;
    } else {
      _equippedArmorId = (_equippedArmorId == itemId) ? null : itemId;
    }
    _recalculateStats();
    _saveData();
    notifyListeners();
  }

  bool isEquipped(String itemId) =>
      _equippedWeaponId == itemId || _equippedArmorId == itemId;

  bool isItemOwned(String itemId) => _ownedItemIds.contains(itemId);

  bool canAfford(int amount) => _manaCrystals >= amount;

  void setQuestActive(bool active) {
    _isQuestActive = active;
    notifyListeners();
  }

  String claimQuestRewards(int xpPoints, int manaCrystalAmount) {
    addXp(xpPoints);
    _manaCrystals += manaCrystalAmount;
    _currentTip = _tips[Random().nextInt(_tips.length)];
    _saveData();
    notifyListeners();
    return _currentTip;
  }

  void incrementStatPoints(int amount) {
    _availableStatPoints += amount;
    _saveData();
    notifyListeners();
  }

  // --- Debug Methods ---
  void debugExhaustHp() {
    _hp = 0;
    _isHpExhausted = true;
    _hpDepletionTimer?.cancel();
    _saveData();
    notifyListeners();
  }

  void debugLevelUp() {
    if (_showLevelUpOverlay) return;
    _levelUpLogic();
    _showLevelUpOverlay = true;
    _saveData();
    notifyListeners();
  }

  void debugResetStats() {
    _level = 1;
    _currentXp = 0;
    _maxXp = 150;
    _strBase = 18;
    _vitBase = 13;
    _agiBase = 15;
    _intBase = 11;
    _availableStatPoints = 5;
    _manaCrystals = 12500;
    _ownedItemIds.clear();
    _equippedWeaponId = null;
    _equippedArmorId = null;
    _title = 'NONE';
    _isStatPackageApplied = false;

    // Reset Flags
    _hasReachedNecromancer = false;
    _hasReachedShadowLord = false;
    _hasReachedShadowMonarch = false;
    _hasReachedMonarchOfShadows = false;
    _hasReachedTitanOfTwilight = false;

    _recalculateStats();
    _hp = _maxHp;
    _mp = _maxMp;
    _isHpExhausted = false;
    _saveData();
    notifyListeners();
  }

  String _getJobTitle(int level) {
    if (level <= 39) return 'PLAYER';
    if (level <= 50) return 'NECROMANCER';
    if (level <= 65) return 'SHADOW LORD';
    if (level <= 80) return 'SHADOW MONARCH';
    if (level <= 125) return 'THE MONARCH OF SHADOWS';
    return 'TITAN OF TWILIGHT';
  }

  Color _getJobColor(int level) {
    if (level >= 126) return const Color(0xFFFFD700); // Glowing Gold
    if (level >= 81) return const Color(0xFFFF10F0); // Intense Neon Magenta
    if (level >= 51) return const Color(0xFFBB00FF); // Neon Deep Purple
    if (level >= 40) return const Color(0xFF9D00FF); // Vibrant Glowing Purple
    return const Color(0xFF00FFFF); // Classic Glowing Cyan
  }

  String _getJobDescription(int level) {
    if (level >= 126)
      return 'You have transcended mortality. Arise as the Titan of Twilight.';
    if (level >= 81)
      return 'You have attained the pinnacle of shadow mastery. You are now The Monarch of Shadows.';
    if (level >= 66)
      return 'You have ascended as the King of Shadows. Your army grows stronger.';
    if (level >= 51)
      return 'The shadows bow to you. You have become a Shadow Lord.';
    if (level >= 40)
      return 'The dead shall serve you. You have unlocked the Necromancer class.';
    return '';
  }

  String _getRankName(int level) {
    if (level <= 10) return 'E-Rank';
    if (level <= 20) return 'D-Rank';
    if (level <= 35) return 'C-Rank';
    if (level <= 50) return 'B-Rank';
    if (level <= 65) return 'A-Rank';
    if (level <= 80) return 'S-Rank';
    if (level <= 100) return 'SS-Rank';
    if (level <= 125) return 'SSS-Rank';
    return 'National Level';
  }

  String get rankDescription {
    if (_level >= 126) {
      return 'WARNING: A human with power rivaling the Rulers has appeared. You have attained National Level status.';
    }
    return 'You have evolved into a\n$_rank';
  }

  void dismissLevelUp() {
    _showLevelUpOverlay = false;
    notifyListeners();
  }

  void dismissRankUp() {
    _showRankUpOverlay = false;
    notifyListeners();
  }

  void dismissJobChange() {
    _showJobChangeOverlay = false;
    notifyListeners();
  }

  void dismissInsufficientPoints() {
    _showInsufficientPointsOverlay = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _hpDepletionTimer?.cancel();
    super.dispose();
  }

  int get strengthAdded => _strAdded;
  int get vitalityAdded => _vitAdded;
  int get agilityAdded => _agiAdded;
  int get intelligenceAdded => _intAdded;
}
