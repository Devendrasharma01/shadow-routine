import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:audioplayers/audioplayers.dart';
import '../logic/user_provider.dart';
import '../logic/stats_provider.dart';

class UniversalInAppWarningOverlay extends StatefulWidget {
  final String habitId;
  final String habitName;
  final String habitType;

  const UniversalInAppWarningOverlay({
    super.key,
    required this.habitId,
    required this.habitName,
    required this.habitType,
  });

  @override
  State<UniversalInAppWarningOverlay> createState() =>
      _UniversalInAppWarningOverlayState();
}

class _UniversalInAppWarningOverlayState
    extends State<UniversalInAppWarningOverlay>
    with TickerProviderStateMixin {
  late AnimationController _borderController;
  late AnimationController _textController;
  final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    _borderController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat(reverse: true);

    _textController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    )..repeat(reverse: true);

    _playTechChime();
  }

  Future<void> _playTechChime() async {
    try {
      await _audioPlayer.play(AssetSource('sounds/tech_chime.mp3'));
    } catch (e) {
      debugPrint("Sound error: $e");
    }
  }

  Future<void> _playSuccessSound() async {
    try {
      await _audioPlayer.play(AssetSource('sounds/system_success.mp3'));
    } catch (e) {
      debugPrint("Sound error: $e");
    }
  }

  @override
  void dispose() {
    _borderController.dispose();
    _textController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const crimson = Color(0xFFFF0033);
    const neonCyan = Color(0xFF00D1FF);
    final bool isWater = widget.habitType == 'water';

    final String headerText = isWater
        ? '[ SYSTEM WARNING: INSUFFICIENT HYDRATION DETECTED ]'
        : '[ SYSTEM DIRECTIVE: URGENT QUEST TRIGGERED ]';

    final String instructionText = isWater
        ? "DAILY PROTOCOL STATUS: REQUIREMENT UNFULFILLED.\n\nEXECUTE DIRECTIVE: CONSUME WATER IMMEDIATELY TO AVOID ATTRIBUTE PENALTY."
        : "CURRENT PROTOCOL STATUS: UNFULFILLED.\n\nEXECUTE IMMINENT ACTION: ENGAGE IN [ ${widget.habitName.toUpperCase()} ] PROTOCOL IMMEDIATELY TO PRESERVE DISCIPLINE ATTRIBUTES.";

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Flashing Crimson Border Aura
          AnimatedBuilder(
            animation: _borderController,
            builder: (context, child) {
              return Container(
                decoration: BoxDecoration(
                  border: Border.all(
                    color: crimson.withValues(
                      alpha: 0.3 + (_borderController.value * 0.7),
                    ),
                    width: 5.0 + (_borderController.value * 5.0),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: crimson.withValues(
                        alpha: 0.2 * _borderController.value,
                      ),
                      blurRadius: 30,
                      spreadRadius: 15,
                    ),
                  ],
                ),
              );
            },
          ),

          // High-Tech Content
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Blinking Header
                  FadeTransition(
                    opacity: _textController,
                    child: Text(
                      headerText,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: crimson,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 50),

                  // Dynamic Instruction Block
                  Container(
                    padding: const EdgeInsets.all(25),
                    decoration: BoxDecoration(
                      color: neonCyan.withValues(alpha: 0.05),
                      border: Border.all(
                        color: neonCyan.withValues(alpha: 0.5),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: neonCyan.withValues(alpha: 0.1),
                          blurRadius: 20,
                        ),
                      ],
                    ),
                    child: Text(
                      instructionText,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: neonCyan,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Courier',
                        height: 1.6,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ),
                  const SizedBox(height: 80),

                  // Tactical Action Button
                  GestureDetector(
                    onTap: () async {
                      await _playSuccessSound();
                      if (context.mounted) {
                        final userProvider = context.read<UserProvider>();
                        final statsProvider = context.read<StatsProvider>();

                        if (isWater) {
                          userProvider.incrementWaterIntake(widget.habitId);
                        } else {
                          userProvider.toggleHabitCompletion(
                            widget.habitId,
                            statsProvider,
                          );
                        }
                        Navigator.of(context).pop();
                      }
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      decoration: BoxDecoration(
                        color: Colors.black,
                        border: Border.all(color: neonCyan, width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: neonCyan.withValues(alpha: 0.3),
                            blurRadius: 15,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Text(
                          '[ MARK DIRECTIVE EXECUTED ]',
                          style: TextStyle(
                            color: neonCyan,
                            fontSize: 14,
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
        ],
      ),
    );
  }
}
