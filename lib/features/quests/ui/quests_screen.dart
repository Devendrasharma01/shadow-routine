import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../logic/quest_timer_provider.dart';
import '../../../core/providers/player_data_manager.dart';
import '../../status/logic/user_provider.dart';
import 'widgets/weekly_streak_banner.dart';

class QuestsScreen extends StatefulWidget {
  const QuestsScreen({super.key});

  @override
  State<QuestsScreen> createState() => _QuestsScreenState();
}

class _QuestsScreenState extends State<QuestsScreen> {
  @override
  Widget build(BuildContext context) {
    return Consumer2<PlayerDataManager, UserProvider>(
      builder: (context, playerData, userProvider, child) {
        final quests = userProvider.dailyQuests;
        final daySubtitle = playerData.questHeaderDescription;

        return Scaffold(
          backgroundColor: Colors.black,
          body: Container(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.topCenter,
                radius: 1.2,
                colors: [Color(0xFF0D1616), Colors.black],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(daySubtitle),
                const WeeklyStreakBanner(),
                Expanded(
                  child: ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    // UI Fix: 140px bottom padding for navigation bar clearance
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 140),
                    itemCount: quests.length,
                    itemBuilder: (context, index) {
                      final quest = quests[index];
                      return QuestActionCard(quest: quest);
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(String subtitle) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ShaderMask(
            shaderCallback: (bounds) => const LinearGradient(
              colors: [Color(0xFF00D1FF), Color(0xFF007BFF)],
            ).createShader(bounds),
            child: const Text(
              'DAILY QUESTS',
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.w900,
                fontStyle: FontStyle.italic,
                color: Colors.white,
                letterSpacing: 1.5,
                shadows: [Shadow(color: Color(0xFF00D1FF), blurRadius: 15)],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: const TextStyle(
              color: Color(0xFFFFD700),
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}

class QuestActionCard extends StatelessWidget {
  final dynamic quest;

  const QuestActionCard({super.key, required this.quest});

  @override
  Widget build(BuildContext context) {
    final timerProvider = Provider.of<QuestTimerProvider>(context);
    final playerData = Provider.of<PlayerDataManager>(context);
    final userProvider = Provider.of<UserProvider>(context, listen: false);

    final questState = timerProvider.getQuestState(quest.id);
    final isRunning = questState == QuestState.running;
    final isFinished = questState == QuestState.finished;
    final isCompleted = questState == QuestState.completed;

    // Logic Fix: Restriction - only one quest can be 'START'ed at a time
    final bool canStart =
        !playerData.isQuestActive && questState == QuestState.initial;

    // Dynamic goal based on Job
    final dynamicGoal = playerData.getQuestDifficulty(quest.id, quest.goal);
    final finalXPReward = playerData.questXpReward;
    final mcReward = playerData.questManaCrystalReward;

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF121818),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: quest.glowColor.withValues(alpha: isCompleted ? 0.1 : 0.3),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: quest.glowColor.withValues(alpha: 0.05),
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
                child: Row(
                  children: [
                    Icon(quest.icon, color: quest.glowColor, size: 24),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            quest.subtitle,
                            style: TextStyle(
                              color: quest.glowColor.withValues(alpha: 0.7),
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.0,
                            ),
                          ),
                          Text(
                            quest.title,
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              color: quest.glowColor,
                              fontStyle: FontStyle.italic,
                              letterSpacing: 1,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _buildRewardTag(
                    '+$finalXPReward XP',
                    const Color(0xFF00FF94),
                  ),
                  const SizedBox(height: 4),
                  _buildRewardTag('+$mcReward MC', const Color(0xFF00E5FF)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 15),
          Text(
            dynamicGoal,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            quest.description,
            style: const TextStyle(color: Colors.white38, fontSize: 13),
          ),
          const SizedBox(height: 25),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (isRunning)
                Text(
                  timerProvider.getTimerText(quest.id),
                  style: const TextStyle(
                    color: Color(0xFF00D1FF),
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Courier',
                  ),
                )
              else
                const SizedBox.shrink(),
              Text(
                isCompleted
                    ? 'COMPLETED'
                    : (isRunning
                          ? 'IN PROGRESS'
                          : (isFinished ? 'READY TO CLAIM' : 'NEW QUEST')),
                style: TextStyle(
                  color: isCompleted
                      ? Colors.white38
                      : (isFinished
                            ? const Color(0xFFFFD700)
                            : quest.glowColor),
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (Widget child, Animation<double> animation) {
              return FadeTransition(
                opacity: animation,
                child: ScaleTransition(scale: animation, child: child),
              );
            },
            child: isCompleted
                ? _buildQuestClearedBadge()
                : Row(
                    key: const ValueKey('action_buttons'),
                    children: [
                      _buildButton(
                        label: isRunning ? "IN PROGRESS" : "START",
                        color: const Color(0xFF00D1FF),
                        isActive: canStart,
                        onTap: () {
                          timerProvider.startQuest(
                            quest.id,
                            durationSeconds: 600,
                          );
                          playerData.setQuestActive(true); // Lock other quests
                        },
                      ),
                      const SizedBox(width: 15),
                      _buildButton(
                        label: isCompleted ? "COMPLETED" : "CLAIM",
                        color: const Color(0xFFB44BFF),
                        isActive: isFinished,
                        onTap: () {
                          timerProvider.markAsCompleted(quest.id);

                          // Update UserProvider with current completion state
                          // Now using the centralized dailyQuests list (6 tasks total)
                          userProvider.updateTaskCompletion(
                            DateTime.now(),
                            timerProvider.completedQuestsCount,
                            userProvider.dailyQuests.length,
                          );

                          // Trigger dynamic XP and Mana Crystals and get a random tip
                          final randomTip = playerData.claimQuestRewards(
                            finalXPReward,
                            mcReward,
                          );
                          // Show the high-fidelity completion overlay
                          showQuestCompletionOverlay(
                            context,
                            randomTip,
                            finalXPReward,
                            mcReward,
                          );
                        },
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestClearedBadge() {
    const emerald = Color(0xFF00FF94);
    return Container(
      key: const ValueKey('cleared_badge'),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: emerald.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: emerald.withValues(alpha: 0.3), width: 1.5),
        boxShadow: [
          BoxShadow(color: emerald.withValues(alpha: 0.1), blurRadius: 10),
        ],
      ),
      child: const Center(
        child: Text(
          '[ ⚡QUEST CLEARED ]',
          style: TextStyle(
            color: emerald,
            fontFamily: 'Courier',
            fontSize: 14,
            fontWeight: FontWeight.w900,
            letterSpacing: 2,
            shadows: [Shadow(color: emerald, blurRadius: 6)],
          ),
        ),
      ),
    );
  }

  Widget _buildRewardTag(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        border: Border.all(color: color.withValues(alpha: 0.5)),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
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
}

void showQuestCompletionOverlay(
  BuildContext context,
  String tip,
  int xpGained,
  int mcGained,
) {
  const neonBlue = Color(0xFF00E5FF);
  const neonGreen = Color(0xFF00FF94);
  showGeneralDialog(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.black.withValues(alpha: 0.9),
    transitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (context, anim1, anim2) {
      return Material(
        color: Colors.transparent,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  border: Border.all(color: neonBlue, width: 1.5),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  "[ SYSTEM MESSAGE ]",
                  style: TextStyle(
                    color: neonBlue,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                  ),
                ),
              ),
              const SizedBox(height: 30),
              const Text(
                'QUEST COMPLETED!',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  fontStyle: FontStyle.italic,
                  color: Colors.white,
                  shadows: [Shadow(color: neonBlue, blurRadius: 20)],
                ),
              ),
              const SizedBox(height: 15),
              Text(
                '+ $xpGained XP',
                style: const TextStyle(
                  color: neonGreen,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.2,
                  shadows: [Shadow(color: neonGreen, blurRadius: 10)],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '+ $mcGained MC ACQUIRED',
                style: const TextStyle(
                  color: neonBlue,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.5,
                  shadows: [Shadow(color: neonBlue, blurRadius: 10)],
                ),
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Text(
                  tip,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                    height: 1.5,
                  ),
                ),
              ),
              const SizedBox(height: 60),
              GestureDetector(
                onTap: () {
                  // UNLOCK: Allow next quest to start
                  Provider.of<PlayerDataManager>(
                    context,
                    listen: false,
                  ).setQuestActive(false);
                  Navigator.pop(context);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 60,
                    vertical: 15,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black,
                    border: Border.all(color: neonBlue, width: 2),
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: neonBlue.withValues(alpha: 0.3),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: const Text(
                    "CONFIRM",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
