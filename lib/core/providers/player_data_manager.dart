import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../features/shop_rewards/data/shop_item.dart';
import '../../features/shop_rewards/data/shop_repository.dart';
import '../../features/settings/logic/settings_provider.dart';
import '../../features/registration/data/hunter_class_model.dart';

class SoloAvatarModel {
  final String name;
  final String title;
  final String assetPath;
  final int unlockLevel;
  final String stageName;
  final bool isLocked;

  SoloAvatarModel({
    required this.name,
    required this.title,
    required this.assetPath,
    required this.unlockLevel,
    required this.stageName,
    this.isLocked = true,
  });
}

class PlayerDataManager with ChangeNotifier {
  // --- Profile Info ---
  String _name = 'SUNG JIN-WOO';
  String _email = '';
  String _title = 'NONE';
  bool _isRegistered = false;
  bool _isLoggedIn = false;
  bool _isInitialized = false;
  bool _isStatPackageApplied = false;
  bool _canChangeTitle = false;
  int _availableStatPoints = 5;
  int _manaCrystals = 12500;

  bool get isRegistered => _isRegistered;
  bool get isLoggedIn => _isLoggedIn;
  bool get isInitialized => _isInitialized;
  bool get isStatPackageApplied => _isStatPackageApplied;
  String get email => _email;
  bool get canChangeTitle => _canChangeTitle;

  bool checkTitleChangeEligibility() {
    // TODO: Add future unlock conditions here
    return false;
  }

  // --- Avatar System ---
  String? _currentAvatarAsset;

  String? get currentAvatarAsset => _currentAvatarAsset;

  List<SoloAvatarModel> get availableAvatars {
    final allAvatars = [
      SoloAvatarModel(
        name: 'Shadow Infant',
        title: 'Rank E Shadow',
        assetPath: 'assets/images/avatars/Shadow Infant.png',
        unlockLevel: 1,
        stageName: 'Stage 1 (E to D-Rank)',
      ),
      SoloAvatarModel(
        name: 'Sung Jinwoo (E-Rank)',
        title: 'Player',
        assetPath: 'assets/images/avatars/Sung Jinwoo (E-Rank).png',
        unlockLevel: 5,
        stageName: 'Stage 1 (E to D-Rank)',
      ),
      SoloAvatarModel(
        name: 'Tank (Ice Bear)',
        title: 'Rank D Shadow',
        assetPath: 'assets/images/avatars/Tank (Ice Bear).png',
        unlockLevel: 10,
        stageName: 'Stage 1 (E to D-Rank)',
      ),
      SoloAvatarModel(
        name: 'Yoo Jinho',
        title: 'Guild Vice-Master',
        assetPath: 'assets/images/avatars/Yoo Jinho.png',
        unlockLevel: 15,
        stageName: 'Stage 2 (C to B-Rank)',
      ),
      SoloAvatarModel(
        name: 'Iron (Kim Chul)',
        title: 'Rank B Shadow',
        assetPath: 'assets/images/avatars/Iron (Kim Chul).png',
        unlockLevel: 20,
        stageName: 'Stage 2 (C to B-Rank)',
      ),
      SoloAvatarModel(
        name: 'Woo Jinchul',
        title: 'HSD Chairman',
        assetPath: 'assets/images/avatars/Woo Jinchul.png',
        unlockLevel: 25,
        stageName: 'Stage 2 (C to B-Rank)',
      ),
      SoloAvatarModel(
        name: 'Blood-Red Commander Igris',
        title: 'Rank A Shadow',
        assetPath: 'assets/images/avatars/Blood-Red Commander Igris.png',
        unlockLevel: 30,
        stageName: 'Stage 3 (A-Rank)',
      ),
      SoloAvatarModel(
        name: 'Choi Jong-In',
        title: 'The Ultimate Soldier',
        assetPath: 'assets/images/avatars/Choi Jong-In.png',
        unlockLevel: 35,
        stageName: 'Stage 3 (A-Rank)',
      ),
      SoloAvatarModel(
        name: 'Tusk (High Orc Shaman)',
        title: 'High Orc Shaman',
        assetPath: 'assets/images/avatars/Tusk (High Orc Shaman).png',
        unlockLevel: 40,
        stageName: 'Stage 3 (A-Rank)',
      ),
      SoloAvatarModel(
        name: 'Cha Hae-In',
        title: 'The Dancer',
        assetPath: 'assets/images/avatars/Cha Hae-In.png',
        unlockLevel: 50,
        stageName: 'Stage 4 (S-Rank)',
      ),
      SoloAvatarModel(
        name: 'Beru (Ant King)',
        title: 'Ant King',
        assetPath: 'assets/images/avatars/Beru (Ant King).png',
        unlockLevel: 60,
        stageName: 'Stage 4 (S-Rank)',
      ),
      SoloAvatarModel(
        name: 'Thomas Andre',
        title: 'Goliath',
        assetPath: 'assets/images/avatars/Thomas Andre.png',
        unlockLevel: 70,
        stageName: 'Stage 4 (S-Rank)',
      ),
      SoloAvatarModel(
        name: 'Kaisel (Wyvern)',
        title: 'Sky Shadow',
        assetPath: 'assets/images/avatars/Kaisel (Wyvern).png',
        unlockLevel: 80,
        stageName: 'Stage 5 (Monarch Level)',
      ),
      SoloAvatarModel(
        name: 'Grand Marshal Bellion',
        title: 'Grand-Marshal',
        assetPath: 'assets/images/avatars/Grand Marshal Bellion.png',
        unlockLevel: 90,
        stageName: 'Stage 5 (Monarch Level)',
      ),
      SoloAvatarModel(
        name: 'Shadow Monarch Jinwoo',
        title: 'Monarch of Shadows',
        assetPath: 'assets/images/avatars/Sung Jinwoo.png',
        unlockLevel: 100,
        stageName: 'Stage 5 (Monarch Level)',
      ),
    ];

    return allAvatars
        .map(
          (a) => SoloAvatarModel(
            name: a.name,
            title: a.title,
            assetPath: a.assetPath,
            unlockLevel: a.unlockLevel,
            stageName: a.stageName,
            isLocked: _level < a.unlockLevel,
          ),
        )
        .toList();
  }

  void updateAvatarAsset(String assetPath) {
    _currentAvatarAsset = assetPath;
    _saveData();
    notifyListeners();
  }

  void setAvatarAsset(String assetPath) => updateAvatarAsset(assetPath);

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
      _isHpRecovering = true;
      notifyListeners();
      Timer(const Duration(seconds: 2), () {
        _isHpRecovering = false;
        notifyListeners();
      });
      _saveData();
    }
  }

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

  int _prevLevel = 1;
  double _prevMaxHp = 50.0;
  Timer? _hpDepletionTimer;
  bool _showLevelUpOverlay = false;
  bool _isHpExhausted = false;

  bool _showJobChangeOverlay = false;
  String _pendingJobTitle = '';
  Color _pendingJobColor = Colors.white;
  String _pendingJobDescription = '';

  bool _isJobQuestActive = false;
  DateTime? _jobQuestDeadline;
  int? _jobQuestTriggerLevel;
  bool _showJobQuestOverlay = false;
  bool _showJobQuestSuccessOverlay = false;

  bool get isJobQuestActive => _isJobQuestActive;
  DateTime? get jobQuestDeadline => _jobQuestDeadline;
  bool get showJobQuestOverlay => _showJobQuestOverlay;
  bool get showJobQuestSuccessOverlay => _showJobQuestSuccessOverlay;

  // Mapping Matrix for Job Quest UI configurations
  Map<String, dynamic> get currentJobQuestConfig {
    final level = _jobQuestTriggerLevel ?? _level;
    if (level <= 40) {
      return {
        'header': '[ JOB CHANGE QUEST: NECROMANCER ]',
        'description':
            'A quest has arrived to test your worthiness. Do you accept the trial to transcend the title of PLAYER and claim control over the dead?',
        'color': const Color(0xFFFF0033), // Neon Crimson Red
        'buttonText': 'ACCEPT',
      };
    } else if (level <= 65) {
      return {
        'header': '[ JOB CHANGE QUEST: SHADOW LORD ]',
        'description':
            'Command the legions of the fallen. Do you accept the trial to transcend the title of NECROMANCER and ascend as the SHADOW LORD?',
        'color': const Color(0xFF9D00FF), // Intense Deep Violet
        'buttonText': 'CLAIM POWER',
      };
    } else {
      return {
        'header': '[ JOB CHANGE QUEST: THE MONARCH OF SHADOWS ]',
        'description':
            'The final throne awaits. Do you accept the ultimate trial to transcend the title of SHADOW LORD and become the true MONARCH OF SHADOWS?',
        'color': const Color(0xFF00D1FF), // Electric Cyan
        'buttonText': 'ASCEND THE THRONE',
      };
    }
  }

  bool _hasReachedNecromancer = false;
  bool _hasReachedShadowLord = false;
  bool _hasReachedShadowMonarch = false;
  bool _hasReachedMonarchOfShadows = false;

  int _strBase = 18;
  int _vitBase = 13;
  int _agilityBase = 15;
  int _intBase = 11;
  int _strAdded = 0;
  int _vitAdded = 0;
  int _agiAdded = 0;
  int _intAdded = 0;

  bool _showInsufficientPointsOverlay = false;
  bool _showPointsExhaustedOverlay = false;

  final List<String> _ownedItemIds = [];
  String? _equippedWeaponId;
  String? _equippedArmorId;

  bool _isQuestActive = false;
  int _dailyQuestsCompleted = 0;
  final bool _showQuestClaimOverlay = false;
  SettingsProvider? _settingsProvider;

  void updateSettings(SettingsProvider settings) {
    _settingsProvider = settings;
    if (_settingsProvider?.debugMode == true && _isJobQuestActive) {
      _checkJobQuestTimer();
    }
    notifyListeners();
  }

  String _currentTip = '';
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
    try {
      await _loadFromPrefs();
      _recalculateStats();
      await _syncBackgroundDepletion();
      _startHpDepletion();
      _rank = _getRankName(_level);
      _checkJobQuestTimer();
    } finally {
      _isInitialized = true;
      notifyListeners();
    }
  }

  void _checkJobQuestTimer() {
    if (_isJobQuestActive && _jobQuestDeadline != null) {
      if (DateTime.now().isAfter(_jobQuestDeadline!)) {
        completeJobQuest();
      } else {
        Timer(_jobQuestDeadline!.difference(DateTime.now()), () {
          _checkJobQuestTimer();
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
      _email = prefs.getString('player_email') ?? '';
      _title = prefs.getString('player_title') ?? 'NONE';
      _isRegistered = prefs.getBool('is_registered') ?? false;
      // Legacy pre-login installs have is_registered == true without is_logged_in.
      _isLoggedIn = prefs.getBool('is_logged_in') ?? _isRegistered;
      _isStatPackageApplied = prefs.getBool('stat_package_applied') ?? false;
      _canChangeTitle = prefs.getBool('can_change_title') ?? false;
      _level = prefs.getInt('player_level') ?? 1;
      _manaCrystals = prefs.getInt('player_mana_crystals') ?? 12500;
      _maxXp = (_level * 100) * 1.5;
      _currentXp = prefs.getDouble('player_xp') ?? 0.0;
      _strBase = prefs.getInt('player_str') ?? 18;
      _vitBase = prefs.getInt('player_vit') ?? 13;
      _agilityBase =
          prefs.getInt('player_agi') ?? prefs.getInt('player_agility') ?? 15;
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
      if (deadlineStr != null) _jobQuestDeadline = DateTime.parse(deadlineStr);
      _jobQuestTriggerLevel = prefs.getInt('job_quest_trigger_level');
      _ownedItemIds.clear();
      _ownedItemIds.addAll(prefs.getStringList('player_owned_items') ?? []);
      _equippedWeaponId = prefs.getString('player_equipped_weapon');
      _equippedArmorId = prefs.getString('player_equipped_armor');
      _currentAvatarAsset = prefs.getString('player_avatar_asset');
      notifyListeners();
    } catch (e) {
      debugPrint("Error loading player data: $e");
    }
  }

  Future<void> _saveData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('player_name', _name);
      await prefs.setString('player_email', _email);
      await prefs.setString('player_title', _title);
      await prefs.setBool('is_registered', _isRegistered);
      await prefs.setBool('is_logged_in', _isLoggedIn);
      await prefs.setBool('stat_package_applied', _isStatPackageApplied);
      await prefs.setBool('can_change_title', _canChangeTitle);
      await prefs.setInt('player_level', _level);
      await prefs.setDouble('player_hp', _hp);
      await prefs.setDouble('player_mp', _mp);
      await prefs.setDouble('player_xp', _currentXp);
      await prefs.setInt('player_str', _strBase);
      await prefs.setInt('player_vit', _vitBase);
      await prefs.setInt('player_agi', _agilityBase);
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
      }
      if (_equippedArmorId != null) {
        await prefs.setString('player_equipped_armor', _equippedArmorId!);
      }
      if (_currentAvatarAsset != null) {
        await prefs.setString('player_avatar_asset', _currentAvatarAsset!);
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
    _maxHp = 50 + (_level * 13.05) + (vitality * 10.0);
    _maxMp = 100 + (_level * 15.0) + (intelligence * 10.0);
    _maxXp = (_level * 100) * 1.5;
    if (_hp == -1.0) _hp = _maxHp;
    if (_mp == -1.0) _mp = _maxMp;
    _hp = _hp.clamp(0.0, _maxHp);
    _mp = _mp.clamp(0.0, _maxMp);
  }

  /// Registers a new Hunter on first launch and applies the chosen class's
  /// Starting Stat Package once.
  Future<void> registerHunter({
    required String name,
    required String email,
    required HunterClass hunterClass,
  }) async {
    _name = name.trim().toUpperCase();
    _email = email.trim();
    _title = hunterClass.id;
    _level = 1;
    _currentXp = 0;
    _rank = _getRankName(_level);
    _canChangeTitle = false;

    // Ensure initial job remains locked as PLAYER.
    _hasReachedNecromancer = false;
    _hasReachedShadowLord = false;
    _hasReachedShadowMonarch = false;
    _hasReachedMonarchOfShadows = false;
    _isJobQuestActive = false;
    _jobQuestDeadline = null;
    _jobQuestTriggerLevel = null;

    if (!_isStatPackageApplied) {
      _strBase = 18 + hunterClass.strBoost;
      _vitBase = 13 + hunterClass.vitBoost;
      _agilityBase = 15 + hunterClass.agiBoost;
      _intBase = 11 + hunterClass.intBoost;
      _isStatPackageApplied = true;
    }

    _recalculateStats();
    _hp = _maxHp;
    _mp = _maxMp;
    _isHpExhausted = false;
    _isRegistered = true;
    _isLoggedIn = true;

    await _saveData();
    notifyListeners();
  }

  /// Marks the user logged in, reloads their saved profile & inventory from
  /// local storage, and persists is_logged_in = true.
  Future<void> completeLogin() async {
    await _loadFromPrefs();
    _isLoggedIn = true;
    _recalculateStats();
    _rank = _getRankName(_level);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_logged_in', true);
    notifyListeners();
  }

  /// Disconnects the current session without deleting saved progress.
  Future<void> logout() async {
    _isLoggedIn = false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_logged_in', false);
    notifyListeners();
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
    if (jobTitle == 'PLAYER') return 'BASIC CONDITIONING';
    if (jobTitle == 'NECROMANCER') return 'UNDEAD ENDURANCE TRAINING';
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

  void applyPenalty() {
    if (_level > 1) {
      _level--;
    }
    _currentXp = 0;
    _recalculateStats();
    _rank = _getRankName(_level);
    _saveData();
    notifyListeners();
  }

  String claimQuestRewards(int xpReward, int mcReward) {
    _manaCrystals += mcReward;
    _currentXp += xpReward;
    _dailyQuestsCompleted++;
    _prevLevel = _level;
    _prevMaxHp = _maxHp;
    _processLevelUp();
    _currentTip = _tips[Random().nextInt(_tips.length)];
    return _currentTip;
  }

  void _processLevelUp() {
    bool leveledUp = false;
    String oldRank = _rank;
    while (_currentXp >= _maxXp) {
      if (_level == 40 || _level == 65 || _level == 100) {
        if (!_isJobQuestActive && !_canAutoAdvance(_level)) {
          _startJobQuest(_level);
          break;
        } else if (_isJobQuestActive) {
          break;
        }
      }
      _currentXp -= _maxXp;
      _level++;
      leveledUp = true;
      _maxXp = (_level * 100) * 1.5;
      _availableStatPoints += 5;
      _showLevelUpOverlay = true;

      // Automatic evolution check for post-milestone transitions
      if (_level == 101 && !_hasReachedMonarchOfShadows) {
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
      if (_rank != oldRank) _showRankUpOverlay = true;
    }
    _saveData();
    notifyListeners();
  }

  bool _canAutoAdvance(int level) {
    if (level == 40) return _hasReachedNecromancer;
    if (level == 65) return _hasReachedShadowLord;
    if (level == 100) return _hasReachedShadowMonarch;
    return true;
  }

  void _startJobQuest(int level) {
    _isJobQuestActive = true;
    _dailyQuestsCompleted = 0;
    final bool isDebug = _settingsProvider?.debugMode ?? false;
    final Duration duration = isDebug
        ? const Duration(seconds: 2)
        : const Duration(hours: 72);
    _jobQuestDeadline = DateTime.now().add(duration);
    _jobQuestTriggerLevel = level;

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
    final bool isDebug = _settingsProvider?.debugMode ?? false;
    if (!isDebug && _dailyQuestsCompleted < 8) {
      _failJobQuest();
      return;
    }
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
    } else if (triggerLevel == 65) {
      _hasReachedShadowLord = true;
      _triggerJobChange(
        "SHADOW LORD",
        const Color(0xFF7A00FF),
        "Commanding the spirits of the fallen, you have earned the title of Shadow Lord.",
      );
    } else if (triggerLevel == 100) {
      _hasReachedShadowMonarch = true;
      _triggerJobChange(
        "SHADOW MONARCH",
        const Color(0xFF9D00FF),
        "The power of death is yours to command. Rise as the true ruler of the abyss.",
      );
    }
    _saveData();
    _processLevelUp();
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
    if (name != null) _name = name;
    if (title != null) _title = title;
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
    _recalculateStats();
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
    if (_availableStatPoints == 0) _showPointsExhaustedOverlay = true;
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
    if (!_hasReachedShadowLord) return (_level - 40) / (65 - 40);
    if (!_hasReachedShadowMonarch) return (_level - 65) / (99 - 65);
    return (_level - 100) / (125 - 100);
  }

  String get tierName {
    if (!_hasReachedNecromancer) return "PLAYER";
    if (!_hasReachedShadowLord) return "NECROMANCER";
    if (!_hasReachedShadowMonarch) return "SHADOW LORD";
    return "MONARCH";
  }

  bool get isAtMilestone => _level == 40 || _level == 65 || _level == 100;

  Future<void> _syncBackgroundDepletion() async {}
  void _startHpDepletion() {
    _hpDepletionTimer?.cancel();
    _hpDepletionTimer = Timer.periodic(const Duration(minutes: 1), (timer) {
      if (_hp > 0) {
        _hp -= 0.1;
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

  bool get showQuestClaimOverlay => _showQuestClaimOverlay;
  String get currentTip => _currentTip;
}
