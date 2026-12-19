import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/app_strings.dart';
import '../../models/report_model.dart';
import '../../providers/settings_provider.dart';
import '../../services/auth/auth_service.dart';
import '../../services/firebase/report_service.dart';
import '../history/report_detail_screen.dart';

class HomeScreen extends StatelessWidget {
  final ValueChanged<int>? onNavigate;

  const HomeScreen({super.key, this.onNavigate});

  void _openTab(int index) {
    onNavigate?.call(index);
  }

  String _extractFirstName(User? user) {
    final name = user?.displayName?.trim();
    if (name == null || name.isEmpty) {
      return 'Citizen';
    }
    return name.split(' ').first;
  }

  Color _severityColor(String severity) {
    switch (severity) {
      case 'High':
        return AppColors.danger;
      case 'Medium':
        return AppColors.warning;
      default:
        return AppColors.primary;
    }
  }

  void _showComingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature will be available soon.'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.primaryDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _showLanguagePicker(BuildContext context, SettingsProvider settings) {
    final theme = Theme.of(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: theme.colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Select App Language / زبان منتخب کریں',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            for (final lang in ['English', 'Urdu'])
              ListTile(
                leading: const Icon(
                  Icons.language_rounded,
                  color: AppColors.primary,
                ),
                title: Text(lang == 'Urdu' ? 'Urdu (اردو)' : 'English'),
                trailing: settings.language == lang
                    ? const Icon(Icons.check_rounded, color: AppColors.primary)
                    : null,
                onTap: () {
                  settings.setLanguage(lang);
                  Navigator.pop(ctx);
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settingsProvider = context.watch<SettingsProvider>();
    final lang = settingsProvider.language;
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

    return StreamBuilder<User?>(
      stream: AuthService().userChanges,
      initialData: AuthService().currentUser,
      builder: (context, snapshot) {
        final firstName = _extractFirstName(snapshot.data);

        return Scaffold(
          backgroundColor: theme.scaffoldBackgroundColor,
          body: SafeArea(
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      _buildHeader(
                        context,
                        settingsProvider,
                        cardBg,
                        borderColor,
                        textPrimary,
                        textSecondary,
                      ),
                      const SizedBox(height: 28),
                      _buildWelcome(
                        firstName,
                        lang,
                        textPrimary,
                        textSecondary,
                      ),
                      const SizedBox(height: 22),
                      _buildHeroCard(context, lang),
                      const SizedBox(height: 30),
                      _buildSectionHeader(
                        title: AppStrings.tr(lang, 'explore_hazards'),
                        subtitle: 'Know what to look for on the road',
                        textPrimary: textPrimary,
                        textSecondary: textSecondary,
                      ),
                      const SizedBox(height: 15),
                      _buildHazardCategories(
                        cardBg,
                        borderColor,
                        textPrimary,
                        textSecondary,
                      ),
                      const SizedBox(height: 30),
                      _buildSectionHeader(
                        title: AppStrings.tr(lang, 'quick_access'),
                        subtitle: 'Your RoadFix AI shortcuts',
                        textPrimary: textPrimary,
                        textSecondary: textSecondary,
                      ),
                      const SizedBox(height: 15),
                      _buildQuickAccess(
                        context,
                        lang,
                        cardBg,
                        borderColor,
                        textPrimary,
                        textSecondary,
                      ),
                      const SizedBox(height: 30),
                      _buildRecentReports(
                        context,
                        lang,
                        cardBg,
                        borderColor,
                        textPrimary,
                        textSecondary,
                      ),
                      const SizedBox(height: 24),
                      _buildFooter(textSecondary),
                    ]),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(
    BuildContext context,
    SettingsProvider settings,
    Color cardBg,
    Color borderColor,
    Color textPrimary,
    Color textSecondary,
  ) {
    final isUrdu = settings.language == 'Urdu';

    return Row(
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(15),
          ),
          child: const Icon(Icons.route_rounded, color: Colors.white, size: 27),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppConstants.appName,
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                  color: textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                AppConstants.appTagline,
                style: TextStyle(fontSize: 10, color: textSecondary),
              ),
            ],
          ),
        ),
        Material(
          color: cardBg,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            onTap: () => _showLanguagePicker(context, settings),
            borderRadius: BorderRadius.circular(14),
            child: Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: borderColor),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.language_rounded,
                    color: AppColors.primary,
                    size: 19,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    isUrdu ? 'اردو' : 'EN',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Material(
          color: cardBg,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            onTap: () => _showComingSoon(context, 'Notifications'),
            borderRadius: BorderRadius.circular(14),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: borderColor),
              ),
              child: Icon(
                Icons.notifications_none_rounded,
                color: textPrimary,
                size: 23,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWelcome(
    String firstName,
    String lang,
    Color textPrimary,
    Color textSecondary,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${AppStrings.tr(lang, 'hello')}, $firstName 👋',
          style: TextStyle(
            fontSize: 27,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.8,
            color: textPrimary,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          AppStrings.tr(lang, 'tagline_sub'),
          style: TextStyle(fontSize: 14, color: textSecondary, height: 1.4),
        ),
      ],
    );
  }

  Widget _buildHeroCard(BuildContext context, String lang) {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.primaryDark],
        ),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.18),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -38,
            top: -42,
            child: Container(
              width: 165,
              height: 165,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.06),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(23),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.13),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.shield_outlined,
                        size: 15,
                        color: AppColors.mint,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'COMMUNITY SAFETY',
                        style: TextStyle(
                          color: AppColors.mint,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  AppStrings.tr(lang, 'spotted_hazard'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                    height: 1.2,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 9),
                const Text(
                  'Your report can help make streets safer for everyone. Capture it and let your community know.',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  height: 49,
                  child: ElevatedButton(
                    onPressed: () => _openTab(2),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.mint,
                      foregroundColor: AppColors.primaryDark,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.add_a_photo_rounded, size: 18),
                        const SizedBox(width: 9),
                        Text(
                          AppStrings.tr(lang, 'report_hazard'),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.arrow_forward_rounded, size: 17),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader({
    required String title,
    required String subtitle,
    required Color textPrimary,
    required Color textSecondary,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: textPrimary,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 5),
        Text(subtitle, style: TextStyle(fontSize: 12, color: textSecondary)),
      ],
    );
  }

  Widget _buildHazardCategories(
    Color cardBg,
    Color borderColor,
    Color textPrimary,
    Color textSecondary,
  ) {
    final categories = [
      _HazardCategory(
        title: 'Potholes',
        subtitle: 'Road holes',
        icon: Icons.circle_outlined,
        color: AppColors.danger,
        background: const Color(0xFFFFEEEE),
      ),
      _HazardCategory(
        title: 'Cracks',
        subtitle: 'Surface damage',
        icon: Icons.broken_image_outlined,
        color: AppColors.warning,
        background: const Color(0xFFFFF4E7),
      ),
      _HazardCategory(
        title: 'Debris',
        subtitle: 'Road obstacles',
        icon: Icons.delete_outline_rounded,
        color: AppColors.primary,
        background: const Color(0xFFEAF5ED),
      ),
    ];
    return Row(
      children: categories.map((category) {
        return Expanded(
          child: Container(
            margin: EdgeInsets.only(
              right: category == categories.last ? 0 : 10,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 15),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              children: [
                Container(
                  width: 43,
                  height: 43,
                  decoration: BoxDecoration(
                    color: category.background,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(category.icon, color: category.color, size: 23),
                ),
                const SizedBox(height: 11),
                Text(
                  category.title,
                  style: TextStyle(
                    color: textPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  category.subtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: textSecondary, fontSize: 9),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildQuickAccess(
    BuildContext context,
    String lang,
    Color cardBg,
    Color borderColor,
    Color textPrimary,
    Color textSecondary,
  ) {
    return Column(
      children: [
        _quickAccessTile(
          cardBg: cardBg,
          borderColor: borderColor,
          textPrimary: textPrimary,
          textSecondary: textSecondary,
          icon: Icons.map_outlined,
          title: AppStrings.tr(lang, 'explore_map'),
          subtitle: 'Discover road issues around you',
          iconColor: const Color(0xFF3478C8),
          iconBackground: const Color(0xFFEDF4FF),
          onTap: () => _openTab(1),
        ),
        const SizedBox(height: 11),
        _quickAccessTile(
          cardBg: cardBg,
          borderColor: borderColor,
          textPrimary: textPrimary,
          textSecondary: textSecondary,
          icon: Icons.assignment_outlined,
          title: AppStrings.tr(lang, 'my_reports'),
          subtitle: 'View and track your submissions',
          iconColor: AppColors.primary,
          iconBackground: const Color(0xFFEAF5ED),
          onTap: () => _openTab(3),
        ),
        const SizedBox(height: 11),
        _quickAccessTile(
          cardBg: cardBg,
          borderColor: borderColor,
          textPrimary: textPrimary,
          textSecondary: textSecondary,
          icon: Icons.person_outline_rounded,
          title: AppStrings.tr(lang, 'my_profile'),
          subtitle: 'Account details and preferences',
          iconColor: const Color(0xFF8B62B5),
          iconBackground: const Color(0xFFF3EDFA),
          onTap: () => _openTab(4),
        ),
      ],
    );
  }

  Widget _quickAccessTile({
    required Color cardBg,
    required Color borderColor,
    required Color textPrimary,
    required Color textSecondary,
    required IconData icon,
    required String title,
    required String subtitle,
    required Color iconColor,
    required Color iconBackground,
    required VoidCallback onTap,
  }) {
    return Material(
      color: cardBg,
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(17),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            children: [
              Container(
                width: 45,
                height: 45,
                decoration: BoxDecoration(
                  color: iconBackground,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: iconColor, size: 23),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      subtitle,
                      style: TextStyle(color: textSecondary, fontSize: 11),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 15,
                color: textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecentReports(
    BuildContext context,
    String lang,
    Color cardBg,
    Color borderColor,
    Color textPrimary,
    Color textSecondary,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  AppStrings.tr(lang, 'recent_reports'),
                  style: TextStyle(
                    color: textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => _openTab(3),
                child: const Text(
                  'View all',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          StreamBuilder<List<ReportModel>>(
            stream: ReportService().streamMyReports(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.primary,
                    ),
                  ),
                );
              }
              final recent = (snapshot.data ?? <ReportModel>[])
                  .take(3)
                  .toList();
              if (recent.isEmpty) {
                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 22),
                  decoration: BoxDecoration(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: const BoxDecoration(
                          color: AppColors.mint,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.assignment_outlined,
                          color: AppColors.primary,
                          size: 26,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Your reports will appear here',
                        style: TextStyle(
                          color: textPrimary,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Submit your first road hazard report to get started.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: textSecondary, fontSize: 11),
                      ),
                      const SizedBox(height: 13),
                      TextButton.icon(
                        onPressed: () => _openTab(2),
                        icon: const Icon(Icons.add_rounded, size: 17),
                        label: const Text('Create a report'),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                );
              }
              return Column(
                children: recent.map((report) {
                  final sevColor = _severityColor(report.severity);
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ReportDetailScreen(report: report),
                          ),
                        );
                      },
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Theme.of(context).scaffoldBackgroundColor,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                width: 48,
                                height: 48,
                                color: sevColor.withValues(alpha: 0.14),
                                child: report.imageUrl.isNotEmpty
                                    ? Image.network(
                                        report.imageUrl,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, _, _) => Icon(
                                          Icons.report_problem_outlined,
                                          color: sevColor,
                                          size: 22,
                                        ),
                                      )
                                    : Icon(
                                        Icons.report_problem_outlined,
                                        color: sevColor,
                                        size: 22,
                                      ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    report.hazardType,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${report.severity} Priority • ${report.description}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEAF5ED),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                report.status,
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(Color textSecondary) {
    return Center(
      child: Column(
        children: [
          const Icon(
            Icons.shield_rounded,
            color: AppColors.secondary,
            size: 20,
          ),
          const SizedBox(height: 7),
          Text(
            'Building Safer Roads, Together.',
            style: TextStyle(
              color: textSecondary,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'RoadFix AI  •  Version ${AppConstants.appVersion}',
            style: TextStyle(color: AppColors.disabled, fontSize: 10),
          ),
        ],
      ),
    );
  }
}

class _HazardCategory {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final Color background;
  const _HazardCategory({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.background,
  });
}
