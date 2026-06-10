import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'features/navigation/ui/app_navigation.dart';
import 'core/providers/player_data_manager.dart';
import 'features/status/logic/stats_provider.dart';
import 'features/status/logic/user_provider.dart';
import 'features/quests/logic/quest_timer_provider.dart';
import 'features/settings/logic/settings_provider.dart';
import 'core/services/notification_service.dart';
import 'features/status/ui/full_screen_warning_view.dart';
import 'features/status/ui/universal_in_app_warning_overlay.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Notification Service
  await NotificationService.instance.initialize();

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

class ShadowRoutineApp extends StatefulWidget {
  const ShadowRoutineApp({super.key});

  @override
  State<ShadowRoutineApp> createState() => _ShadowRoutineAppState();
}

class _ShadowRoutineAppState extends State<ShadowRoutineApp> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    _setupNotificationHandling();
  }

  void _setupNotificationHandling() async {
    // 1. Handle launch when app was closed
    final launchDetails = await NotificationService.instance
        .getNotificationAppLaunchDetails();
    if (launchDetails?.didNotificationLaunchApp ?? false) {
      final payload = launchDetails?.notificationResponse?.payload;
      if (payload != null) {
        Future.delayed(const Duration(milliseconds: 500), () {
          _handlePayloadRouting(payload);
        });
      }
    }

    // 2. Handle notification when app is in background/foreground
    NotificationService.instance.notificationStream.listen((payload) {
      if (payload != null) {
        _handlePayloadRouting(payload);
      }
    });
  }

  void _handlePayloadRouting(String payload) {
    try {
      final Map<String, dynamic> data = jsonDecode(payload);
      _navigatorKey.currentState?.pushNamed(
        '/universal_directive',
        arguments: data,
      );
    } catch (e) {
      // Fallback for legacy simple string payloads
      if (payload.contains('|')) {
        final name = payload.split('|').last;
        _navigatorKey.currentState?.pushNamed('/warning', arguments: name);
      } else {
        _navigatorKey.currentState?.pushNamed('/warning', arguments: payload);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      navigatorKey: _navigatorKey,
      title: 'Shadow Routine',
      theme: AppTheme.darkTheme,
      onGenerateRoute: (settings) {
        if (settings.name == '/warning') {
          final habitName = settings.arguments as String? ?? 'UNKNOWN';
          return MaterialPageRoute(
            builder: (context) => FullScreenWarningView(habitName: habitName),
          );
        }
        if (settings.name == '/universal_directive') {
          final data = settings.arguments as Map<String, dynamic>;
          return MaterialPageRoute(
            builder: (context) => UniversalInAppWarningOverlay(
              habitId: data['id'],
              habitName: data['name'],
              habitType: data['type'],
            ),
          );
        }
        return MaterialPageRoute(builder: (context) => const AppNavigation());
      },
      home: const AppNavigation(),
    );
  }
}
