import 'package:flutter/material.dart';
import '../../../core/services/gym_split_service.dart';

class GymWorkoutScreen extends StatelessWidget {
  final String rank;
  final WorkoutSplit split;

  const GymWorkoutScreen({super.key, required this.rank, required this.split});

  @override
  Widget build(BuildContext context) {
    final splitService = GymSplitService.instance;
    final exercises = splitService.getExercisesForRank(rank, split);
    final splitLabel = splitService.getSplitLabel(split);

    Color themeColor;
    switch (rank) {
      case 'S':
        themeColor = const Color(0xFFFF4B6B);
        break;
      case 'C':
        themeColor = const Color(0xFFFFD700);
        break;
      default:
        themeColor = const Color(0xFF00FF94);
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: Colors.black,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                'RANK $rank PROTOCOL',
                style: TextStyle(
                  color: themeColor,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                ),
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [themeColor.withValues(alpha: 0.2), Colors.black],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Center(
                  child: Icon(
                    Icons.fitness_center,
                    size: 80,
                    color: themeColor.withValues(alpha: 0.3),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    splitLabel.toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Follow the prescribed system protocols to increase your attributes.',
                    style: TextStyle(color: Colors.white38, fontSize: 14),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate((context, index) {
              final exercise = exercises[index];
              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0D1616),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: themeColor.withValues(alpha: 0.3),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(width: 4, height: 40, color: themeColor),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Text(
                          exercise,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.check_circle_outline,
                        color: Colors.white24,
                      ),
                    ],
                  ),
                ),
              );
            }, childCount: exercises.length),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }
}
