import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/player_data_manager.dart';
import '../../logic/quest_timer_provider.dart';

class QuestActionCard extends StatelessWidget {
  final String questId;
  final String title;
  final String description;
  final int durationSeconds;

  const QuestActionCard({
    super.key,
    required this.questId,
    required this.title,
    required this.description,
    this.durationSeconds = 600, // Default 10 min
  });

  @override
  Widget build(BuildContext context) {
    final timerProvider = Provider.of<QuestTimerProvider>(context);
    final playerData = Provider.of<PlayerDataManager>(context, listen: false);

    final questState = timerProvider.getQuestState(questId);
    final isRunning = questState == QuestState.running;
    final isFinished = questState == QuestState.finished;
    final isCompleted = questState == QuestState.completed;

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF121818),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _getGlowColor(questState).withValues(alpha: 0.3),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: _getGlowColor(questState).withValues(alpha: 0.05),
            blurRadius: 15,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title.toUpperCase(),
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: _getGlowColor(questState),
                    fontStyle: FontStyle.italic,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
              _buildRewardTag(),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            description,
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _buildButton(
                label: isRunning
                    ? timerProvider.getTimerText(questId)
                    : isCompleted
                    ? "COMPLETED"
                    : "START",
                color: const Color(0xFF00D1FF),
                isActive: questState == QuestState.initial,
                onTap: () => timerProvider.startQuest(
                  questId,
                  durationSeconds: durationSeconds,
                ),
              ),
              const SizedBox(width: 15),
              _buildButton(
                label: isCompleted ? "REWARD CLAIMED" : "COMPLETE",
                color: const Color(0xFFB44BFF),
                isActive: isFinished,
                onTap: () {
                  timerProvider.markAsCompleted(questId);
                  playerData.incrementStatPoints(1);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRewardTag() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFFFD700).withValues(alpha: 0.1),
        border: Border.all(
          color: const Color(0xFFFFD700).withValues(alpha: 0.5),
        ),
        borderRadius: BorderRadius.circular(4),
      ),
      child: const Text(
        '+1 STAT POINT',
        style: TextStyle(
          color: Color(0xFFFFD700),
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildButton({
    required String label,
    required Color color,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: isActive ? onTap : null,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isActive
                ? color.withValues(alpha: 0.1)
                : Colors.white.withValues(alpha: 0.05),
            border: Border.all(
              color: isActive ? color : Colors.white.withValues(alpha: 0.1),
              width: 1.5,
            ),
            borderRadius: BorderRadius.circular(8),
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color: color.withValues(alpha: 0.2),
                      blurRadius: 10,
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isActive ? color : Colors.white24,
              fontWeight: FontWeight.w900,
              fontSize: 14,
              letterSpacing: 1.0,
            ),
          ),
        ),
      ),
    );
  }

  Color _getGlowColor(QuestState state) {
    switch (state) {
      case QuestState.initial:
        return Colors.white38;
      case QuestState.running:
        return const Color(0xFF00D1FF);
      case QuestState.finished:
        return const Color(0xFFFFD700);
      case QuestState.completed:
        return const Color(0xFFB44BFF);
    }
  }
}
