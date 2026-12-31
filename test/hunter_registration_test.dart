import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:shadowroutine/core/providers/player_data_manager.dart';
import 'package:shadowroutine/features/quests/logic/quest_timer_provider.dart';
import 'package:shadowroutine/features/registration/data/hunter_class_model.dart';
import 'package:shadowroutine/features/registration/ui/hunter_registration_screen.dart';
import 'package:shadowroutine/features/settings/logic/settings_provider.dart';
import 'package:shadowroutine/features/status/logic/stats_provider.dart';
import 'package:shadowroutine/features/status/logic/user_provider.dart';
import 'package:shadowroutine/features/status/ui/profile_page.dart';

Future<PlayerDataManager> _waitForPlayerInit() async {
  final manager = PlayerDataManager();
  for (int i = 0; i < 50 && !manager.isInitialized; i++) {
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
  return manager;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('HunterClass definitions', () {
    test('contains exact 6 classes with expected stat boosts', () {
      expect(HunterClass.all.map((c) => c.id).toList(), [
        'TANK',
        'ASSASSIN',
        'FIGHTER',
        'MAGE',
        'RANGER',
        'HEALER',
      ]);

      final tank = HunterClass.fromId('Tank')!;
      expect([tank.strBoost, tank.vitBoost, tank.agiBoost, tank.intBoost],
          [15, 15, 2, 2]);

      final assassin = HunterClass.fromId('Assassin')!;
      expect(
        [
          assassin.strBoost,
          assassin.vitBoost,
          assassin.agiBoost,
          assassin.intBoost,
        ],
        [5, 5, 20, 2],
      );

      final fighter = HunterClass.fromId('Fighter')!;
      expect(
        [fighter.strBoost, fighter.vitBoost, fighter.agiBoost, fighter.intBoost],
        [10, 10, 10, 2],
      );

      final mage = HunterClass.fromId('Mage')!;
      expect([mage.strBoost, mage.vitBoost, mage.agiBoost, mage.intBoost],
          [2, 2, 5, 25]);

      final ranger = HunterClass.fromId('Ranger')!;
      expect(
        [ranger.strBoost, ranger.vitBoost, ranger.agiBoost, ranger.intBoost],
        [5, 10, 15, 2],
      );

      final healer = HunterClass.fromId('Healer')!;
      expect(
        [healer.strBoost, healer.vitBoost, healer.agiBoost, healer.intBoost],
        [2, 20, 2, 10],
      );
    });
  });

  group('PlayerDataManager registration', () {
    test('applies starting stat package once, recalculates HP/MP, persists AGI',
        () async {
      final manager = await _waitForPlayerInit();
      expect(manager.isRegistered, isFalse);

      final mage = HunterClass.fromId('MAGE')!;
      await manager.registerHunter(
        name: 'Sung Jin-Woo',
        email: 'jinwoo@shadowroutine.app',
        hunterClass: mage,
      );

      expect(manager.isRegistered, isTrue);
      expect(manager.name, 'SUNG JIN-WOO');
      expect(manager.email, 'jinwoo@shadowroutine.app');
      expect(manager.title, 'MAGE');
      expect(manager.level, 1);
      expect(manager.job, 'PLAYER');
      expect(manager.canChangeTitle, isFalse);
      expect(manager.checkTitleChangeEligibility(), isFalse);
      expect(manager.isStatPackageApplied, isTrue);

      // Base stats (18, 13, 15, 11) + Mage (2, 2, 5, 25)
      expect(manager.strength, 20);
      expect(manager.vitality, 15);
      expect(manager.agility, 20);
      expect(manager.intelligence, 36);

      // Max HP = 50 + (1 * 13.05) + (15 * 10) = 213.05
      // Max MP = 100 + (1 * 15) + (36 * 10) = 475
      expect(manager.maxHp, closeTo(213.05, 0.01));
      expect(manager.maxMp, closeTo(475.0, 0.01));
      expect(manager.hp, closeTo(manager.maxHp, 0.01));
      expect(manager.mp, closeTo(manager.maxMp, 0.01));

      // Re-registering does not double-apply the stat package
      await manager.registerHunter(
        name: 'Sung Jin-Woo',
        email: 'jinwoo@shadowroutine.app',
        hunterClass: HunterClass.fromId('TANK')!,
      );
      expect(manager.strength, 20);
      expect(manager.vitality, 15);
      expect(manager.agility, 20);
      expect(manager.intelligence, 36);

      // Reload from SharedPreferences and verify persistence (including AGI)
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('is_registered'), isTrue);
      expect(prefs.getBool('can_change_title'), isFalse);
      expect(prefs.getString('player_email'), 'jinwoo@shadowroutine.app');
      expect(prefs.containsKey('password'), isFalse);

      final reloaded = await _waitForPlayerInit();
      expect(reloaded.isRegistered, isTrue);
      expect(reloaded.agility, 20);
      expect(reloaded.intelligence, 36);
      expect(reloaded.maxMp, closeTo(475.0, 0.01));

      manager.dispose();
      reloaded.dispose();
    });
  });

  group('HunterRegistrationScreen & ProfilePage widgets', () {
    testWidgets('validates inputs, toggles password, and registers hunter',
        (tester) async {
      final playerData = PlayerDataManager();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => SettingsProvider()),
            ChangeNotifierProvider(create: (_) => UserProvider()),
            ChangeNotifierProvider(create: (_) => QuestTimerProvider()),
            ChangeNotifierProvider.value(value: playerData),
            ChangeNotifierProvider(create: (_) => StatsProvider()),
          ],
          child: const MaterialApp(
            home: HunterRegistrationScreen(),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('[ SYSTEM ALERT ]'), findsOneWidget);
      expect(find.text('PLAYER REGISTRATION'), findsOneWidget);
      expect(find.text('TANK'), findsOneWidget);
      expect(find.text('HEALER'), findsOneWidget);

      // Password toggle changes obscureText
      final passwordField = find.byType(TextField).at(2);
      expect(tester.widget<TextField>(passwordField).obscureText, isTrue);
      await tester.tap(find.byIcon(Icons.visibility_outlined));
      await tester.pump();
      expect(tester.widget<TextField>(passwordField).obscureText, isFalse);

      // Enter invalid values and verify inline system errors
      await tester.enterText(find.byType(TextField).at(0), 'A');
      await tester.enterText(find.byType(TextField).at(1), 'not-an-email');
      await tester.enterText(passwordField, '123');
      await tester.pump();

      expect(
        find.text('[ERROR: Hunter name must be at least 2 characters]'),
        findsOneWidget,
      );
      expect(find.text('[ERROR: Invalid email format]'), findsOneWidget);
      expect(
        find.text('[ERROR: Password must be at least 6 characters]'),
        findsOneWidget,
      );

      // Enter valid values and select a class
      await tester.enterText(find.byType(TextField).at(0), 'Jin Woo');
      await tester.enterText(
        find.byType(TextField).at(1),
        'jinwoo@shadowroutine.app',
      );
      await tester.enterText(passwordField, 'shadow123');
      await tester.pump();

      final tankFinder = find.text('TANK');
      await tester.ensureVisible(tankFinder);
      await tester.tap(tankFinder);
      await tester.pump();

      final awakenFinder = find.text('AWAKEN');
      await tester.ensureVisible(awakenFinder);
      await tester.tap(awakenFinder);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      expect(playerData.isRegistered, isTrue);
      expect(playerData.title, 'TANK');
      expect(playerData.strength, 33); // 18 + 15
      expect(find.text('PLAYER REGISTRATION'), findsNothing);

      playerData.dispose();
    });

    testWidgets('ProfilePage keeps TITLE locked with padlock and modal',
        (tester) async {
      final playerData = PlayerDataManager();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      await playerData.registerHunter(
        name: 'Jin Woo',
        email: 'jinwoo@shadowroutine.app',
        hunterClass: HunterClass.fromId('ASSASSIN')!,
      );

      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: playerData,
          child: const MaterialApp(home: ProfilePage()),
        ),
      );
      await tester.pump();

      expect(find.text('ASSASSIN'), findsOneWidget);
      expect(find.byIcon(Icons.lock), findsNWidgets(2)); // JOB and TITLE

      final titleFinder = find.text('TITLE');
      await tester.ensureVisible(titleFinder);
      await tester.pumpAndSettle();
      await tester.tap(titleFinder);
      await tester.pumpAndSettle();

      expect(find.text('[ SYSTEM: TITLE CHANGE LOCKED ]'), findsOneWidget);
      expect(
        find.text('Fulfill the required conditions to unlock Class Evolution.'),
        findsOneWidget,
      );

      playerData.dispose();
    });
  });
}
