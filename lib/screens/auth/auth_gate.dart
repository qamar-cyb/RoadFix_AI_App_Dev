import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../services/auth/auth_service.dart';
import '../auth/login_screen.dart';
import '../navigation/main_navigation_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();

    return StreamBuilder<bool>(
      stream: AuthService.verifyingStream,
      initialData: AuthService.isVerifyingLogin,
      builder: (context, verifySnap) {
        final isVerifying = verifySnap.data ?? false;

        return StreamBuilder<User?>(
          stream: authService.authStateChanges,
          builder: (context, snapshot) {
            // Wait until Firebase checks the authentication state.
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                backgroundColor: Color(0xFFF7FAF7),
                body: Center(
                  child: CircularProgressIndicator(color: Color(0xFF2E6F40)),
                ),
              );
            }

            // Display an error if authentication state cannot be loaded.
            if (snapshot.hasError) {
              return Scaffold(
                backgroundColor: const Color(0xFFF7FAF7),
                body: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.error_outline_rounded,
                          color: Color(0xFFE34D4D),
                          size: 48,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Authentication Error',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF253D2C),
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Unable to verify your account. '
                          'Please restart the application.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Color(0xFF718078)),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }

            // Authenticated user (and not mid-verification): open main navigation.
            if (snapshot.data != null && !isVerifying) {
              return const MainNavigationScreen();
            }

            // No authenticated user or verifying Google login: stay on login.
            return const LoginScreen();
          },
        );
      },
    );
  }
}
