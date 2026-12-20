import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/app_strings.dart';
import '../../models/report_model.dart';
import '../../providers/settings_provider.dart';
import '../../services/firebase/report_service.dart';
import 'report_detail_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final ReportService _reportService = ReportService();
  String _selectedFilter = 'All';

  final List<String> _filters = const [
    'All',
    'Pending',
    'Verified',
    'Approved',
    'Repaired',
  ];

  List<ReportModel> _showcaseReports() {
    final now = DateTime.now();
    return [
      ReportModel(
        id: 'sample_verified_1',
        userId: 'citizen_demo',
        userName: 'Citizen',
        imageUrl: '',
        hazardType: 'Pothole',
        severity: 'High',
        description: 'AI Detected: Pothole (91.4% confidence) with High priority near Murree Road.',
        latitude: 33.6007,
        longitude: 73.0679,
        address: 'Murree Road, Committee Chowk, Rawalpindi',
        status: 'Verified',
        aiDetectedClass: 'pothole',
        aiConfidence: 0.914,
        createdAt: now.subtract(const Duration(hours: 6)),
        updatedAt: now.subtract(const Duration(hours: 3)),
      ),
      ReportModel(
        id: 'sample_verified_2',
        userId: 'citizen_demo',
        userName: 'Citizen',
        imageUrl: '',
        hazardType: 'Drain Hole',
        severity: 'High',
        description: 'AI Detected: Drain Hole (88.7% confidence) with High priority — open roadside drain.',
        latitude: 33.5952,
        longitude: 73.0531,
        address: 'Bank Road, Saddar, Rawalpindi',
        status: 'Verified',
        aiDetectedClass: 'Drain Hole',
        aiConfidence: 0.887,
        createdAt: now.subtract(const Duration(days: 1, hours: 2)),
        updatedAt: now.subtract(const Duration(hours: 18)),
      ),
      ReportModel(
        id: 'sample_approved_1',
        userId: 'citizen_demo',
        userName: 'Citizen',
        imageUrl: '',
        hazardType: 'Crack',
        severity: 'Medium',
        description: 'AI Detected: Cracks (84.2% confidence) with Medium priority — road resurfacing approved.',
        latitude: 33.6425,
        longitude: 73.0748,
        address: 'Chandni Chowk, Satellite Town, Rawalpindi',
        status: 'Approved',
        aiDetectedClass: 'Cracks',
        aiConfidence: 0.842,
        createdAt: now.subtract(const Duration(days: 2, hours: 5)),
        updatedAt: now.subtract(const Duration(days: 1)),
      ),
      ReportModel(
        id: 'sample_repaired_1',
        userId: 'citizen_demo',
        userName: 'Citizen',
        imageUrl: '',
        hazardType: 'Garbage / Debris',
        severity: 'Low',
        description: 'AI Detected: Garbage (86.5% confidence) — roadside debris cleared and road restored.',
        latitude: 33.5684,
        longitude: 73.0342,
        address: 'Dhamial Road, Rawalpindi',
        status: 'Repaired',
        aiDetectedClass: 'Garbage',
        aiConfidence: 0.865,
        createdAt: now.subtract(const Duration(days: 4)),
        updatedAt: now.subtract(const Duration(days: 2)),
      ),
    ];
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

  Color _statusBgColor(String status) {
    switch (status) {
      case 'Verified':
        return const Color(0xFFE8F1FC);
      case 'Approved':
        return const Color(0xFFFFF4E5);
      case 'Repaired':
      case 'Resolved':
        return const Color(0xFFEAF5ED);
      default:
        return const Color(0xFFF1F4F2);
    }
  }

  Color _statusTextColor(String status) {
    switch (status) {
      case 'Verified':
        return const Color(0xFF1D63B8);
      case 'Approved':
        return const Color(0xFFD97706);
      case 'Repaired':
      case 'Resolved':
        return AppColors.primary;
      default:
        return const Color(0xFF5A6B60);
    }
  }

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
    final textSecondary = isDark
        ? const Color(0xFFABB9AF)
        : AppColors.textSecondary;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          AppStrings.tr(lang, 'my_reports'),
          style: TextStyle(color: textPrimary, fontWeight: FontWeight.bold),
        ),
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
      ),
      body: Column(
        children: [
          SizedBox(
            height: 46,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              scrollDirection: Axis.horizontal,
              itemCount: _filters.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final filter = _filters[index];
                final isSelected = _selectedFilter == filter;
                return ChoiceChip(
                  label: Text(filter),
                  selected: isSelected,
                  onSelected: (_) => setState(() => _selectedFilter = filter),
                  selectedColor: AppColors.primary,
                  backgroundColor: cardBg,
                  labelStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: isSelected ? Colors.white : textPrimary,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                      color: isSelected ? AppColors.primary : borderColor,
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: StreamBuilder<List<ReportModel>>(
              stream: _reportService.streamMyReports(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  );
                }

                final liveReports = snapshot.data ?? <ReportModel>[];
                final allReports = [...liveReports, ..._showcaseReports()];

                final filtered = _selectedFilter == 'All'
                    ? allReports
                    : allReports
                          .where((r) => r.status == _selectedFilter)
                          .toList();

                if (filtered.isEmpty) {
                  return _buildEmptyState(lang, textPrimary, textSecondary);
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    return _buildReportCard(
                      context,
                      filtered[index],
                      cardBg,
                      borderColor,
                      textPrimary,
                      textSecondary,
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReportCard(
    BuildContext context,
    ReportModel report,
    Color cardBg,
    Color borderColor,
    Color textPrimary,
    Color textSecondary,
  ) {
    final sevColor = _severityColor(report.severity);

    return Material(
      color: cardBg,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ReportDetailScreen(report: report),
            ),
          );
        },
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  width: 56,
                  height: 56,
                  color: sevColor.withValues(alpha: 0.14),
                  child: report.imageUrl.isNotEmpty
                      ? Image.network(
                          report.imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Icon(
                            Icons.report_problem_outlined,
                            color: sevColor,
                          ),
                        )
                      : Icon(Icons.report_problem_outlined, color: sevColor),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            report.hazardType,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: textPrimary,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _statusBgColor(report.status),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            report.status,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: _statusTextColor(report.status),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      report.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: textSecondary),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Priority: ${report.severity} • '
                      '${report.latitude.toStringAsFixed(4)}, ${report.longitude.toStringAsFixed(4)}',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: sevColor,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Icon(Icons.chevron_right_rounded, color: textSecondary),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(String lang, Color textPrimary, Color textSecondary) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 82,
              width: 82,
              decoration: BoxDecoration(
                color: const Color(0xFFEAF1EB),
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(
                Icons.assignment_outlined,
                size: 40,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              AppStrings.tr(lang, 'no_reports_yet'),
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              AppStrings.tr(lang, 'reports_appear_hint'),
              textAlign: TextAlign.center,
              style: TextStyle(color: textSecondary, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}
