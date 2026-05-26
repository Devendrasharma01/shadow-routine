import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shadowroutine/features/status/logic/user_provider.dart';

class StreakAnalyticsScreen extends StatelessWidget {
  const StreakAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        title: const Text(
          '[ STREAK ANALYTICS ]',
          style: TextStyle(
            color: Color(0xFF00D1FF),
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Consumer<UserProvider>(
        builder: (context, userProvider, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildMetricGrid(userProvider),
                const SizedBox(height: 40),
                const Text(
                  'HISTORICAL LOG',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 20),
                _buildHistoryLog(userProvider),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildMetricGrid(UserProvider provider) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildMetricCard(
                'LONGEST STREAK',
                '${provider.streakCyclesLast30Days} STREAKS',
                const Color(0xFFB44BFF),
                subtext: '(Consecutive 3-Day Sets)',
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: _buildMetricCard(
                'PERFECT CLEARS',
                '${provider.perfectClearsCount}',
                const Color(0xFF00FF94),
                subtext: '(Total 6/6 Last 30 Days)',
              ),
            ),
          ],
        ),
        const SizedBox(height: 15),
        _buildMultiplierCard(provider),
      ],
    );
  }

  Widget _buildMetricCard(
    String title,
    String value,
    Color color, {
    String? subtext,
  }) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFF121818),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            style: TextStyle(
              color: color.withValues(alpha: 0.7),
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
          if (subtext != null) ...[
            const SizedBox(height: 4),
            Text(
              subtext,
              style: TextStyle(
                color: color.withValues(alpha: 0.5),
                fontSize: 9,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMultiplierCard(UserProvider provider) {
    const color = Color(0xFFFFD700);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 15),
      decoration: BoxDecoration(
        color: const Color(0xFF121818),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.6), width: 1.5),
      ),
      child: Column(
        children: [
          Text(
            'MULTIPLIER',
            style: TextStyle(
              color: color.withValues(alpha: 0.7),
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${provider.currentMultiplier.toStringAsFixed(1)}x',
            style: const TextStyle(
              color: color,
              fontSize: 26,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '[ ACTIVE XP REWARD MULTIPLIER ]',
            style: TextStyle(
              color: color.withValues(alpha: 0.8),
              fontSize: 9,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryLog(UserProvider provider) {
    final history = provider.historicalLog;

    if (history.isEmpty) {
      return Center(
        child: Column(
          children: [
            const SizedBox(height: 40),
            Icon(
              Icons.lock_outline,
              size: 80,
              color: Colors.white.withValues(alpha: 0.1),
            ),
            const SizedBox(height: 20),
            const Text(
              '[ NO DATA RECORDED ]',
              style: TextStyle(
                color: Color(0xFF00D1FF),
                fontSize: 18,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'The System has not logged any evaluation entries yet.\nComplete your first 6/6 Daily Quest clear to begin data gathering.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white38,
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: history.length,
      itemBuilder: (context, index) {
        final item = history[index];
        final String dayName = item['dayName'];
        final bool isPerfect = item['isPerfectClear'];

        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          decoration: BoxDecoration(
            color: const Color(0xFF0D1212),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isPerfect
                  ? const Color(0xFF00FF94).withValues(alpha: 0.2)
                  : Colors.white10,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                dayName,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                isPerfect ? 'PERFECT CLEAR' : 'INCOMPLETE',
                style: TextStyle(
                  color: isPerfect ? const Color(0xFF00FF94) : Colors.white24,
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
