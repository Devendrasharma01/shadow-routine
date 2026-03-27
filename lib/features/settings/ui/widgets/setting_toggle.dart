import 'package:flutter/material.dart';

class SettingToggle extends StatelessWidget {
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  const SettingToggle({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Switch(
      value: value,
      onChanged: onChanged,
      activeThumbColor: const Color(0xFFB44BFF),
      activeTrackColor: const Color(0xFFB44BFF).withValues(alpha: 0.5),
    );
  }
}
