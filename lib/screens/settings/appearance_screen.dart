import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/app_strings.dart';
import '../../providers/settings_provider.dart';
import '../../providers/theme_provider.dart';

class AppearanceScreen extends StatelessWidget {
  const AppearanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final lang = context.watch<SettingsProvider>().language;
    final currentMode = themeProvider.themeMode;

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cardBg = theme.colorScheme.surface;
    final borderColor = isDark ? const Color(0xFF2B3A30) : AppColors.border;
    final textPrimary = isDark
        ? const Color(0xFFF0F5F1)
        : AppColors.textPrimary;
    final textSecondary = isDark
        ? const Color(0xFFABB9AF)
        : AppColors.textSecondary;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          AppStrings.tr(lang, 'appearance'),
          style: TextStyle(color: textPrimary, fontWeight: FontWeight.bold),
        ),
        backgroundColor: theme.scaffoldBackgroundColor,
        foregroundColor: textPrimary,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Choose how RoadFix AI looks on your device.',
            style: TextStyle(color: textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 16),
          _modeTile(
            cardBg: cardBg,
            borderColor: borderColor,
            textPrimary: textPrimary,
            title: 'System Default',
            subtitle: 'Match your phone display settings',
            icon: Icons.brightness_auto_rounded,
            selected: currentMode == ThemeMode.system,
            onTap: () => themeProvider.setThemeMode(ThemeMode.system),
          ),
          _modeTile(
            cardBg: cardBg,
            borderColor: borderColor,
            textPrimary: textPrimary,
            title: 'Light Mode',
            subtitle: 'Clean daylight forest palette',
            icon: Icons.light_mode_rounded,
            selected: currentMode == ThemeMode.light,
            onTap: () => themeProvider.setThemeMode(ThemeMode.light),
          ),
          _modeTile(
            cardBg: cardBg,
            borderColor: borderColor,
            textPrimary: textPrimary,
            title: 'Dark Mode',
            subtitle: 'Low-glare dark green theme',
            icon: Icons.dark_mode_rounded,
            selected: currentMode == ThemeMode.dark,
            onTap: () => themeProvider.setThemeMode(ThemeMode.dark),
          ),
        ],
      ),
    );
  }

  Widget _modeTile({
    required Color cardBg,
    required Color borderColor,
    required Color textPrimary,
    required String title,
    required String subtitle,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: selected ? AppColors.primary : borderColor,
          width: selected ? 1.6 : 1.0,
        ),
      ),
      child: ListTile(
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        leading: Icon(icon, color: AppColors.primary),
        title: Text(
          title,
          style: TextStyle(fontWeight: FontWeight.w700, color: textPrimary),
        ),
        subtitle: Text(subtitle),
        trailing: Icon(
          selected
              ? Icons.radio_button_checked_rounded
              : Icons.radio_button_off_rounded,
          color: selected ? AppColors.primary : AppColors.disabled,
        ),
      ),
    );
  }
}
