import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'features/navigation/ui/app_navigation.dart';
import 'core/providers/player_data_manager.dart';
import 'features/status/logic/stats_provider.dart';
import 'features/status/logic/user_provider.dart';
import 'features/quests/logic/quest_timer_provider.dart';
import 'features/settings/logic/settings_provider.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProxyProvider<SettingsProvider, QuestTimerProvider>(
          create: (_) => QuestTimerProvider(),
          update: (_, settings, timer) => timer!..updateSettings(settings),
        ),
        ChangeNotifierProxyProvider<SettingsProvider, PlayerDataManager>(
          create: (_) => PlayerDataManager(),
          update: (_, settings, player) => player!..updateSettings(settings),
        ),
        ChangeNotifierProvider(create: (_) => StatsProvider()),
      ],
      child: const ShadowRoutineApp(),
    ),
  );
}

class ShadowRoutineApp extends StatelessWidget {
  const ShadowRoutineApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Shadow Routine',
      theme: AppTheme.darkTheme,
      home: const AppNavigation(),
    );
  }
}
