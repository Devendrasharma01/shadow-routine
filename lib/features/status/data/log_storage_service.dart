import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

class LogStorageService {
  static const String _logKey = 'user_historical_logs';

  /// Saves the historical log to local storage.
  /// Holds a maximum of 30 days of records.
  static Future<void> saveLogs(List<Map<String, dynamic>> logs) async {
    final prefs = await SharedPreferences.getInstance();

    // Ensure we only keep the most recent 30 entries
    // Sorting by date descending first to be safe
    logs.sort(
      (a, b) => DateTime.parse(b['date']).compareTo(DateTime.parse(a['date'])),
    );

    final limitedLogs = logs.take(30).toList();
    final String encoded = json.encode(limitedLogs);
    await prefs.setString(_logKey, encoded);
  }

  /// Loads the historical log from local storage.
  static Future<List<Map<String, dynamic>>> loadLogs() async {
    final prefs = await SharedPreferences.getInstance();
    final String? encoded = prefs.getString(_logKey);
    if (encoded == null) return [];

    final List<dynamic> decoded = json.decode(encoded);
    List<Map<String, dynamic>> logs = decoded
        .map((e) => Map<String, dynamic>.from(e))
        .toList();

    return logs;
  }

  /// Automatically deletes entries older than 30 days.
  static Future<void> purgeExpiredLogs() async {
    final prefs = await SharedPreferences.getInstance();
    final String? encoded = prefs.getString(_logKey);
    if (encoded == null) return;

    final List<dynamic> decoded = json.decode(encoded);
    final DateTime threshold = DateTime.now().subtract(
      const Duration(days: 30),
    );
    final DateFormat formatter = DateFormat('yyyy-MM-dd');

    final List<Map<String, dynamic>> validLogs = decoded
        .map((e) => Map<String, dynamic>.from(e))
        .where((log) {
          final DateTime logDate = DateTime.parse(log['date']);
          return logDate.isAfter(threshold) ||
              formatter.format(logDate) == formatter.format(threshold);
        })
        .toList();

    if (validLogs.length != decoded.length) {
      await prefs.setString(_logKey, json.encode(validLogs));
    }
  }

  /// Clears all log data (used for hard reset).
  static Future<void> clearAllLogs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_logKey);
  }

  /// Helper to format log entry
  static Map<String, dynamic> createEntry(DateTime date, bool isPerfectClear) {
    return {
      'date': DateFormat('yyyy-MM-dd').format(date),
      'dayName': DateFormat('EEEE, MMM d').format(date).toUpperCase(),
      'isPerfectClear': isPerfectClear,
    };
  }
}
