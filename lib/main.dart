import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'features/navigation/ui/app_navigation.dart';
import 'features/registration/ui/hunter_login_screen.dart';
import 'features/registration/ui/hunter_registration_screen.dart';
import 'core/providers/player_data_manager.dart';
import 'features/status/logic/stats_provider.dart';
import 'features/status/logic/user_provider.dart';
import 'features/quests/logic/quest_timer_provider.dart';
import 'features/settings/logic/settings_provider.dart';
import 'core/services/notification_service.dart';
import 'features/status/ui/full_screen_warning_view.dart';
import 'features/status/ui/universal_in_app_warning_overlay.dart';
import 'core/services/workout_rest_provider.dart';
import 'core/services/background_timer_service.dart';
import 'package:flutter_overlay_window/flutter_overlay_window.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Notification Service
  await NotificationService.instance.initialize();

  final workoutRestProvider = WorkoutRestProvider();
  BackgroundTimerService.instance.initialize(workoutRestProvider);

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
        ChangeNotifierProvider.value(value: workoutRestProvider),
      ],
      child: const ShadowRoutineApp(),
    ),
  );
}

@pragma("vm:entry-point")
void overlayMain() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: BackgroundCountdownBubble(),
    ),
  );
}

class BackgroundCountdownBubble extends StatefulWidget {
  const BackgroundCountdownBubble({super.key});

  @override
  State<BackgroundCountdownBubble> createState() =>
      _BackgroundCountdownBubbleState();
}

class _BackgroundCountdownBubbleState extends State<BackgroundCountdownBubble> {
  int _seconds = 0;

  @override
  void initState() {
    super.initState();
    FlutterOverlayWindow.overlayListener.listen((data) {
      if (data is int) {
        setState(() => _seconds = data);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    const neonCyan = Color(0xFF00D1FF);
    return Material(
      color: Colors.transparent,
      child: GestureDetector(
        onTap: () async {
          await FlutterOverlayWindow.shareData("RELAUNCH");
        },
        child: Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.8),
            shape: BoxShape.circle,
            border: Border.all(color: neonCyan, width: 2),
            boxShadow: [
              BoxShadow(
                color: neonCyan.withValues(alpha: 0.3),
                blurRadius: 10,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Center(
            child: Text(
              "${_seconds}s",
              style: const TextStyle(
                color: neonCyan,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                fontFamily: 'Courier',
              ),
            ),
          ),
        ),
      ),
    );
  }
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
        return MaterialPageRoute(builder: (context) => const _AppEntryGate());
      },
      home: const _AppEntryGate(),
    );
  }
}

/// Resolves the first screen once PlayerDataManager finishes loading local state.
/// Snapshots the initial route so registration performs a clean pushReplacement
/// without racing against listener rebuilds.
class _AppEntryGate extends StatefulWidget {
  const _AppEntryGate();

  @override
  State<_AppEntryGate> createState() => _AppEntryGateState();
}

enum _InitialRoute { app, login, register }

class _AppEntryGateState extends State<_AppEntryGate> {
  _InitialRoute? _initialRoute;

  @override
  Widget build(BuildContext context) {
    final playerData = context.watch<PlayerDataManager>();

    if (!playerData.isInitialized) {
      return const Scaffold(
        backgroundColor: Color(0xFF05070B),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: Color(0xFF00E5FF),
                ),
              ),
              SizedBox(height: 16),
              Text(
                '[ INITIALIZING SYSTEM... ]',
                style: TextStyle(
                  color: Color(0xFF00E5FF),
                  fontFamily: 'Courier',
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
        ),
      );
    }

    _initialRoute ??= playerData.isLoggedIn
        ? _InitialRoute.app
        : playerData.isRegistered
        ? _InitialRoute.login
        : _InitialRoute.register;

    switch (_initialRoute!) {
      case _InitialRoute.app:
        return const AppNavigation();
      case _InitialRoute.login:
        return const HunterLoginScreen();
      case _InitialRoute.register:
        return const HunterRegistrationScreen();
    }
  }
}
