import 'package:flutter/material.dart';
import '../../settings/ui/settings_screen.dart';
import '../../status/ui/profile_page.dart';

class DashboardController {
  void navigateToSettings(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SettingsScreen()),
    );
  }

  void navigateToProfile(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ProfilePage()),
    );
  }
}
