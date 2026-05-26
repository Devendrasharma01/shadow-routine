import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shadowroutine/features/status/logic/user_provider.dart';
import 'package:shadowroutine/features/status/ui/streak_analytics_screen.dart';

import 'package:shadowroutine/features/status/ui/widgets/weekly_reward_notification_overlay.dart';

class WeeklyStreakBanner extends StatefulWidget {
  const WeeklyStreakBanner({super.key});

  @override
  State<WeeklyStreakBanner> createState() => _WeeklyStreakBannerState();
}

class _WeeklyStreakBannerState extends State<WeeklyStreakBanner>
    with SingleTickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  final double _cardWidth = 75.0; // container width (67) + margin (8)
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToToday();
    });
  }

  void _scrollToToday() {
    if (!_scrollController.hasClients) return;

    final int todayIndex = DateTime.now().weekday - 1; // 0 for MON, 6 for SUN
    final double screenWidth = MediaQuery.of(context).size.width;

    // Calculate center offset
    double targetOffset =
        (todayIndex * _cardWidth) - (screenWidth / 2) + (_cardWidth / 2);

    // Clamp to valid scroll range
    double maxScroll = _scrollController.position.maxScrollExtent;
    targetOffset = targetOffset.clamp(0.0, maxScroll);

    _scrollController.animateTo(
      targetOffset,
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<UserProvider>(
      builder: (context, userProvider, child) {
        final weekDays = userProvider.currentWeekDays;

        return GestureDetector(
          onTap: () {
            // Close any active popups and navigate
            Navigator.of(context).popUntil((route) => route.isFirst);
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => const StreakAnalyticsScreen(),
              ),
            );
          },
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            height: 85,
            child: Row(
              children: [
                Expanded(
                  child: ListView.builder(
                    controller: _scrollController,
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    itemCount: weekDays.length,
                    itemBuilder: (context, index) {
                      final dayDate = weekDays[index];
                      final isPerfect = userProvider.isDayPerfect(dayDate);
                      final isToday = DateUtils.isSameDay(
                        dayDate,
                        DateTime.now(),
                      );

                      return _buildDayItem(dayDate, isPerfect, isToday);
                    },
                  ),
                ),
                const SizedBox(width: 10),
                _buildEligibilityBox(userProvider),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDayItem(DateTime date, bool isPerfect, bool isToday) {
    final List<String> weekdays = [
      'MON',
      'TUE',
      'WED',
      'THU',
      'FRI',
      'SAT',
      'SUN',
    ];
    final String dayLabel = weekdays[date.weekday - 1];

    final Color glowColor = const Color(0xFF00D1FF); // Electric Cyan
    final Color todayColor = const Color(0xFFFFD700); // Gold/Orange

    return Container(
      width: 67, // Updated to match _cardWidth calculation
      margin: const EdgeInsets.only(right: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF121818).withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isPerfect
              ? glowColor
              : (isToday ? todayColor : Colors.white10),
          width: (isPerfect || isToday) ? 2 : 1,
        ),
        boxShadow: [
          if (isPerfect)
            BoxShadow(
              color: glowColor.withValues(alpha: 0.3),
              blurRadius: 8,
              spreadRadius: 1,
            ),
          if (isToday)
            BoxShadow(
              color: todayColor.withValues(alpha: 0.1),
              blurRadius: 4,
              spreadRadius: 1,
            ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (isToday)
            Positioned(
              top: 4,
              child: Text(
                'TODAY',
                style: TextStyle(
                  color: todayColor,
                  fontSize: 7,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isToday) const SizedBox(height: 8),
              Text(
                dayLabel,
                style: TextStyle(
                  color: (isPerfect || isToday) ? Colors.white : Colors.white38,
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                ),
              ),
              if (isPerfect)
                const Padding(
                  padding: EdgeInsets.only(top: 4),
                  child: Text(
                    '1.2x',
                    style: TextStyle(
                      color: Color(0xFF00FF94),
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEligibilityBox(UserProvider userProvider) {
    final bool isEligible = userProvider.isRewardReadyToClaim;
    final int streak = userProvider.continuousStreakDays;
    final Color amber = const Color(0xFFFFD700);

    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        final double pulseValue = _pulseController.value;

        return GestureDetector(
          onTap: isEligible
              ? () {
                  WeeklyRewardNotificationOverlay.show(context);
                  userProvider.claimRollingReward();
                }
              : null,
          child: Container(
            width: 67, // Reverted to original compact size
            decoration: BoxDecoration(
              color: const Color(0xFF121818),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isEligible
                    ? amber.withValues(alpha: 0.5 + (pulseValue * 0.5))
                    : Colors.white10.withValues(alpha: 0.5),
                width: isEligible ? 2 : 1,
              ),
              boxShadow: isEligible
                  ? [
                      BoxShadow(
                        color: amber.withValues(alpha: 0.2 * pulseValue),
                        blurRadius: 10 * pulseValue,
                        spreadRadius: 2 * pulseValue,
                      ),
                    ]
                  : null,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'REWARD',
                  style: TextStyle(
                    color: Colors.white38,
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                if (isEligible)
                  Opacity(
                    opacity: 0.5 + (pulseValue * 0.5),
                    child: const Text(
                      'CLAIM',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFFFFD700),
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.0,
                      ),
                    ),
                  )
                else
                  Text(
                    '$streak/3 DAYS',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: streak > 0
                          ? amber.withValues(alpha: 0.7)
                          : Colors.white24,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
