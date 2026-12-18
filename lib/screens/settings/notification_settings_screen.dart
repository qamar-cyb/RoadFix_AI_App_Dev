import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../providers/settings_provider.dart';

class NotificationSettingsScreen extends StatelessWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Notifications',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _switchCard(
            title: 'Push Notifications',
            subtitle: 'Enable all RoadFix AI alerts on this device',
            value: settings.notificationsEnabled,
            onChanged: settings.setNotificationsEnabled,
          ),
          _switchCard(
            title: 'Report Status Updates',
            subtitle: 'Get notified when reports are verified or resolved',
            value: settings.statusUpdatesEnabled,
            onChanged: settings.notificationsEnabled
                ? settings.setStatusUpdatesEnabled
                : null,
          ),
          _switchCard(
            title: 'Nearby Road Hazards',
            subtitle: 'Alerts about high-priority hazards in your area',
            value: settings.nearbyHazardsEnabled,
            onChanged: settings.notificationsEnabled
                ? settings.setNearbyHazardsEnabled
                : null,
          ),
        ],
      ),
    );
  }

  Widget _switchCard({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool>? onChanged,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: SwitchListTile(
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        value: value,
        activeTrackColor: AppColors.primary,
        onChanged: onChanged,
      ),
    );
  }
}
