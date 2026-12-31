import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:shadowroutine/core/providers/player_data_manager.dart';
import 'package:shadowroutine/core/services/workout_rest_provider.dart';
import 'package:shadowroutine/features/quests/logic/quest_timer_provider.dart';
import 'package:shadowroutine/features/settings/logic/settings_provider.dart';
import 'package:shadowroutine/features/status/logic/stats_provider.dart';
import 'package:shadowroutine/features/status/logic/user_provider.dart';
import 'package:shadowroutine/main.dart';

Widget _buildTestApp({required WorkoutRestProvider restProvider}) {
  return MultiProvider(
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
      ChangeNotifierProvider.value(value: restProvider),
    ],
    child: const ShadowRoutineApp(),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('First launch shows Hunter Registration screen', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final restProvider = WorkoutRestProvider();

    await tester.pumpWidget(_buildTestApp(restProvider: restProvider));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('[ SYSTEM ALERT ]'), findsOneWidget);
    expect(find.text('PLAYER REGISTRATION'), findsOneWidget);
    restProvider.dispose();
  });

  testWidgets('Registered logged-out user opens Hunter Login screen', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'is_registered': true,
      'is_logged_in': false,
      'player_name': 'SUNG JIN-WOO',
      'player_title': 'TANK',
      'stat_package_applied': true,
    });
    final restProvider = WorkoutRestProvider();

    await tester.pumpWidget(_buildTestApp(restProvider: restProvider));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('[ SYSTEM AUTHENTICATION ]'), findsOneWidget);
    expect(find.text('HUNTER LOGIN'), findsOneWidget);
    expect(find.text('PLAYER REGISTRATION'), findsNothing);
    restProvider.dispose();
  });

  testWidgets('Logged-in user skips auth and opens Status screen', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'is_registered': true,
      'is_logged_in': true,
      'player_name': 'SUNG JIN-WOO',
      'player_title': 'TANK',
      'stat_package_applied': true,
    });
    final restProvider = WorkoutRestProvider();

    await tester.pumpWidget(_buildTestApp(restProvider: restProvider));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('PLAYER REGISTRATION'), findsNothing);
    expect(find.text('HUNTER LOGIN'), findsNothing);
    expect(find.text('STATUS'), findsWidgets);
    expect(find.text('PLAYER INFORMATION'), findsOneWidget);
    restProvider.dispose();
  });
}
