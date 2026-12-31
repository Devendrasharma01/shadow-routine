import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:shadowroutine/core/providers/player_data_manager.dart';
import 'package:shadowroutine/core/services/workout_rest_provider.dart';
import 'package:shadowroutine/data/models/habit_model.dart';
import 'package:shadowroutine/features/quests/ui/exercise_editor_sheet.dart';
import 'package:shadowroutine/features/status/logic/user_provider.dart';
import 'package:shadowroutine/features/status/ui/widgets/weekly_reward_notification_overlay.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('WorkoutRestProvider', () {
    test('distinguishes early stop (idle) from natural completion', () async {
      final provider = WorkoutRestProvider();
      expect(provider.isIdle, isTrue);
      expect(provider.isCompleted, isFalse);

      provider.startRest(2);
      expect(provider.isActive, isTrue);
      expect(provider.secondsRemaining, 2);

      // Early stop must transition to idle, never completed.
      provider.stopRest();
      expect(provider.isIdle, isTrue);
      expect(provider.isCompleted, isFalse);
      expect(provider.secondsRemaining, 0);

      // Calling stopRest() again while already idle does not notify.
      int notifications = 0;
      provider.addListener(() => notifications++);
      provider.stopRest();
      expect(notifications, 0);

      // Letting a short countdown finish transitions to completed.
      provider.startRest(1);
      await Future<void>.delayed(const Duration(milliseconds: 1150));
      expect(provider.isCompleted, isTrue);
      expect(provider.isActive, isFalse);
      expect(provider.secondsRemaining, 0);

      provider.dispose();
    });
  });

  group('HabitModel.copyWith', () {
    test('preserves omitted nullable fields and clears explicit nulls', () {
      final habit = HabitModel(
        id: '12345678',
        name: 'Hydrate',
        reminderTime: const TimeOfDay(hour: 8, minute: 0),
        startTime: const TimeOfDay(hour: 6, minute: 0),
        endTime: const TimeOfDay(hour: 22, minute: 0),
        reminderInterval: const Duration(hours: 1),
        isIntervalHabit: true,
      );

      final untouched = habit.copyWith(name: 'Drink Water');
      expect(untouched.reminderTime, const TimeOfDay(hour: 8, minute: 0));
      expect(untouched.startTime, const TimeOfDay(hour: 6, minute: 0));
      expect(untouched.endTime, const TimeOfDay(hour: 22, minute: 0));
      expect(untouched.reminderInterval, const Duration(hours: 1));

      final switchedToNormal = habit.copyWith(
        isIntervalHabit: false,
        startTime: null,
        endTime: null,
        reminderInterval: null,
      );
      expect(switchedToNormal.reminderTime, const TimeOfDay(hour: 8, minute: 0));
      expect(switchedToNormal.startTime, isNull);
      expect(switchedToNormal.endTime, isNull);
      expect(switchedToNormal.reminderInterval, isNull);

      final clearedReminder = switchedToNormal.copyWith(reminderTime: null);
      expect(clearedReminder.reminderTime, isNull);
    });
  });

  group('ExerciseEditorSheet', () {
    testWidgets(
      'parses Rank E sets_reps, preserves type, and rejects empty name',
      (tester) async {
        Map<String, dynamic>? savedResult;

        final rankEExercise = <String, dynamic>{
          'name': 'Barbell Bench Press',
          'target': 'Chest',
          'sets_reps': '4 × 6–8',
          'rpe': 8,
          'type': 'compound',
        };

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () async {
                    savedResult = await showModalBottomSheet<Map<String, dynamic>>(
                      context: context,
                      isScrollControlled: true,
                      builder: (_) => ExerciseEditorSheet(
                        exercise: rankEExercise,
                        accentColor: const Color(0xFF00D1FF),
                      ),
                    );
                  },
                  child: const Text('OPEN'),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('OPEN'));
        await tester.pumpAndSettle();

        expect(find.text('4'), findsWidgets);
        expect(find.text('6–8'), findsOneWidget);

        // Reject empty name
        await tester.enterText(find.byType(TextField).at(0), '   ');
        await tester.ensureVisible(
          find.text('[ OVERWRITE SYSTEM DIRECTIVE ]'),
        );
        await tester.tap(find.text('[ OVERWRITE SYSTEM DIRECTIVE ]'));
        await tester.pump();
        expect(
          find.text('[ERROR: Exercise name is required]'),
          findsOneWidget,
        );
        expect(savedResult, isNull);

        // Save valid update and verify 'type' is preserved & 'sets_reps' removed
        await tester.enterText(
          find.byType(TextField).at(0),
          'Incline Barbell Press',
        );
        await tester.ensureVisible(
          find.text('[ OVERWRITE SYSTEM DIRECTIVE ]'),
        );
        await tester.tap(find.text('[ OVERWRITE SYSTEM DIRECTIVE ]'));
        await tester.pumpAndSettle();

        expect(savedResult, isNotNull);
        expect(savedResult!['name'], 'Incline Barbell Press');
        expect(savedResult!['target'], 'Chest');
        expect(savedResult!['sets'], 4);
        expect(savedResult!['reps'], '6–8');
        expect(savedResult!['rpe'], 8);
        expect(savedResult!['type'], 'compound');
        expect(savedResult!.containsKey('sets_reps'), isFalse);
      },
    );
  });

  group('WeeklyRewardNotificationOverlay', () {
    testWidgets('claims reward without wiping streak history analytics', (
      tester,
    ) async {
      final userProvider = UserProvider();
      final playerData = PlayerDataManager();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      final today = DateTime.now();
      for (int offset = 2; offset >= 0; offset--) {
        userProvider.updateTaskCompletion(
          today.subtract(Duration(days: offset)),
          6,
          6,
        );
      }

      expect(userProvider.isRewardReadyToClaim, isTrue);
      expect(userProvider.perfectClearsCount, 3);
      final initialMc = playerData.manaCrystals;

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: userProvider),
            ChangeNotifierProvider.value(value: playerData),
          ],
          child: const MaterialApp(
            home: WeeklyRewardNotificationOverlay(),
          ),
        ),
      );
      await tester.pump();

      final claimButton = find.text('CLAIM OVERWHELMING POWER');
      await tester.ensureVisible(claimButton);
      await tester.tap(claimButton);
      await tester.pump();

      expect(playerData.manaCrystals, initialMc + 50);
      expect(userProvider.isRewardReadyToClaim, isFalse);
      expect(userProvider.continuousStreakDays, 0);
      // History must remain intact!
      expect(userProvider.perfectClearsCount, 3);
      expect(userProvider.isDayPerfect(today), isTrue);

      userProvider.dispose();
      playerData.dispose();
    });
  });
}
