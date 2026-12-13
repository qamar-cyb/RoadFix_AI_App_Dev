import 'dart:async';

import 'package:flutter/material.dart';

import '../onboarding/onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _contentAnimation;

  Timer? _navigationTimer;

  // RoadFix AI Brand Colors
  static const Color _deepForest = Color(0xFF253D2C);
  static const Color _primaryGreen = Color(0xFF2E6F40);
  static const Color _accentGreen = Color(0xFF68BA7F);
  static const Color _mint = Color(0xFFCFFFDC);
  static const Color _white = Color(0xFFFFFFFF);

  // Actual RoadFix AI Logo
  static const String _logoPath =
      'assets/images/ROADFIX AI_ Building Safer Roads.png';

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.75, curve: Curves.easeIn),
    );

    _scaleAnimation = Tween<double>(begin: 0.82, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.85, curve: Curves.easeOutCubic),
      ),
    );

    _contentAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.35, 1.0, curve: Curves.easeIn),
    );

    _controller.forward();

    // Navigate to onboarding after splash duration
    _navigationTimer = Timer(const Duration(seconds: 4), _navigateToOnboarding);
  }

  void _navigateToOnboarding() {
    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) {
          return const OnboardingScreen();
        },
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 650),
      ),
    );
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _deepForest,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_deepForest, _primaryGreen, _deepForest],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: Stack(
          children: [
            // Background decorative elements
            Positioned(top: -120, right: -110, child: _backgroundCircle(300)),

            Positioned(bottom: -140, left: -120, child: _backgroundCircle(330)),

            Positioned(
              top: MediaQuery.of(context).size.height * 0.30,
              left: -160,
              child: _backgroundCircle(230),
            ),

            // Main content
            SafeArea(
              child: Column(
                children: [
                  const Spacer(flex: 2),

                  // Animated Logo
                  Expanded(
                    flex: 6,
                    child: Center(
                      child: AnimatedBuilder(
                        animation: _controller,
                        builder: (context, child) {
                          return Opacity(
                            opacity: _fadeAnimation.value,
                            child: Transform.scale(
                              scale: _scaleAnimation.value,
                              child: child,
                            ),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 28),
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final logoSize = (constraints.maxHeight * 0.85)
                                  .clamp(180.0, 340.0);

                              return Image.asset(
                                _logoPath,
                                width: logoSize,
                                height: logoSize,
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) {
                                  return const Icon(
                                    Icons.broken_image_outlined,
                                    color: _mint,
                                    size: 90,
                                  );
                                },
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Brand tagline
                  AnimatedBuilder(
                    animation: _contentAnimation,
                    builder: (context, child) {
                      return Opacity(
                        opacity: _contentAnimation.value,
                        child: child,
                      );
                    },
                    child: Column(
                      children: [
                        Container(
                          width: 42,
                          height: 2,
                          decoration: BoxDecoration(
                            color: _accentGreen,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),

                        const SizedBox(height: 18),

                        const Text(
                          'BUILDING SAFER ROADS, TOGETHER.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: _mint,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 2.0,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const Spacer(flex: 2),

                  // Bottom loading indicator
                  Padding(
                    padding: const EdgeInsets.only(bottom: 32),
                    child: Column(
                      children: [
                        const SizedBox(
                          width: 23,
                          height: 23,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: _mint,
                          ),
                        ),

                        const SizedBox(height: 18),

                        Text(
                          'VERSION 1.0.0',
                          style: TextStyle(
                            color: _white.withValues(alpha: 0.65),
                            fontSize: 9,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Decorative background circles
  Widget _backgroundCircle(double size) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: _mint.withValues(alpha: 0.045), width: 1.3),
        ),
      ),
    );
  }
}
