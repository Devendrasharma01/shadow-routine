import 'package:flutter/material.dart';
import '../../status/logic/user_provider.dart';

class BlueGateWorkoutScreen extends StatelessWidget {
  final int dayIndex;

  const BlueGateWorkoutScreen({super.key, required this.dayIndex});

  @override
  Widget build(BuildContext context) {
    final workoutData = UserProvider.rankEWorkoutRoutine[dayIndex];
    if (workoutData == null) {
      return const Scaffold(body: Center(child: Text("ERROR: DATA NOT FOUND")));
    }

    final bool isSunday = dayIndex == 7;
    const neonBlue = Color(0xFF00D1FF);

    return Scaffold(
      backgroundColor: Colors.black,
      body: CustomScrollView(
        slivers: [
          // Header System Label
          SliverAppBar(
            expandedHeight: 120,
            pinned: true,
            backgroundColor: Colors.black,
            flexibleSpace: FlexibleSpaceBar(
              centerTitle: true,
              title: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: neonBlue.withValues(alpha: 0.1),
                  border: Border.all(color: neonBlue, width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: neonBlue.withValues(alpha: 0.2),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: Text(
                  workoutData['title'].toString().toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
            ),
          ),

          // Rest Parameter Blueprint
          if (!isSunday)
            SliverToBoxAdapter(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Text(
                    '[ Rest: Compound 90-120s | Isolation 45-60s ]',
                    style: TextStyle(
                      color: neonBlue.withValues(alpha: 0.7),
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.0,
                    ),
                  ),
                ),
              ),
            ),

          // Core Content
          isSunday
              ? _buildSundayLockCard(workoutData)
              : _buildExerciseList(workoutData, neonBlue),

          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }

  Widget _buildSundayLockCard(Map<String, dynamic> data) {
    final List<String> activities = List<String>.from(data['activities'] ?? []);

    return SliverFillRemaining(
      hasScrollBody: false,
      child: Center(
        child: Container(
          margin: const EdgeInsets.all(30),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white24, width: 1.5),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.battery_charging_full,
                color: Colors.greenAccent,
                size: 48,
              ),
              const SizedBox(height: 20),
              const Text(
                '[ SYSTEM NOTICE: CORE REGENERATION REST DAY ]',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 14,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 30),
              ...activities.map(
                (activity) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.check_circle_outline,
                        color: Colors.greenAccent,
                        size: 16,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        activity.toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExerciseList(Map<String, dynamic> data, Color neonBlue) {
    final List<dynamic> exercises = data['exercises'] ?? [];

    return SliverList(
      delegate: SliverChildBuilderDelegate((context, index) {
        final ex = exercises[index];
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF0D1616),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: neonBlue.withValues(alpha: 0.2)),
            ),
            child: Row(
              children: [
                // Left Column: Name + Target
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ex['name'].toString().toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        ex['target'].toString().toUpperCase(),
                        style: TextStyle(
                          color: neonBlue.withValues(alpha: 0.6),
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),

                // Right Column: Badges
                Row(
                  children: [
                    _buildBadge(ex['sets_reps'], const Color(0xFF00FFD1)),
                    const SizedBox(width: 10),
                    _buildBadge("RPE ${ex['rpe']}", const Color(0xFFFF8A00)),
                  ],
                ),
              ],
            ),
          ),
        );
      }, childCount: exercises.length),
    );
  }

  Widget _buildBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 9,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}
