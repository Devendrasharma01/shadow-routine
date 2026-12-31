import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/player_data_manager.dart';
import '../../registration/data/hunter_class_model.dart';
import 'avatar_selector.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late TextEditingController _nameController;
  String _selectedTitle = 'NONE';

  final FocusNode _nameFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    final playerData = context.read<PlayerDataManager>();
    _nameController = TextEditingController(text: playerData.name);
    _selectedTitle = playerData.title;

    _nameFocus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  void _showTitleLockedModal(BuildContext context) {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.85),
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFF0A0E14),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFF00E5FF), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF00E5FF).withValues(alpha: 0.25),
                blurRadius: 24,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.lock_outline,
                color: Color(0xFF00E5FF),
                size: 36,
              ),
              const SizedBox(height: 14),
              const Text(
                '[ SYSTEM: TITLE CHANGE LOCKED ]',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF00E5FF),
                  fontFamily: 'Courier',
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.4,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Fulfill the required conditions to unlock Class Evolution.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 22),
              GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF00E5FF).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: const Color(0xFF00E5FF),
                      width: 1.5,
                    ),
                  ),
                  child: const Center(
                    child: Text(
                      'CONFIRM',
                      style: TextStyle(
                        color: Color(0xFF00E5FF),
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showTitlePicker(BuildContext context, Color color) {
    final List<String> classes = HunterClass.all.map((c) => c.id).toList();

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF0A0E0E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'SELECT CLASS',
                style: TextStyle(
                  color: color,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 20),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: classes.length,
                  itemBuilder: (context, index) {
                    final className = classes[index];
                    return ListTile(
                      title: Text(
                        className,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                        ),
                      ),
                      onTap: () {
                        setState(() {
                          _selectedTitle = className;
                        });
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final playerData = context.watch<PlayerDataManager>();
    final jobColor = playerData.jobColor;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          _buildGridBackground(jobColor),
          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24.0,
                      vertical: 20,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeader(context, jobColor),
                        const SizedBox(height: 30),
                        _buildProfileAvatar(context, playerData, jobColor),
                        const SizedBox(height: 40),
                        _buildInputField(
                          label: 'NAME',
                          controller: _nameController,
                          focusNode: _nameFocus,
                          accentColor: jobColor,
                        ),
                        const SizedBox(height: 20),
                        _buildLockedJobField(playerData.job, jobColor),
                        const SizedBox(height: 20),
                        _buildTitleDropdown(playerData, jobColor),
                      ],
                    ),
                  ),
                ),
                _buildBottomActions(context, jobColor),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGridBackground(Color color) {
    return Positioned.fill(
      child: CustomPaint(painter: GridPainter(color: color)),
    );
  }

  Widget _buildHeader(BuildContext context, Color color) {
    return Row(
      children: [
        GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            width: 45,
            height: 45,
            decoration: BoxDecoration(
              color: Colors.black,
              border: Border.all(
                color: color.withValues(alpha: 0.4),
                width: 1.5,
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(Icons.chevron_left, color: color, size: 28),
          ),
        ),
        const SizedBox(width: 15),
        Expanded(
          child: Text(
            'PLAYER PROFILE',
            style: TextStyle(
              color: color,
              fontSize: 26,
              fontWeight: FontWeight.w900,
              fontStyle: FontStyle.italic,
              letterSpacing: 1.5,
              shadows: [Shadow(color: color, blurRadius: 12)],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProfileAvatar(
    BuildContext context,
    PlayerDataManager playerData,
    Color color,
  ) {
    return Center(
      child: InkWell(
        onTap: () => AvatarSelector.showCharacterGrid(context),
        child: Stack(
          alignment: Alignment.center,
          children: [
            CustomPaint(
              size: const Size(160, 180),
              painter: HexagonPainter(color: color),
            ),
            SizedBox(
              width: 130,
              height: 150,
              child: ClipPath(
                clipper: HexagonClipper(),
                child: _buildAvatarImage(playerData),
              ),
            ),
            Positioned(
              bottom: 15,
              right: 15,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.black,
                  shape: BoxShape.circle,
                  border: Border.all(color: color, width: 1.5),
                ),
                child: Icon(Icons.edit, color: color, size: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatarImage(PlayerDataManager playerData) {
    if (playerData.currentAvatarAsset != null) {
      return Image.asset(
        playerData.currentAvatarAsset!,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) =>
            const Icon(Icons.person, color: Colors.white24, size: 60),
      );
    } else {
      return const Icon(Icons.person, color: Colors.white24, size: 60);
    }
  }

  Widget _buildLockedJobField(String job, Color color) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.5),
        border: Border.all(color: color.withValues(alpha: 0.2), width: 1.5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'JOB',
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  job.toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
              Icon(Icons.lock, color: color.withValues(alpha: 0.5), size: 18),
            ],
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildTitleDropdown(PlayerDataManager playerData, Color color) {
    final bool canChangeTitle =
        playerData.canChangeTitle && playerData.checkTitleChangeEligibility();

    return GestureDetector(
      onTap: () {
        if (!canChangeTitle) {
          _showTitleLockedModal(context);
          return;
        }
        _showTitlePicker(context, color);
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: canChangeTitle
              ? const Color(0xFF0A0E0E).withValues(alpha: 0.8)
              : Colors.black.withValues(alpha: 0.5),
          border: Border.all(color: color.withValues(alpha: 0.2), width: 1.5),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'TITLE',
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    _selectedTitle.toUpperCase(),
                    style: const TextStyle(
                      color: Colors.grey, // Light grey font as requested
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
                Icon(
                  canChangeTitle ? Icons.arrow_drop_down : Icons.lock,
                  color: canChangeTitle ? color : color.withValues(alpha: 0.5),
                  size: canChangeTitle ? 24 : 18,
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField({
    required String label,
    required TextEditingController controller,
    required FocusNode focusNode,
    required Color accentColor,
  }) {
    final bool isFocused = focusNode.hasFocus;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF0A0E0E).withValues(alpha: 0.8),
        border: Border.all(
          color: isFocused ? accentColor : accentColor.withValues(alpha: 0.2),
          width: 1.5,
        ),
        borderRadius: BorderRadius.circular(8),
        boxShadow: isFocused
            ? [
                BoxShadow(
                  color: accentColor.withValues(alpha: 0.2),
                  blurRadius: 15,
                  spreadRadius: 1,
                ),
              ]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: accentColor,
              fontSize: 11,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.2,
            ),
          ),
          TextField(
            controller: controller,
            focusNode: focusNode,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
            ),
            cursorColor: accentColor,
            decoration: const InputDecoration(
              isDense: true,
              contentPadding: EdgeInsets.symmetric(vertical: 8),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActions(BuildContext context, Color color) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 30),
      child: Row(
        children: [
          Expanded(
            child: _buildActionButton(
              label: 'CANCEL',
              color: const Color(0xFFFF4B6B).withValues(alpha: 0.4),
              textColor: const Color(0xFFFF4B6B),
              onTap: () => Navigator.pop(context),
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: _buildActionButton(
              label: 'SAVE CHANGES',
              color: color,
              textColor: Colors.white,
              onTap: () {
                final playerData = context.read<PlayerDataManager>();
                final bool canChangeTitle =
                    playerData.canChangeTitle &&
                    playerData.checkTitleChangeEligibility();
                playerData.updateProfile(
                  name: _nameController.text,
                  title: canChangeTitle ? _selectedTitle : null,
                );
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text(
                      '[ DATA SYNCHRONIZED ]',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                      ),
                    ),
                    backgroundColor: color.withValues(alpha: 0.9),
                    duration: const Duration(seconds: 1),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
                Navigator.pop(context);
              },
              isPrimary: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required String label,
    required Color color,
    required Color textColor,
    required VoidCallback onTap,
    bool isPrimary = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: Colors.black,
          border: Border.all(color: color, width: 1.5),
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(color: color.withValues(alpha: 0.2), blurRadius: 12),
          ],
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: textColor,
              fontSize: 14,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.2,
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
      ),
    );
  }
}

class GridPainter extends CustomPainter {
  final Color color;
  GridPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.04)
      ..strokeWidth = 1;

    const spacing = 40.0;
    for (double i = 0; i < size.width; i += spacing) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), paint);
    }
    for (double i = 0; i < size.height; i += spacing) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class HexagonPainter extends CustomPainter {
  final Color color;
  HexagonPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final path = Path();
    path.moveTo(size.width * 0.5, 0);
    path.lineTo(size.width, size.height * 0.25);
    path.lineTo(size.width, size.height * 0.75);
    path.lineTo(size.width * 0.5, size.height);
    path.lineTo(0, size.height * 0.75);
    path.lineTo(0, size.height * 0.25);
    path.close();

    canvas.drawPath(path, paint);

    final glowPaint = Paint()
      ..color = color.withValues(alpha: 0.3)
      ..strokeWidth = 4
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6)
      ..style = PaintingStyle.stroke;

    canvas.drawPath(path, glowPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class HexagonClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.moveTo(size.width * 0.5, 0);
    path.lineTo(size.width, size.height * 0.25);
    path.lineTo(size.width, size.height * 0.75);
    path.lineTo(size.width * 0.5, size.height);
    path.lineTo(0, size.height * 0.75);
    path.lineTo(0, size.height * 0.25);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
