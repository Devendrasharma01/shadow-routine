import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class FullScreenWarningView extends StatefulWidget {
  final String habitName;

  const FullScreenWarningView({super.key, required this.habitName});

  @override
  State<FullScreenWarningView> createState() => _FullScreenWarningViewState();
}

class _FullScreenWarningViewState extends State<FullScreenWarningView>
    with TickerProviderStateMixin {
  late AnimationController _borderController;
  late AnimationController _textController;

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

    // Lock orientation and set immersive mode
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  void dispose() {
    _borderController.dispose();
    _textController.dispose();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const crimson = Color(0xFFFF0033);
    const neonCyan = Color(0xFF00D1FF);

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Flashing Border Overlay
          AnimatedBuilder(
            animation: _borderController,
            builder: (context, child) {
              return Container(
                decoration: BoxDecoration(
                  border: Border.all(
                    color: crimson.withValues(
                      alpha: 0.3 + (_borderController.value * 0.7),
                    ),
                    width: 4.0 + (_borderController.value * 4.0),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: crimson.withValues(
                        alpha: 0.2 * _borderController.value,
                      ),
                      blurRadius: 20,
                      spreadRadius: 10,
                    ),
                  ],
                ),
              );
            },
          ),

          // Main Content
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Warning Header
                FadeTransition(
                  opacity: _textController,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(color: crimson, width: 2),
                      color: crimson.withValues(alpha: 0.1),
                    ),
                    child: const Text(
                      'WARNING',
                      style: TextStyle(
                        color: crimson,
                        fontSize: 40,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 8,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'DAILY PROTOCOL NOT INITIALIZED',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: crimson,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 80),

                // Habit Info
                Icon(
                  Icons.warning_amber_rounded,
                  color: Colors.white.withValues(alpha: 0.5),
                  size: 48,
                ),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: Text(
                    '${widget.habitName.toUpperCase()} PROTOCOL',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      fontFamily: 'Courier',
                      letterSpacing: 1.5,
                      shadows: [Shadow(color: Colors.white, blurRadius: 10)],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'TIME HAS ARRIVED',
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: 12,
                    letterSpacing: 4,
                  ),
                ),

                const SizedBox(height: 100),

                // Action Button
                GestureDetector(
                  onTap: () {
                    // Navigate to Dashboard
                    Navigator.of(
                      context,
                    ).pushNamedAndRemoveUntil('/', (route) => false);
                  },
                  child: Container(
                    width: MediaQuery.of(context).size.width * 0.8,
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
                        'ENTER INSTANCE DUNGEON',
                        style: TextStyle(
                          color: neonCyan,
                          fontSize: 16,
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
        ],
      ),
    );
  }
}
