import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/player_data_manager.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/solo_avatar.dart';

class AvatarSelectionGrid extends StatefulWidget {
  const AvatarSelectionGrid({super.key});

  @override
  State<AvatarSelectionGrid> createState() => _AvatarSelectionGridState();
}

class _AvatarSelectionGridState extends State<AvatarSelectionGrid> {
  final List<SoloAvatar> avatars = [
    // Stage 1
    SoloAvatar(
      name: 'Shadow Infant',
      title: 'Rank E Shadow',
      assetPath: 'assets/images/avatars/Shadow Infant.png',
      unlockLevel: 1,
      stageName: 'Stage 1 (E to D-Rank)',
    ),
    SoloAvatar(
      name: 'Sung Jinwoo (E-Rank)',
      title: 'Player',
      assetPath: 'assets/images/avatars/Sung Jinwoo (E-Rank).png',
      unlockLevel: 5,
      stageName: 'Stage 1 (E to D-Rank)',
    ),
    SoloAvatar(
      name: 'Tank (Ice Bear)',
      title: 'Rank D Shadow',
      assetPath: 'assets/images/avatars/Tank (Ice Bear).png',
      unlockLevel: 10,
      stageName: 'Stage 1 (E to D-Rank)',
    ),
    // Stage 2
    SoloAvatar(
      name: 'Yoo Jinho',
      title: 'Guild Vice-Master',
      assetPath: 'assets/images/avatars/Yoo Jinho.png',
      unlockLevel: 15,
      stageName: 'Stage 2 (C to B-Rank)',
    ),
    SoloAvatar(
      name: 'Iron (Kim Chul)',
      title: 'Rank B Shadow',
      assetPath: 'assets/images/avatars/Iron (Kim Chul).png',
      unlockLevel: 20,
      stageName: 'Stage 2 (C to B-Rank)',
    ),
    SoloAvatar(
      name: 'Woo Jinchul',
      title: 'HSD Chairman',
      assetPath: 'assets/images/avatars/Woo Jinchul.png',
      unlockLevel: 25,
      stageName: 'Stage 2 (C to B-Rank)',
    ),
    // Stage 3
    SoloAvatar(
      name: 'Blood-Red Commander Igris',
      title: 'Rank A Shadow',
      assetPath: 'assets/images/avatars/Blood-Red Commander Igris.png',
      unlockLevel: 30,
      stageName: 'Stage 3 (A-Rank)',
    ),
    SoloAvatar(
      name: 'Choi Jong-In',
      title: 'The Ultimate Soldier',
      assetPath: 'assets/images/avatars/Choi Jong-In.png',
      unlockLevel: 35,
      stageName: 'Stage 3 (A-Rank)',
    ),
    SoloAvatar(
      name: 'Tusk (High Orc Shaman)',
      title: 'High Orc Shaman',
      assetPath: 'assets/images/avatars/Tusk (High Orc Shaman).png',
      unlockLevel: 40,
      stageName: 'Stage 3 (A-Rank)',
    ),
    // Stage 4
    SoloAvatar(
      name: 'Cha Hae-In',
      title: 'The Dancer',
      assetPath: 'assets/images/avatars/Cha Hae-In.png',
      unlockLevel: 50,
      stageName: 'Stage 4 (S-Rank)',
    ),
    SoloAvatar(
      name: 'Beru (Ant King)',
      title: 'Ant King',
      assetPath: 'assets/images/avatars/Beru (Ant King).png',
      unlockLevel: 60,
      stageName: 'Stage 4 (S-Rank)',
    ),
    SoloAvatar(
      name: 'Thomas Andre',
      title: 'Goliath',
      assetPath: 'assets/images/avatars/Thomas Andre.png',
      unlockLevel: 70,
      stageName: 'Stage 4 (S-Rank)',
    ),
    // Stage 5
    SoloAvatar(
      name: 'Kaisel (Wyvern)',
      title: 'Sky Shadow',
      assetPath: 'assets/images/avatars/Kaisel (Wyvern).png',
      unlockLevel: 80,
      stageName: 'Stage 5 (Monarch Level)',
    ),
    SoloAvatar(
      name: 'Grand Marshal Bellion',
      title: 'Grand-Marshal',
      assetPath: 'assets/images/avatars/Grand Marshal Bellion.png',
      unlockLevel: 90,
      stageName: 'Stage 5 (Monarch Level)',
    ),
    SoloAvatar(
      name: 'Shadow Monarch Jinwoo',
      title: 'Monarch of Shadows',
      assetPath: 'assets/images/avatars/Sung Jinwoo.png',
      unlockLevel: 100,
      stageName: 'Stage 5 (Monarch Level)',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final playerLevel = context.watch<PlayerDataManager>().level;
    final groupedAvatars = _groupAvatarsByStage();

    return Container(
      decoration: BoxDecoration(
        color: Colors.black87,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border.all(
          color: AppColors.cyan.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: groupedAvatars.keys.length,
              itemBuilder: (context, index) {
                String stageName = groupedAvatars.keys.elementAt(index);
                List<SoloAvatar> stageAvatars = groupedAvatars[stageName]!;
                return _buildStageSection(stageName, stageAvatars, playerLevel);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppColors.cyan.withValues(alpha: 0.2)),
        ),
      ),
      child: Center(
        child: Text(
          '[ AVATAR SELECTION ]',
          style: TextStyle(
            color: AppColors.cyan,
            fontSize: 18,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
            shadows: [Shadow(color: AppColors.cyan, blurRadius: 8)],
          ),
        ),
      ),
    );
  }

  Map<String, List<SoloAvatar>> _groupAvatarsByStage() {
    Map<String, List<SoloAvatar>> groups = {};
    for (var avatar in avatars) {
      groups.putIfAbsent(avatar.stageName, () => []).add(avatar);
    }
    return groups;
  }

  Widget _buildStageSection(
    String stageName,
    List<SoloAvatar> stageAvatars,
    int playerLevel,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 8.0),
          child: Text(
            stageName.toUpperCase(),
            style: TextStyle(
              color: AppColors.cyan.withValues(alpha: 0.7),
              fontSize: 14,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.5,
            ),
          ),
        ),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.8,
          ),
          itemCount: stageAvatars.length,
          itemBuilder: (context, index) {
            return AvatarTile(
              avatar: stageAvatars[index],
              playerLevel: playerLevel,
            );
          },
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

class AvatarTile extends StatefulWidget {
  final SoloAvatar avatar;
  final int playerLevel;

  const AvatarTile({
    super.key,
    required this.avatar,
    required this.playerLevel,
  });

  @override
  State<AvatarTile> createState() => _AvatarTileState();
}

class _AvatarTileState extends State<AvatarTile>
    with SingleTickerProviderStateMixin {
  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _shakeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _shakeController, curve: Curves.elasticIn),
    );
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  void _triggerShake() {
    HapticFeedback.vibrate();
    _shakeController.forward(from: 0);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '[ ACCESS DENIED: INSUFFICIENT LEVEL ]',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.red, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.black87,
        duration: const Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.only(
          bottom: MediaQuery.of(context).size.height * 0.4,
          left: 50,
          right: 50,
        ),
      ),
    );
  }

  void _selectAvatar() {
    final player = context.read<PlayerDataManager>();
    player.updateAvatarAsset(widget.avatar.assetPath);

    // Close the avatar selection modal immediately
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    bool isUnlocked = widget.playerLevel >= widget.avatar.unlockLevel;

    return AnimatedBuilder(
      animation: _shakeAnimation,
      builder: (context, child) {
        final sineValue =
            (1.0 - _shakeController.value) *
            8.0 *
            ((((_shakeController.value * 10) % 2) < 1) ? 1 : -1);
        return Transform.translate(offset: Offset(sineValue, 0), child: child);
      },
      child: GestureDetector(
        onTap: isUnlocked ? _selectAvatar : _triggerShake,
        child: Column(
          children: [
            Expanded(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Hexagonal Boundary
                  ClipPath(
                    clipper: HexagonClipper(),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: isUnlocked
                              ? [
                                  AppColors.cyan,
                                  AppColors.cyan.withValues(alpha: 0.3),
                                ]
                              : [Colors.grey.shade800, Colors.grey.shade900],
                        ),
                      ),
                      padding: const EdgeInsets.all(2),
                      child: ClipPath(
                        clipper: HexagonClipper(),
                        child: Container(
                          color: Colors.black,
                          child: ColorFiltered(
                            colorFilter: isUnlocked
                                ? const ColorFilter.mode(
                                    Colors.transparent,
                                    BlendMode.multiply,
                                  )
                                : const ColorFilter.matrix([
                                    0.2126,
                                    0.7152,
                                    0.0722,
                                    0,
                                    0,
                                    0.2126,
                                    0.7152,
                                    0.0722,
                                    0,
                                    0,
                                    0.2126,
                                    0.7152,
                                    0.0722,
                                    0,
                                    0,
                                    0,
                                    0,
                                    0,
                                    1,
                                    0,
                                  ]),
                            child: Opacity(
                              opacity: isUnlocked ? 1.0 : 0.4,
                              child: Image.asset(
                                widget.avatar.assetPath,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    const Icon(
                                      Icons.person,
                                      color: Colors.white24,
                                      size: 40,
                                    ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Lock Icon
                  if (!isUnlocked)
                    const Icon(
                      Icons.lock,
                      color: Colors.amber, // Gold Padlock
                      size: 28,
                    ),

                  // Bottom Lock Banner
                  if (!isUnlocked)
                    Positioned(
                      bottom: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.cyan, // Cyan Banner
                          borderRadius: BorderRadius.circular(2),
                        ),
                        child: Text(
                          '[ LOCK: LVL ${widget.avatar.unlockLevel} ]',
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 7,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              widget.avatar.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: isUnlocked ? Colors.white : Colors.white38,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HexagonClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    final w = size.width;
    final h = size.height;
    path.moveTo(w * 0.5, 0);
    path.lineTo(w, h * 0.25);
    path.lineTo(w, h * 0.75);
    path.lineTo(w * 0.5, h);
    path.lineTo(0, h * 0.75);
    path.lineTo(0, h * 0.25);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
