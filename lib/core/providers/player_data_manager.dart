import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../features/shop_rewards/data/shop_item.dart';
import '../../features/shop_rewards/data/shop_repository.dart';

class CharacterAvatarModel {
  final String id;
  final String name;
  final String assetPath;
  final int unlockLevel;

  CharacterAvatarModel({
    required this.id,
    required this.name,
    required this.assetPath,
    required this.unlockLevel,
  });
}

class PlayerDataManager with ChangeNotifier {
  // --- Profile Info ---
  String _name = 'SUNG JIN-WOO';
  String _title = 'NONE';
  bool _isStatPackageApplied = false;
  int _availableStatPoints = 5;
  int _manaCrystals = 12500;

  // --- Avatar System ---
  String? _profileImagePath;
  String? _currentAvatarAsset = 'assets/images/avatars/default_jinwoo.png';

  String? get profileImagePath => _profileImagePath;
  String? get currentAvatarAsset => _currentAvatarAsset;

  final List<CharacterAvatarModel> availableAvatars = [
    CharacterAvatarModel(
      id: 'd_rank_jinwoo',
      name: 'D-Rank Jin-Woo',
      assetPath: 'assets/images/avatars/jinwoo_d.png',
      unlockLevel: 1,
    ),
    CharacterAvatarModel(
      id: 'igris',
      name: 'Igris',
      assetPath: 'assets/images/avatars/igris.png',
      unlockLevel: 30,
    ),
    CharacterAvatarModel(
      id: 'necromancer_jinwoo',
      name: 'Necromancer Jin-Woo',
      assetPath: 'assets/images/avatars/jinwoo_necro.png',
      unlockLevel: 40,
    ),
    CharacterAvatarModel(
      id: 'beru',
      name: 'Beru',
      assetPath: 'assets/images/avatars/beru.png',
      unlockLevel: 60,
    ),
    CharacterAvatarModel(
      id: 'shadow_monarch',
      name: 'Shadow Monarch',
      assetPath: 'assets/images/avatars/shadow_monarch.png',
      unlockLevel: 100,
    ),
  ];

  void updateProfileImage(String? path) {
    _profileImagePath = path;
    _currentAvatarAsset = null;
    _saveData();
    notifyListeners();
  }

  void updateAvatarAsset(String assetPath) {
    _currentAvatarAsset = assetPath;
    _profileImagePath = null;
    _saveData();
    notifyListeners();
  }

  // --- Leveling System ---
  int _level = 1;
  double _currentXp = 0;
  double _maxXp = 150;

  // --- Rank System ---
  String _rank = 'E-Rank';
  bool _showRankUpOverlay = false;

  // --- HP/MP System ---
  double _hp = -1.0;
  double _maxHp = 50.0;
  double _mp = -1.0;
  double _maxMp = 100.0;

  // --- Independent Recovery Map ---
  final Map<String, double> recoveryRates = {
    'Meat': 0.50,
    'Fruits': 0.30,
    'Vegetables': 0.20,
    'Fast Food': 0.05,
  };

  bool _isHpRecovering = false;
  bool get isHpRecovering => _isHpRecovering;

  void applyInstantRecovery(String category) {
    if (recoveryRates.containsKey(category)) {
      final multiplier = recoveryRates[category]!;
      _hp = (_hp + (_maxHp * multiplier)).clamp(0.0, _maxHp);
      _isHpExhausted = _hp <= 0;

      // Trigger animation flag
      _isHpRecovering = true;
      notifyListeners();

      // Reset animation flag after a delay
      Timer(const Duration(seconds: 2), () {
        _isHpRecovering = false;
        notifyListeners();
      });

      _saveData();
    }
  }

  // Legacy support for food items
  final Map<String, int> foodValues = {
    'Meat': 50,
    'Potion': 100,
    'Apple': 10,
    'Bread': 20,
    'Red Potion': 150,
  };

  final List<String> _foodCollection = [
    'Meat',
    'Bread',
    'Apple',
    'Potion',
    'Red Potion',
  ];

  bool recoverHpWithFood(String foodName) {
    final normalizedFood = foodName.trim();
    String? matchedKey;

    for (var key in foodValues.keys) {
      if (key.toLowerCase() == normalizedFood.toLowerCase()) {
        matchedKey = key;
        break;
      }
    }

    if (matchedKey != null && _foodCollection.contains(matchedKey)) {
      _hp = (_hp + foodValues[matchedKey]!).clamp(0.0, _maxHp);
      _isHpExhausted = _hp <= 0;

      _isHpRecovering = true;
      notifyListeners();

      Timer(const Duration(seconds: 2), () {
        _isHpRecovering = false;
        notifyListeners();
      });

      _saveData();
      return true;
    }
    return false;
  }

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

  // Job Change Quest State
  bool _isJobQuestActive = false;
  DateTime? _jobQuestDeadline;
  int? _jobQuestTriggerLevel;
  bool _showJobQuestOverlay = false;
  bool _showJobQuestSuccessOverlay = false;

  String _pendingJobQuestTitle = '';
  String _pendingJobQuestDescription = '';

  bool get isJobQuestActive => _isJobQuestActive;
  DateTime? get jobQuestDeadline => _jobQuestDeadline;
  bool get showJobQuestOverlay => _showJobQuestOverlay;
  bool get showJobQuestSuccessOverlay => _showJobQuestSuccessOverlay;
  String get pendingJobQuestTitle => _pendingJobQuestTitle;
  String get pendingJobQuestDescription => _pendingJobQuestDescription;

  // Persistent Flags for One-Time Notifications
  bool _hasReachedNecromancer = false;
  bool _hasReachedShadowLord = false;
  bool _hasReachedShadowMonarch = false;
  bool _hasReachedMonarchOfShadows = false;

  // --- Stat Allocation System ---
  int _strBase = 18;
  int _strAdded = 0;
  int _vitBase = 13;
  int _vitAdded = 0;
  int _agilityBase = 15;
  int _agiAdded = 0;
  int _intBase = 11;
  int _intAdded = 0;

  bool _showInsufficientPointsOverlay = false;
  bool _showPointsExhaustedOverlay = false;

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
    await _syncBackgroundDepletion();
    _startHpDepletion();
    _rank = _getRankName(_level);
    _checkJobQuestTimer();
  }

  void _checkJobQuestTimer() {
    if (_isJobQuestActive && _jobQuestDeadline != null) {
      if (DateTime.now().isAfter(_jobQuestDeadline!)) {
        // Quest Failed
        _failJobQuest();
      } else {
        // Start a timer to fail it when deadline is reached
        Timer(_jobQuestDeadline!.difference(DateTime.now()), () {
          _failJobQuest();
        });
      }
    }
  }

  void _failJobQuest() {
    _isJobQuestActive = false;
    _jobQuestDeadline = null;
    _saveData();
    notifyListeners();
  }

  Future<void> _loadFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _name = prefs.getString('player_name') ?? 'SUNG JIN-WOO';
      _title = prefs.getString('player_title') ?? 'NONE';
      _isStatPackageApplied = prefs.getBool('stat_package_applied') ?? false;
      _level = prefs.getInt('player_level') ?? 1;
      _manaCrystals = prefs.getInt('player_mana_crystals') ?? 12500;

      // Updated XP Cap Calculation
      _maxXp = (_level * 100) * 1.5;
      _currentXp = prefs.getDouble('player_xp') ?? 0.0;

      _strBase = prefs.getInt('player_str') ?? 18;
      _vitBase = prefs.getInt('player_vit') ?? 13;
      _agilityBase = prefs.getInt('player_agi') ?? 15;
      _intBase = prefs.getInt('player_int') ?? 11;
      _availableStatPoints = prefs.getInt('player_stat_points') ?? 5;

      _hp = prefs.getDouble('player_hp') ?? -1.0;
      _mp = prefs.getDouble('player_mp') ?? -1.0;

      _hasReachedNecromancer = prefs.getBool('reached_necromancer') ?? false;
      _hasReachedShadowLord = prefs.getBool('reached_shadow_lord') ?? false;
      _hasReachedShadowMonarch =
          prefs.getBool('reached_shadow_monarch') ?? false;
      _hasReachedMonarchOfShadows =
          prefs.getBool('reached_monarch_of_shadows') ?? false;

      _isJobQuestActive = prefs.getBool('is_job_quest_active') ?? false;
      final deadlineStr = prefs.getString('job_quest_deadline');
      if (deadlineStr != null) {
        _jobQuestDeadline = DateTime.parse(deadlineStr);
      }
      _jobQuestTriggerLevel = prefs.getInt('job_quest_trigger_level');

      _ownedItemIds.clear();
      _ownedItemIds.addAll(prefs.getStringList('player_owned_items') ?? []);
      _equippedWeaponId = prefs.getString('player_equipped_weapon');
      _equippedArmorId = prefs.getString('player_equipped_armor');

      _profileImagePath = prefs.getString('player_profile_image_path');
      _currentAvatarAsset =
          prefs.getString('player_avatar_asset') ??
          'assets/images/avatars/jinwoo_d.png';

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
      await prefs.setInt('player_agility', _agilityBase);
      await prefs.setInt('player_int', _intBase);
      await prefs.setInt('player_stat_points', _availableStatPoints);
      await prefs.setInt('player_mana_crystals', _manaCrystals);
      await prefs.setStringList('player_owned_items', _ownedItemIds);

      await prefs.setBool('reached_necromancer', _hasReachedNecromancer);
      await prefs.setBool('reached_shadow_lord', _hasReachedShadowLord);
      await prefs.setBool('reached_shadow_monarch', _hasReachedShadowMonarch);
      await prefs.setBool(
        'reached_monarch_of_shadows',
        _hasReachedMonarchOfShadows,
      );

      await prefs.setBool('is_job_quest_active', _isJobQuestActive);
      if (_jobQuestDeadline != null) {
        await prefs.setString(
          'job_quest_deadline',
          _jobQuestDeadline!.toIso8601String(),
        );
      } else {
        await prefs.remove('job_quest_deadline');
      }
      if (_jobQuestTriggerLevel != null) {
        await prefs.setInt('job_quest_trigger_level', _jobQuestTriggerLevel!);
      } else {
        await prefs.remove('job_quest_trigger_level');
      }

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

      if (_profileImagePath != null) {
        await prefs.setString('player_profile_image_path', _profileImagePath!);
      } else {
        await prefs.remove('player_profile_image_path');
      }

      if (_currentAvatarAsset != null) {
        await prefs.setString('player_avatar_asset', _currentAvatarAsset!);
      } else {
        await prefs.remove('player_avatar_asset');
      }
    } catch (e) {
      debugPrint("Error saving player data: $e");
    }
  }

  bool purchaseItem(ShopItem item) {
    if (_manaCrystals >= item.price && !_ownedItemIds.contains(item.id)) {
      _manaCrystals -= item.price;
      if (item.category != ItemCategory.consumable) {
        _ownedItemIds.add(item.id);
      }
      if (item.id == 'full_recovery_pouch') {
        restoreHp(_maxHp);
        _mp = _maxMp;
      }
      _saveData();
      notifyListeners();
      return true;
    }
    return false;
  }

  List<ShopItem> get purchasedItems => ShopRepository.items
      .where((item) => _ownedItemIds.contains(item.id))
      .toList();

  bool isItemOwned(String itemId) => _ownedItemIds.contains(itemId);
  bool canAfford(int amount) => _manaCrystals >= amount;

  void _recalculateStats() {
    _maxHp = 50 + (_level * 13.05);
    _maxMp = 100 + (_level * 15.0);
    _maxXp = (_level * 100) * 1.5; // Dynamic XP Cap Formula
    if (_hp == -1.0) {
      _hp = _maxHp;
    }
    if (_mp == -1.0) {
      _mp = _maxMp;
    }
    _hp = _hp.clamp(0.0, _maxHp);
    _mp = _mp.clamp(0.0, _maxMp);
  }

  void restoreHp(double amount) {
    _hp = (_hp + amount).clamp(0, _maxHp);
    _isHpExhausted = _hp <= 0;
    _saveData();
    notifyListeners();
  }

  void toggleEquip(String itemId) {
    final item = ShopRepository.items.firstWhere((item) => item.id == itemId);
    if (item.category == ItemCategory.weapon) {
      _equippedWeaponId = (_equippedWeaponId == itemId) ? null : itemId;
    } else if (item.category == ItemCategory.armor) {
      _equippedArmorId = (_equippedArmorId == itemId) ? null : itemId;
    }
    _saveData();
    notifyListeners();
  }

  bool isEquipped(String itemId) =>
      _equippedWeaponId == itemId || _equippedArmorId == itemId;

  int get strength => _strBase + _getEquipmentBonus('STR');
  int get vitality => _vitBase + _getEquipmentBonus('VIT');
  int get agility => _agilityBase + _getEquipmentBonus('AGI');
  int get intelligence => _intBase + _getEquipmentBonus('INT');

  int _getEquipmentBonus(String stat) {
    int bonus = 0;
    for (var id in [_equippedWeaponId, _equippedArmorId]) {
      if (id != null) {
        final item = ShopRepository.items.firstWhere((i) => i.id == id);
        bonus += item.stats[stat] ?? 0;
      }
    }
    return bonus;
  }

  int get manaCrystals => _manaCrystals;
  int get level => _level;
  int get prevLevel => _prevLevel;
  double get hp => _hp;
  double get maxHp => _maxHp;
  double get prevMaxHp => _prevMaxHp;
  double get mp => _mp;
  double get maxMp => _maxMp;
  String get rank => _rank;
  String get name => _name;
  String get title => _title;
  bool get showLevelUpOverlay => _showLevelUpOverlay;
  bool get showRankUpOverlay => _showRankUpOverlay;
  bool get showJobChangeOverlay => _showJobChangeOverlay;
  String get pendingJobTitle => _pendingJobTitle;
  Color get pendingJobColor => _pendingJobColor;
  String get pendingJobDescription => _pendingJobDescription;

  Color get jobColor => _getJobColor(_level);
  String get job => _getJobTitle(_level);
  bool get isQuestActive => _isQuestActive;
  int get dayType => DateTime.now().day % 2 == 0 ? 1 : 2;

  String get questHeaderDescription {
    String jobTitle = _getJobTitle(_level);
    if (jobTitle == 'PLAYER') {
      return 'BASIC CONDITIONING';
    }
    if (jobTitle == 'NECROMANCER') {
      return 'UNDEAD ENDURANCE TRAINING';
    }
    if (jobTitle == 'SHADOW LORD' || jobTitle == 'SHADOW MONARCH') {
      return 'SHADOW TRAINING';
    }
    return 'ABSOLUTE MONARCH CONDITIONING';
  }

  int get questXpReward => (10 * pow(1.12, _level)).round();
  int get questManaCrystalReward => (50 * pow(1.12, _level - 1)).round();

  String get rankDescription => "You have evolved into a\n$_rank";

  void setQuestActive(bool active) {
    _isQuestActive = active;
    notifyListeners();
  }

  String claimQuestRewards(int xpReward, int mcReward) {
    _manaCrystals += mcReward;
    _currentXp += xpReward;
    _prevLevel = _level;
    _prevMaxHp = _maxHp;

    bool leveledUp = false;
    String oldRank = _rank;

    // --- Dynamic Leveling Logic with XP Carry-Over ---
    while (_currentXp >= _maxXp) {
      // Check for Level Lock
      if (_level == 40 || _level == 50 || _level == 80) {
        if (!_isJobQuestActive && !_canAutoAdvance(_level)) {
          // Trigger Job Quest
          _startJobQuest(_level);
          break; // Stay at current level
        } else if (_isJobQuestActive) {
          // Stay at current level until quest finished
          break;
        }
      }

      _currentXp -= _maxXp;
      _level++;
      leveledUp = true;
      _maxXp = (_level * 100) * 1.5; // Recalculate cap for the next level
      _availableStatPoints += 5;
      _showLevelUpOverlay = true;

      // Only check automatic evolutions (like 81+) if they don't have a quest lock
      if (_level == 81 && !_hasReachedMonarchOfShadows) {
        _hasReachedMonarchOfShadows = true;
        _triggerJobChange(
          "THE MONARCH OF SHADOWS",
          const Color(0xFFBB00FF),
          "You have ascended beyond mortality. The shadows themselves bow to your absolute will.",
        );
      }
    }

    _recalculateStats();
    if (leveledUp) {
      _hp = _maxHp;
      _mp = _maxMp;
      _rank = _getRankName(_level);
      if (_rank != oldRank) {
        _showRankUpOverlay = true;
      }
    }

    _saveData();
    notifyListeners();
    _currentTip = _tips[Random().nextInt(_tips.length)];
    return _currentTip;
  }

  bool _canAutoAdvance(int level) {
    if (level == 40) return _hasReachedNecromancer;
    if (level == 50) return _hasReachedShadowLord;
    if (level == 80) return _hasReachedShadowMonarch;
    return true;
  }

  void _startJobQuest(int level) {
    _isJobQuestActive = true;
    _jobQuestDeadline = DateTime.now().add(const Duration(hours: 72));
    _jobQuestTriggerLevel = level;

    if (level == 40) {
      _pendingJobQuestTitle = '[ JOB CHANGE QUEST: NECROMANCER ]';
      _pendingJobQuestDescription =
          'A quest has arrived to test your worthiness. Accept the trial to transcend the title of PLAYER?';
    } else if (level == 50) {
      _pendingJobQuestTitle = '[ JOB CHANGE QUEST: SHADOW LORD ]';
      _pendingJobQuestDescription =
          'A quest has arrived to test your worthiness. Accept the trial to transcend the title of NECROMANCER?';
    } else if (level == 80) {
      _pendingJobQuestTitle = '[ JOB CHANGE QUEST: SHADOW MONARCH ]';
      _pendingJobQuestDescription =
          'A quest has arrived to test your worthiness. Accept the trial to transcend the title of SHADOW LORD?';
    }

    _showJobQuestOverlay = true;
    _saveData();
    _checkJobQuestTimer();
  }

  void acceptJobQuest() {
    _showJobQuestOverlay = false;
    notifyListeners();
  }

  void completeJobQuest() {
    if (!_isJobQuestActive || _jobQuestTriggerLevel == null) return;
    int triggerLevel = _jobQuestTriggerLevel!;

    _isJobQuestActive = false;
    _jobQuestDeadline = null;
    _jobQuestTriggerLevel = null;
    _showJobQuestSuccessOverlay = true;

    if (triggerLevel == 40) {
      _hasReachedNecromancer = true;
      _triggerJobChange(
        "NECROMANCER",
        const Color(0xFF9D00FF),
        "A dark path has chosen you. You can now extract shadows from the fallen.",
      );
    } else if (triggerLevel == 50) {
      _hasReachedShadowLord = true;
      _triggerJobChange(
        "SHADOW LORD",
        const Color(0xFF7A00FF),
        "Commanding the spirits of the fallen, you have earned the title of Shadow Lord.",
      );
    } else if (triggerLevel == 80) {
      _hasReachedShadowMonarch = true;
      _triggerJobChange(
        "SHADOW MONARCH",
        const Color(0xFF9D00FF),
        "The power of death is yours to command. Rise as the true ruler of the abyss.",
      );
    }

    _saveData();
    notifyListeners();
  }

  void dismissJobQuestSuccess() {
    _showJobQuestSuccessOverlay = false;
    notifyListeners();
  }

  void _triggerJobChange(String title, Color color, String desc) {
    _pendingJobTitle = title;
    _pendingJobColor = color;
    _pendingJobDescription = desc;
    _showJobChangeOverlay = true;
  }

  void updateProfile({String? name, String? title}) {
    if (name != null) {
      _name = name;
    }
    if (title != null) {
      _title = title;
    }
    _saveData();
    notifyListeners();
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

  void debugExhaustHp() {
    _hp = 0;
    _isHpExhausted = true;
    notifyListeners();
  }

  void debugLevelUp() {
    _prevLevel = _level;
    _prevMaxHp = _maxHp;
    claimQuestRewards(_maxXp.toInt(), 0);
  }

  double get currentXp => _currentXp;
  double get maxXp => _maxXp;
  int get availableStatPoints => _availableStatPoints;

  int get strengthAdded => _strAdded;
  int get vitalityAdded => _vitAdded;
  int get agilityAdded => _agiAdded;
  int get intelligenceAdded => _intAdded;

  void cancelStats() {
    _availableStatPoints += (_strAdded + _vitAdded + _agiAdded + _intAdded);
    _strAdded = 0;
    _vitAdded = 0;
    _agiAdded = 0;
    _intAdded = 0;
    notifyListeners();
  }

  void confirmStats() {
    _strBase += _strAdded;
    _vitBase += _vitAdded;
    _agilityBase += _agiAdded;
    _intBase += _intAdded;
    _strAdded = 0;
    _vitAdded = 0;
    _agiAdded = 0;
    _intAdded = 0;
    _saveData();
    notifyListeners();
  }

  void increaseAttribute(String attr) {
    if (_availableStatPoints <= 0) {
      _showInsufficientPointsOverlay = true;
      notifyListeners();
      return;
    }
    switch (attr.toUpperCase()) {
      case 'STR':
        _strAdded++;
        break;
      case 'VIT':
        _vitAdded++;
        break;
      case 'AGI':
        _agiAdded++;
        break;
      case 'INT':
        _intAdded++;
        break;
    }
    _availableStatPoints--;
    if (_availableStatPoints == 0) {
      _showPointsExhaustedOverlay = true;
    }
    notifyListeners();
  }

  bool get isLowHp => (_hp / _maxHp) <= 0.1;
  bool get isHpExhausted => _isHpExhausted;
  bool get showInsufficientPointsOverlay => _showInsufficientPointsOverlay;
  bool get showPointsExhaustedOverlay => _showPointsExhaustedOverlay;

  void dismissInsufficientPoints() {
    _showInsufficientPointsOverlay = false;
    notifyListeners();
  }

  void dismissPointsExhausted() {
    _showPointsExhaustedOverlay = false;
    notifyListeners();
  }

  void incrementStatPoints(int amount) {
    _availableStatPoints += amount;
    notifyListeners();
  }

  void debugResetStats() {
    _level = 1;
    _currentXp = 0;
    _strBase = 18;
    _vitBase = 13;
    _agilityBase = 15;
    _intBase = 11;
    _availableStatPoints = 5;
    _isJobQuestActive = false;
    _jobQuestDeadline = null;
    _hasReachedNecromancer = false;
    _hasReachedShadowLord = false;
    _hasReachedShadowMonarch = false;
    _hasReachedMonarchOfShadows = false;
    _recalculateStats();
    _saveData();
    notifyListeners();
  }

  String getQuestDifficulty(String id, String baseGoal) {
    if (!_isJobQuestActive) return baseGoal;

    return baseGoal.replaceAllMapped(RegExp(r'\d+'), (match) {
      int value = int.parse(match.group(0)!);
      return (value * 2).toString();
    });
  }

  double get tierProgress {
    if (!_hasReachedNecromancer) return (_level - 1) / (40 - 1);
    if (!_hasReachedShadowLord) return (_level - 40) / (50 - 40);
    if (!_hasReachedShadowMonarch) return (_level - 50) / (79 - 50);
    return (_level - 80) / (125 - 80);
  }

  String get tierName {
    if (!_hasReachedNecromancer) return "PLAYER";
    if (!_hasReachedShadowLord) return "NECROMANCER";
    if (!_hasReachedShadowMonarch) return "SHADOW LORD";
    return "MONARCH";
  }

  bool get isAtMilestone => _level == 40 || _level == 50 || _level == 80;

  Future<void> _syncBackgroundDepletion() async {}
  void _startHpDepletion() {
    _hpDepletionTimer?.cancel();
    _hpDepletionTimer = Timer.periodic(const Duration(minutes: 1), (timer) {
      if (_hp > 0) {
        _hp -= 0.1; // Simple depletion logic for now
        if (_hp <= 0) {
          _hp = 0;
          _isHpExhausted = true;
          timer.cancel();
        }
        notifyListeners();
      }
    });
  }

  String _getRankName(int level) {
    if (level <= 15) return 'E-Rank';
    if (level <= 25) return 'D-Rank';
    if (level <= 39) return 'C-Rank';
    if (level <= 50) return 'B-Rank';
    if (level <= 65) return 'A-Rank';
    if (level <= 80) return 'S-Rank';
    if (level <= 125) return 'SS-Rank';
    return 'National Level';
  }

  String _getJobTitle(int level) {
    if (_hasReachedMonarchOfShadows) return 'THE MONARCH OF SHADOWS';
    if (_hasReachedShadowMonarch) return 'SHADOW MONARCH';
    if (_hasReachedShadowLord) return 'SHADOW LORD';
    if (_hasReachedNecromancer) return 'NECROMANCER';
    return 'PLAYER';
  }

  Color _getJobColor(int level) {
    if (_hasReachedMonarchOfShadows) return const Color(0xFFBB00FF);
    if (_hasReachedShadowMonarch) return const Color(0xFF9D00FF);
    if (_hasReachedShadowLord) return const Color(0xFF7A00FF);
    if (_hasReachedNecromancer) return const Color(0xFF9D00FF);
    return const Color(0xFF00FFFF);
  }

  @override
  void dispose() {
    _hpDepletionTimer?.cancel();
    super.dispose();
  }

  // Getters for unused private fields
  bool get showQuestClaimOverlay => _showQuestClaimOverlay;
  String get currentTip => _currentTip;
}
