import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter_timezone/flutter_timezone.dart';
import '../../data/models/habit_model.dart';

class NotificationService {
  static final NotificationService instance = NotificationService._internal();

  factory NotificationService() => instance;

  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;

  final StreamController<String?> _notificationStream =
      StreamController<String?>.broadcast();
  Stream<String?> get notificationStream => _notificationStream.stream;

  Future<void> initialize() async {
    // 1. Initialize Timezones
    tz.initializeTimeZones();
    final timezoneInfo = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(timezoneInfo.identifier));

    // 2. Android Initialization Settings
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings settings = InitializationSettings(
      android: initializationSettingsAndroid,
    );

    // 3. Initialize with named parameters (v21.0.0+)
    await _notificationsPlugin.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: (NotificationResponse details) {
        if (details.payload != null) {
          _notificationStream.add(details.payload);
        }
      },
    );

    // 4. Request Permissions for Android 13+
    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();

    // Request exact alarm permission (if required for Android 14+)
    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestExactAlarmsPermission();

    // Request Full-Screen Intent Permission for Android 14+
    final androidPlugin = _notificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (androidPlugin != null) {
      await androidPlugin.requestFullScreenIntentPermission();
    }
    _isInitialized = true;
  }

  Future<NotificationAppLaunchDetails?>
  getNotificationAppLaunchDetails() async {
    if (!_isInitialized) return null;
    return await _notificationsPlugin.getNotificationAppLaunchDetails();
  }

  Future<void> scheduleHabitNotification(HabitModel habit) async {
    if (habit.isIntervalHabit) {
      await _scheduleIntervalNotifications(habit);
      return;
    }

    if (habit.reminderTime == null) {
      return;
    }

    final int habitId = int.parse(habit.id.substring(habit.id.length - 8));

    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'shadow_system_warning_v2', // Changed ID to force refresh
          'System Urgent Warnings',
          channelDescription:
              'System-level alerts for critical daily protocols',
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
          enableVibration: true,
          fullScreenIntent: true,
          category: AndroidNotificationCategory.alarm,
          audioAttributesUsage: AudioAttributesUsage.alarm,
        );

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
    );

    final now = tz.TZDateTime.now(tz.local);

    if (habit.type == HabitType.daily) {
      var scheduledDate = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day,
        habit.reminderTime!.hour,
        habit.reminderTime!.minute,
      );

      if (scheduledDate.isBefore(now)) {
        scheduledDate = scheduledDate.add(const Duration(days: 1));
      }

      await _notificationsPlugin.zonedSchedule(
        id: habitId,
        title: 'SYSTEM REMINDER',
        body: 'Time to execute: ${habit.name.toUpperCase()}',
        payload: jsonEncode({
          'id': habit.id,
          'name': habit.name,
          'type': 'normal',
        }),
        scheduledDate: scheduledDate,
        notificationDetails: notificationDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } else if (habit.type == HabitType.weekly) {
      for (int day in habit.repeatDays) {
        var scheduledDate = _nextInstanceOfDayAndTime(day, habit.reminderTime!);

        await _notificationsPlugin.zonedSchedule(
          id: habitId + day,
          title: 'SYSTEM REMINDER',
          body: 'Weekly Protocol: ${habit.name.toUpperCase()}',
          payload: jsonEncode({
            'id': habit.id,
            'name': habit.name,
            'type': 'normal',
          }),
          scheduledDate: scheduledDate,
          notificationDetails: notificationDetails,
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
        );
      }
    }
  }

  Future<void> _scheduleIntervalNotifications(HabitModel habit) async {
    if (habit.startTime == null ||
        habit.endTime == null ||
        habit.reminderInterval == null) {
      return;
    }

    final int baseId = int.parse(habit.id.substring(habit.id.length - 8));

    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'shadow_system_warning_v2',
          'System Urgent Warnings',
          channelDescription:
              'System-level alerts for critical daily protocols',
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
          enableVibration: true,
          fullScreenIntent: true,
          category: AndroidNotificationCategory.alarm,
          audioAttributesUsage: AudioAttributesUsage.alarm,
        );

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
    );

    final now = tz.TZDateTime.now(tz.local);
    var current = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      habit.startTime!.hour,
      habit.startTime!.minute,
    );

    final end = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      habit.endTime!.hour,
      habit.endTime!.minute,
    );

    int alertIndex = 0;
    // Limit to 48 alerts per habit (e.g., every 30 mins for 24 hours) as a safety measure
    while ((current.isBefore(end) || current.isAtSameMomentAs(end)) &&
        alertIndex < 48) {
      var scheduledDate = current;
      if (scheduledDate.isBefore(now)) {
        scheduledDate = scheduledDate.add(const Duration(days: 1));
      }

      await _notificationsPlugin.zonedSchedule(
        id: baseId + alertIndex,
        title: '⚡ SYSTEM DIRECTIVE: HYDRATION DECREED',
        body: 'Consume water immediately to sustain internal attribute levels!',
        payload: jsonEncode({
          'id': habit.id,
          'name': habit.name,
          'type': 'water',
        }),
        scheduledDate: scheduledDate,
        notificationDetails: notificationDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );

      current = current.add(habit.reminderInterval!);
      alertIndex++;
    }
  }

  Future<void> fireRestConclusionNotification() async {
    if (!_isInitialized) return;
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'rest_timer_channel',
          'Rest Timer Alerts',
          channelDescription: 'Alerts when a rest period concludes',
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
          audioAttributesUsage: AudioAttributesUsage.alarm,
        );

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
    );

    await _notificationsPlugin.show(
      id: 999,
      title: '[ DIRECTIVE REMINDER ]',
      body: 'REST TIME CONCLUDED. RETURN TO THE DUNGEON IMMEDIATELY!',
      notificationDetails: notificationDetails,
    );
  }

  tz.TZDateTime _nextInstanceOfDayAndTime(int day, TimeOfDay time) {
    tz.TZDateTime scheduledDate = _nextInstanceOfTime(time);
    while (scheduledDate.weekday != day) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    return scheduledDate;
  }

  tz.TZDateTime _nextInstanceOfTime(TimeOfDay time) {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    return scheduledDate;
  }

  Future<void> cancelHabitNotification(HabitModel habit) async {
    final int baseId = int.parse(habit.id.substring(habit.id.length - 8));

    if (habit.isIntervalHabit) {
      // Cancel all possible interval IDs (up to 48 as per scheduling logic)
      for (int i = 0; i < 48; i++) {
        await _notificationsPlugin.cancel(id: baseId + i);
      }
      return;
    }

    if (habit.type == HabitType.daily) {
      await _notificationsPlugin.cancel(id: baseId);
    } else if (habit.type == HabitType.weekly) {
      for (int day in habit.repeatDays) {
        await _notificationsPlugin.cancel(id: baseId + day);
      }
    }
  }
}
