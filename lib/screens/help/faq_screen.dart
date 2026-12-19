import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class FaqScreen extends StatelessWidget {
  const FaqScreen({super.key});

  final List<Map<String, String>> _faqs = const [
    {
      'q': 'How does RoadFix AI detect road hazards?',
      'a': 'When you upload or capture a road photo, our custom-trained YOLOv8 computer vision model analyzes the image to detect road damage, estimate priority/severity, and pre-fill report details.',
    },
    {
      'q': 'Why is GPS location required?',
      'a': 'Exact latitude and longitude help road maintenance authorities locate the exact pothole or damage on the map and verify duplicate reports.',
    },
    {
      'q': 'Can I edit AI-detected hazard details before submitting?',
      'a': 'Yes. AI detection is an assistive tool—you can review and adjust the hazard category, priority level, or description before submitting.',
    },
    {
      'q': 'How do I track my submitted report?',
      'a': 'Open the Reports tab in the bottom navigation bar to view real-time status updates: Pending, Verified, Under Repair, or Resolved.',
    },
  ];

  @override
  Widget build(BuildContext context) {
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
          'FAQs',
          style: TextStyle(color: textPrimary, fontWeight: FontWeight.bold),
        ),
        backgroundColor: theme.scaffoldBackgroundColor,
        foregroundColor: textPrimary,
        elevation: 0,
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: _faqs.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final item = _faqs[index];
          return Container(
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: borderColor),
            ),
            child: ExpansionTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: Text(
                item['q']!,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: textPrimary,
                ),
              ),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              children: [
                Text(
                  item['a']!,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.5,
                    color: textSecondary,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
