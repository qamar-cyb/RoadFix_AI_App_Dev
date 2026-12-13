import 'package:flutter/material.dart';

import '../home/home_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();

  int _currentPage = 0;

  static const Color _forest = Color(0xFF253D2C);
  static const Color _primary = Color(0xFF2E6F40);
  static const Color _accent = Color(0xFF68BA7F);
  static const Color _mint = Color(0xFFCFFFDC);
  static const Color _background = Color(0xFFF7FAF7);
  static const Color _secondaryText = Color(0xFF718078);

  final List<_OnboardingData> _pages = const [
    _OnboardingData(
      title: 'Discover Road Issues',
      description: 'Help make roads safer by identifying potholes, cracks and other road hazards in your surroundings.',
      icon: Icons.travel_explore_rounded,
      label: 'IDENTIFY ROAD HAZARDS',
      number: '01',
    ),
    _OnboardingData(
      title: 'Report with Location',
      description: 'Capture a photo, share the location and submit a road hazard report in just a few simple steps.',
      icon: Icons.add_a_photo_rounded,
      label: 'REPORT INSTANTLY',
      number: '02',
    ),
    _OnboardingData(
      title: 'Track Improvements',
      description: 'Stay informed about your submitted reports and follow their progress towards safer roads.',
      icon: Icons.track_changes_rounded,
      label: 'MAKE AN IMPACT',
      number: '03',
    ),
  ];

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOutCubic,
      );
    } else {
      _finishOnboarding();
    }
  }

  void _skipOnboarding() {
    _finishOnboarding();
  }

  void _finishOnboarding() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => const HomeScreen()),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLastPage = _currentPage == _pages.length - 1;

    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Column(
          children: [
            // Top navigation
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              child: Row(
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.add_road_rounded,
                        color: _primary,
                        size: 25,
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'ROADFIX AI',
                        style: TextStyle(
                          color: _forest,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: _skipOnboarding,
                    child: const Text(
                      'Skip',
                      style: TextStyle(
                        color: _secondaryText,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Onboarding pages
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _pages.length,
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                },
                itemBuilder: (context, index) {
                  return _buildPage(_pages[index]);
                },
              ),
            ),

            // Bottom controls
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
              child: Column(
                children: [
                  // Page indicators
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_pages.length, (index) {
                      final selected = _currentPage == index;

                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: selected ? 28 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: selected
                              ? _primary
                              : _accent.withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(20),
                        ),
                      );
                    }),
                  ),

                  const SizedBox(height: 28),

                  // Main action button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _nextPage,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            isLastPage ? 'Get Started' : 'Continue',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.3,
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Icon(Icons.arrow_forward_rounded, size: 20),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  Text(
                    'BUILDING SAFER ROADS, TOGETHER.',
                    style: TextStyle(
                      color: _secondaryText.withValues(alpha: 0.8),
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.5,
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

  Widget _buildPage(_OnboardingData data) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final illustrationSize = (constraints.maxHeight * 0.48).clamp(
          220.0,
          340.0,
        );

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const SizedBox(height: 12),

              // Illustration area
              SizedBox(
                height: illustrationSize,
                width: double.infinity,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: illustrationSize * 0.88,
                      height: illustrationSize * 0.88,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _mint.withValues(alpha: 0.48),
                      ),
                    ),

                    Container(
                      width: illustrationSize * 0.68,
                      height: illustrationSize * 0.68,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color: _forest.withValues(alpha: 0.07),
                            blurRadius: 35,
                            offset: const Offset(0, 12),
                          ),
                        ],
                      ),
                      child: Icon(
                        data.icon,
                        size: illustrationSize * 0.29,
                        color: _primary,
                      ),
                    ),

                    // Decorative floating badge
                    Positioned(
                      top: illustrationSize * 0.10,
                      right: illustrationSize * 0.06,
                      child: _floatingBadge(
                        Icons.check_circle_rounded,
                        _accent,
                      ),
                    ),

                    Positioned(
                      bottom: illustrationSize * 0.10,
                      left: illustrationSize * 0.04,
                      child: _floatingBadge(
                        Icons.location_on_rounded,
                        _primary,
                      ),
                    ),

                    Positioned(
                      top: illustrationSize * 0.20,
                      left: illustrationSize * 0.08,
                      child: Text(
                        data.number,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: _primary.withValues(alpha: 0.55),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // Label
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: _mint.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Text(
                  data.label,
                  style: const TextStyle(
                    color: _primary,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.4,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Title
              Text(
                data.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: _forest,
                  fontSize: 27,
                  height: 1.2,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.6,
                ),
              ),

              const SizedBox(height: 14),

              // Description
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 330),
                child: Text(
                  data.description,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: _secondaryText,
                    fontSize: 14,
                    height: 1.7,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),

              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }

  Widget _floatingBadge(IconData icon, Color color) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: _forest.withValues(alpha: 0.10),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Icon(icon, color: color, size: 24),
    );
  }
}

class _OnboardingData {
  final String title;
  final String description;
  final IconData icon;
  final String label;
  final String number;

  const _OnboardingData({
    required this.title,
    required this.description,
    required this.icon,
    required this.label,
    required this.number,
  });
}
