import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:shadowroutine/core/providers/player_data_manager.dart';
import 'package:shadowroutine/features/quests/logic/quest_timer_provider.dart';
import 'package:shadowroutine/features/registration/data/hunter_class_model.dart';
import 'package:shadowroutine/features/registration/logic/hunter_auth_service.dart';
import 'package:shadowroutine/features/registration/ui/hunter_login_screen.dart';
import 'package:shadowroutine/features/registration/ui/hunter_registration_screen.dart';
import 'package:shadowroutine/features/settings/logic/settings_provider.dart';
import 'package:shadowroutine/features/settings/ui/settings_screen.dart';
import 'package:shadowroutine/features/status/logic/stats_provider.dart';
import 'package:shadowroutine/features/status/logic/user_provider.dart';

Widget _wrapWithProviders({
  required PlayerDataManager playerData,
  required Widget home,
}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => SettingsProvider()),
      ChangeNotifierProvider(create: (_) => UserProvider()),
      ChangeNotifierProvider(create: (_) => QuestTimerProvider()),
      ChangeNotifierProvider.value(value: playerData),
      ChangeNotifierProvider(create: (_) => StatsProvider()),
    ],
    child: MaterialApp(home: home),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('LocalHunterAuthService', () {
    test('matches standard NIST SHA-256 test vectors', () {
      expect(
        LocalHunterAuthService.sha256Hex(''),
        'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855',
      );
      expect(
        LocalHunterAuthService.sha256Hex('abc'),
        'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad',
      );
    });

    test('hashes password with salt and verifies credentials accurately', () async {
      const auth = LocalHunterAuthService();

      expect(await auth.authenticateUser('jinwoo@shadow.app', 'shadow123'), isFalse);

      final regResult = await auth.registerHunter(
        name: 'Sung Jin-Woo',
        email: 'JinWoo@Shadow.App',
        password: 'shadow123',
      );
      expect(regResult.success, isTrue);

      // Plaintext password must never be stored.
      final prefs = await SharedPreferences.getInstance();
      final storedValues = prefs.getKeys().map(prefs.get).whereType<String>();
      expect(storedValues.contains('shadow123'), isFalse);

      expect(await auth.authenticateUser('jinwoo@shadow.app', 'shadow123'), isTrue);
      expect(await auth.authenticateUser('jinwoo@shadow.app', 'wrongpass'), isFalse);
      expect(await auth.authenticateUser('other@shadow.app', 'shadow123'), isFalse);
    });
  });

  group('HunterLoginScreen & navigation', () {
    testWidgets('validates, shows error on wrong password, logs in on success', (
      tester,
    ) async {
      const auth = LocalHunterAuthService();
      await auth.registerHunter(
        name: 'Sung Jin-Woo',
        email: 'jinwoo@shadowroutine.app',
        password: 'secret42',
      );

      final playerData = PlayerDataManager();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      await playerData.registerHunter(
        name: 'Sung Jin-Woo',
        email: 'jinwoo@shadowroutine.app',
        hunterClass: HunterClass.fromId('MAGE')!,
      );
      await playerData.logout();
      expect(playerData.isLoggedIn, isFalse);

      await tester.pumpWidget(
        _wrapWithProviders(
          playerData: playerData,
          home: const HunterLoginScreen(),
        ),
      );
      await tester.pump();

      expect(find.text('[ SYSTEM AUTHENTICATION ]'), findsOneWidget);
      expect(find.text('HUNTER LOGIN'), findsOneWidget);

      final emailField = find.byType(TextField).at(0);
      final passwordField = find.byType(TextField).at(1);

      // Password eye toggle works.
      expect(tester.widget<TextField>(passwordField).obscureText, isTrue);
      await tester.tap(find.byIcon(Icons.visibility_outlined));
      await tester.pump();
      expect(tester.widget<TextField>(passwordField).obscureText, isFalse);

      // Wrong email format shows inline error.
      await tester.enterText(emailField, 'bad-email');
      await tester.pump();
      expect(find.text('[ERROR: Invalid email format]'), findsOneWidget);

      // Wrong password shows neon system error banner.
      await tester.enterText(emailField, 'jinwoo@shadowroutine.app');
      await tester.enterText(passwordField, 'wrong99');
      await tester.pump();

      await tester.ensureVisible(find.text('ACCESS SYSTEM'));
      await tester.tap(find.text('ACCESS SYSTEM'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(
        find.text(
          '[ SYSTEM ERROR: Authentication failed. Check your credentials. ]',
        ),
        findsOneWidget,
      );
      expect(playerData.isLoggedIn, isFalse);

      // Correct password logs in, reloads profile, and opens Status screen.
      await tester.enterText(passwordField, 'secret42');
      await tester.pump();

      await tester.ensureVisible(find.text('ACCESS SYSTEM'));
      await tester.tap(find.text('ACCESS SYSTEM'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      expect(playerData.isLoggedIn, isTrue);
      expect(playerData.title, 'MAGE');
      expect(find.text('HUNTER LOGIN'), findsNothing);
      expect(find.text('PLAYER INFORMATION'), findsOneWidget);

      playerData.dispose();
    });

    testWidgets('links cleanly between Login and Registration screens', (
      tester,
    ) async {
      final playerData = PlayerDataManager();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      await tester.pumpWidget(
        _wrapWithProviders(
          playerData: playerData,
          home: const HunterLoginScreen(),
        ),
      );
      await tester.pump();

      final registerLink = find.byWidgetPredicate(
        (widget) =>
            widget is RichText &&
            widget.text.toPlainText().contains('Register Here'),
      );
      await tester.ensureVisible(registerLink);
      await tester.tap(registerLink);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('PLAYER REGISTRATION'), findsOneWidget);
      expect(find.byType(HunterRegistrationScreen), findsOneWidget);

      final signInLink = find.byWidgetPredicate(
        (widget) =>
            widget is RichText &&
            widget.text.toPlainText().contains('Sign In'),
      );
      await tester.ensureVisible(signInLink);
      await tester.tap(signInLink);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('HUNTER LOGIN'), findsOneWidget);
      expect(find.byType(HunterLoginScreen), findsOneWidget);

      playerData.dispose();
    });

    testWidgets('Settings LOGOUT sets isLoggedIn false and preserves progress', (
      tester,
    ) async {
      final playerData = PlayerDataManager();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      await playerData.registerHunter(
        name: 'Sung Jin-Woo',
        email: 'jinwoo@shadowroutine.app',
        hunterClass: HunterClass.fromId('FIGHTER')!,
      );
      final savedStr = playerData.strength;
      final savedMc = playerData.manaCrystals;
      expect(playerData.isLoggedIn, isTrue);

      await tester.pumpWidget(
        _wrapWithProviders(
          playerData: playerData,
          home: const SettingsScreen(),
        ),
      );
      await tester.pump();

      final logoutTile = find.text('LOGOUT');
      await tester.ensureVisible(logoutTile);
      await tester.tap(logoutTile);
      await tester.pumpAndSettle();

      expect(find.text('[ SYSTEM: LOGOUT ]'), findsOneWidget);
      await tester.tap(find.widgetWithText(TextButton, 'LOGOUT'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(playerData.isLoggedIn, isFalse);
      expect(playerData.isRegistered, isTrue);
      expect(playerData.title, 'FIGHTER');
      expect(playerData.strength, savedStr);
      expect(playerData.manaCrystals, savedMc);
      expect(find.text('HUNTER LOGIN'), findsOneWidget);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('is_logged_in'), isFalse);
      expect(prefs.getBool('is_registered'), isTrue);

      playerData.dispose();
    });
  });
}
