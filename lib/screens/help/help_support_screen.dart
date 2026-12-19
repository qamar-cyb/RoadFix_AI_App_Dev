import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/app_strings.dart';
import '../../providers/settings_provider.dart';
import '../about/about_screen.dart';
import 'contact_support_screen.dart';
import 'faq_screen.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<SettingsProvider>().language;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cardBg = theme.colorScheme.surface;
    final borderColor = isDark ? const Color(0xFF2B3A30) : AppColors.border;
    final textPrimary = isDark
        ? const Color(0xFFF0F5F1)
        : AppColors.textPrimary;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          AppStrings.tr(lang, 'help_support'),
          style: TextStyle(color: textPrimary, fontWeight: FontWeight.bold),
        ),
        backgroundColor: theme.scaffoldBackgroundColor,
        foregroundColor: textPrimary,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _tile(
            cardBg: cardBg,
            borderColor: borderColor,
            textPrimary: textPrimary,
            icon: Icons.quiz_outlined,
            title: 'FAQs',
            subtitle: 'Common questions about AI reporting & tracking',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const FaqScreen()),
            ),
          ),
          _tile(
            cardBg: cardBg,
            borderColor: borderColor,
            textPrimary: textPrimary,
            icon: Icons.support_agent_rounded,
            title: 'Contact Support',
            subtitle: 'Send a message or report an app issue',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ContactSupportScreen()),
            ),
          ),
          _tile(
            cardBg: cardBg,
            borderColor: borderColor,
            textPrimary: textPrimary,
            icon: Icons.info_outline_rounded,
            title: 'About RoadFix AI',
            subtitle: 'App version, mission & system overview',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AboutScreen()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tile({
    required Color cardBg,
    required Color borderColor,
    required Color textPrimary,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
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
        trailing: const Icon(
          Icons.chevron_right_rounded,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}
