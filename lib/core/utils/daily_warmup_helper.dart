import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> showDailyWarmupIfNeeded(BuildContext context) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final String? lastAlertDate = prefs.getString('last_warmup_alert_date');
    final String today = DateTime.now().toIso8601String().substring(0, 10);

    if (lastAlertDate != today) {
      if (!context.mounted) return;

      final result = await showGeneralDialog<bool>(
        context: context,
        barrierDismissible: false,
        barrierColor: Colors.black.withValues(alpha: 0.9),
        transitionDuration: const Duration(milliseconds: 300),
        pageBuilder: (context, anim1, anim2) {
          return Center(
            child: Material(
              color: Colors.transparent,
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  color: const Color(0xFF0A0E0E),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: const Color(0xFFFF4B4B), // Red Glow for Warning
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFF4B4B).withValues(alpha: 0.3),
                      blurRadius: 20,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Header
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: Color(0xFFFF4B4B),
                            width: 1,
                          ),
                        ),
                      ),
                      child: const Text(
                        '[ SYSTEM ALERT ]',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFFFF4B4B),
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2,
                        ),
                      ),
                    ),
                    // Message
                    const Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 30,
                      ),
                      child: Text(
                        'Attention Player: Warm up for 3–5 minutes before starting your daily grind.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          height: 1.5,
                          letterSpacing: 1.1,
                        ),
                      ),
                    ),
                    // Button
                    Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: GestureDetector(
                        onTap: () => Navigator.of(context).pop(true),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 40,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.white24),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'CONFIRM',
                            style: TextStyle(
                              color: Color(0xFF00D1FF),
                              fontWeight: FontWeight.bold,
                              letterSpacing: 2,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );

      if (result == true) {
        await prefs.setString('last_warmup_alert_date', today);
      }
    }
  } catch (e) {
    debugPrint("Error checking warmup alert: $e");
    // Fail silently to allow navigation
  }
}
