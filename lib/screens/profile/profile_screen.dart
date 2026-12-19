import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/app_strings.dart';
import '../../providers/settings_provider.dart';
import '../../services/auth/auth_service.dart';
import '../help/help_support_screen.dart';
import '../settings/settings_screen.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final AuthService _authService = AuthService();
  bool _isLoggingOut = false;

  Future<void> _logout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF2E6F40),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (shouldLogout != true || !mounted) return;

    setState(() => _isLoggingOut = true);

    try {
      await _authService.logout();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Logout failed: $e')));
      setState(() => _isLoggingOut = false);
    }
  }

  Future<void> _openEditProfile() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const EditProfileScreen()),
    );
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<SettingsProvider>().language;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cardBg = theme.colorScheme.surface;
    final borderColor = isDark
        ? const Color(0xFF2B3A30)
        : const Color(0xFFE3EAE5);
    final textPrimary = isDark
        ? const Color(0xFFF0F5F1)
        : const Color(0xFF253D2C);
    final textSecondary = isDark
        ? const Color(0xFFABB9AF)
        : const Color(0xFF718078);

    return StreamBuilder<User?>(
      stream: _authService.userChanges,
      initialData: FirebaseAuth.instance.currentUser,
      builder: (context, snapshot) {
        final User? user = snapshot.data;

        return FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          future: user != null
              ? FirebaseFirestore.instance
                    .collection('users')
                    .doc(user.uid)
                    .get()
              : null,
          builder: (context, docSnap) {
            final firestoreName = docSnap.data
                ?.data()?['name']
                ?.toString()
                .trim();
            final authName = user?.displayName?.trim();
            final displayName = (authName != null && authName.isNotEmpty)
                ? authName
                : (firestoreName != null && firestoreName.isNotEmpty)
                ? firestoreName
                : 'Citizen';

            return Scaffold(
              backgroundColor: theme.scaffoldBackgroundColor,
              appBar: AppBar(
                title: Text(
                  AppStrings.tr(lang, 'my_profile'),
                  style: TextStyle(
                    color: textPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                backgroundColor: theme.scaffoldBackgroundColor,
                elevation: 0,
              ),
              body: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: borderColor),
                    ),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 42,
                          backgroundColor: const Color(0xFFEAF1EB),
                          child: Text(
                            displayName.isNotEmpty
                                ? displayName[0].toUpperCase()
                                : 'C',
                            style: const TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF2E6F40),
                            ),
                          ),
                        ),
                        const SizedBox(height: 15),
                        Text(
                          displayName,
                          style: TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                            color: textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          user?.email ?? 'No email available',
                          style: TextStyle(color: textSecondary),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEAF1EB),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            AppStrings.tr(lang, 'citizen_account'),
                            style: const TextStyle(
                              color: Color(0xFF2E6F40),
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    AppStrings.tr(lang, 'account_settings'),
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _profileTile(
                    cardBg: cardBg,
                    borderColor: borderColor,
                    textPrimary: textPrimary,
                    icon: Icons.person_outline,
                    title: AppStrings.tr(lang, 'personal_info'),
                    subtitle: AppStrings.tr(lang, 'personal_info_sub'),
                    onTap: _openEditProfile,
                  ),
                  _profileTile(
                    cardBg: cardBg,
                    borderColor: borderColor,
                    textPrimary: textPrimary,
                    icon: Icons.settings_outlined,
                    title: AppStrings.tr(lang, 'app_settings'),
                    subtitle: AppStrings.tr(lang, 'app_settings_sub'),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SettingsScreen()),
                    ),
                  ),
                  _profileTile(
                    cardBg: cardBg,
                    borderColor: borderColor,
                    textPrimary: textPrimary,
                    icon: Icons.help_outline,
                    title: AppStrings.tr(lang, 'help_support'),
                    subtitle: AppStrings.tr(lang, 'help_support_sub'),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const HelpSupportScreen(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 25),
                  SizedBox(
                    height: 54,
                    child: OutlinedButton.icon(
                      onPressed: _isLoggingOut ? null : _logout,
                      icon: _isLoggingOut
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.logout_rounded),
                      label: Text(
                        _isLoggingOut
                            ? 'Logging out...'
                            : AppStrings.tr(lang, 'logout'),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFE34D4D),
                        side: const BorderSide(color: Color(0xFFE34D4D)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _profileTile({
    required Color cardBg,
    required Color borderColor,
    required Color textPrimary,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: ListTile(
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        leading: Icon(icon, color: const Color(0xFF2E6F40)),
        title: Text(
          title,
          style: TextStyle(fontWeight: FontWeight.w600, color: textPrimary),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(
          Icons.chevron_right_rounded,
          color: Color(0xFF718078),
        ),
      ),
    );
  }
}
