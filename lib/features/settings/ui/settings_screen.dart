import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../logic/settings_provider.dart';
import '../../../core/providers/player_data_manager.dart';
import '../../status/logic/user_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<SettingsProvider>(
      builder: (context, settings, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'SETTINGS',
              style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5),
            ),
            backgroundColor: Colors.transparent,
            elevation: 0,
          ),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _buildSectionHeader('SYSTEM'),
              _buildSettingTile(
                icon: Icons.palette_outlined,
                title: 'Theme Mode',
                subtitle: 'Dark / Light',
                trailing: Switch(
                  value: settings.isDarkMode,
                  onChanged: (v) => settings.toggleTheme(),
                ),
              ),
              _buildSettingTile(
                icon: Icons.notifications_none_outlined,
                title: 'Notifications',
                subtitle: 'Quest reminders & daily login',
                trailing: Switch(
                  value: settings.notificationsEnabled,
                  onChanged: (v) => settings.toggleNotifications(),
                ),
              ),
              _buildSettingTile(
                icon: Icons.bug_report_outlined,
                title: 'Debug Mode',
                subtitle: 'Enable dashboard debug gestures',
                trailing: Switch(
                  value: settings.debugMode,
                  onChanged: (v) => settings.toggleDebugMode(),
                  activeThumbColor: const Color(0xFF00FF94),
                ),
              ),
              const SizedBox(height: 20),
              _buildSectionHeader('ACCOUNT'),
              _buildSettingTile(
                icon: Icons.person_outline,
                title: 'Profile Sync',
                subtitle: 'Connect to cloud save',
              ),
              _buildSettingTile(
                icon: Icons.refresh,
                title: 'Hard Reset (Debug)',
                subtitle: 'Reset level, title, and attributes',
                textColor: Colors.orangeAccent,
                onTap: () {
                  _showResetConfirmation(context);
                },
              ),
              _buildSettingTile(
                icon: Icons.delete_forever_outlined,
                title: 'Reset Data',
                subtitle: 'Permanent deletion of progress',
                textColor: Colors.redAccent,
              ),
            ],
          ),
        );
      },
    );
  }

  void _showResetConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF0A0E0E),
        title: const Text(
          'HARD RESET',
          style: TextStyle(
            color: Colors.orangeAccent,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: const Text(
          'This will reset your level to 1, title to NONE, and all attributes to base values. Continue?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'CANCEL',
              style: TextStyle(color: Colors.white38),
            ),
          ),
          TextButton(
            onPressed: () {
              context.read<PlayerDataManager>().debugResetStats();
              context.read<UserProvider>().hardReset();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('System Reset Complete')),
              );
            },
            child: const Text(
              'RESET',
              style: TextStyle(color: Colors.orangeAccent),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Text(
        title,
        style: const TextStyle(
          color: Color(0xFF00D1FF),
          fontWeight: FontWeight.bold,
          fontSize: 12,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildSettingTile({
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
    Color? textColor,
    VoidCallback? onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF121818),
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: textColor ?? Colors.white70),
        title: Text(
          title,
          style: TextStyle(
            color: textColor ?? Colors.white,
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitle: subtitle != null
            ? Text(
                subtitle,
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              )
            : null,
        trailing: trailing,
      ),
    );
  }
}
