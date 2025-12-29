import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:point_fight/utils/theme.dart';
import 'package:point_fight/services/secure_storage_service.dart';
import 'package:point_fight/screens/auth_choice_screen.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<OnboardingSlide> _slides = [
    OnboardingSlide(
      icon: Icons.sports_martial_arts_rounded,
      title: 'POINT FIGHT',
      subtitle: 'TRAINER',
      description: 'Allenati come un campione.\nIl timer professionale per ogni tipo di workout.',
      gradientColors: [AppColors.primaryStart, AppColors.primaryEnd],
      orbColor: AppColors.primaryStart,
    ),
    OnboardingSlide(
      icon: Icons.timer_rounded,
      title: 'TIMER',
      subtitle: 'INTERVALLATO',
      description: 'Round di lavoro e riposo personalizzabili.\nAudio, vibrazione e countdown vocale.',
      gradientColors: [AppColors.secondary, const Color(0xFF0099CC)],
      orbColor: AppColors.secondary,
    ),
    OnboardingSlide(
      icon: Icons.bar_chart_rounded,
      title: 'STATISTICHE',
      subtitle: 'E PROGRESSI',
      description: 'Monitora i tuoi allenamenti nel tempo.\nGrafici dettagliati e sync cloud.',
      gradientColors: [AppColors.accent, const Color(0xFF00CC88)],
      orbColor: AppColors.accent,
    ),
  ];

  void _nextPage() {
    if (_currentPage < _slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      _completeOnboarding();
    }
  }

  void _skipOnboarding() {
    _completeOnboarding();
  }

  Future<void> _completeOnboarding() async {
    await SecureStorageService().saveOnboardingCompleted();
    if (mounted) {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => const AuthChoiceScreen(),
          transitionsBuilder: (_, animation, __, child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 500),
        ),
      );
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: Stack(
        children: [
          // Background gradient orbs
          _buildBackgroundOrbs(),

          // Page content
          SafeArea(
            child: Column(
              children: [
                // Skip button
                Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: TextButton(
                      onPressed: _skipOnboarding,
                      child: Text(
                        'Salta',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ),

                // PageView
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: _slides.length,
                    onPageChanged: (index) {
                      setState(() => _currentPage = index);
                    },
                    itemBuilder: (context, index) {
                      return _buildSlide(_slides[index], index);
                    },
                  ),
                ),

                // Page indicators + Next button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Page indicators
                      Row(
                        children: List.generate(_slides.length, (index) {
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            margin: const EdgeInsets.only(right: 8),
                            width: _currentPage == index ? 28 : 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: _currentPage == index
                                  ? _slides[_currentPage].gradientColors[0]
                                  : Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(5),
                            ),
                          );
                        }),
                      ),

                      // Next/Start button
                      GestureDetector(
                        onTap: _nextPage,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          padding: EdgeInsets.symmetric(
                            horizontal: _currentPage == _slides.length - 1 ? 32 : 20,
                            vertical: 16,
                          ),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: _slides[_currentPage].gradientColors,
                            ),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: _slides[_currentPage].gradientColors[0].withOpacity(0.4),
                                blurRadius: 20,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _currentPage == _slides.length - 1 ? 'INIZIA' : 'AVANTI',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Icon(
                                _currentPage == _slides.length - 1
                                    ? Icons.rocket_launch_rounded
                                    : Icons.arrow_forward_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                            ],
                          ),
                        ),
                      )
                      .animate(
                        key: ValueKey(_currentPage),
                      )
                      .scale(duration: 200.ms, begin: const Offset(0.95, 0.95)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackgroundOrbs() {
    final slide = _slides[_currentPage];
    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      child: Stack(
        children: [
          // Top left orb
          Positioned(
            top: -100,
            left: -100,
            child: Container(
              width: 350,
              height: 350,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    slide.orbColor.withOpacity(0.25),
                    slide.orbColor.withOpacity(0.05),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          // Bottom right orb
          Positioned(
            bottom: -50,
            right: -80,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    slide.gradientColors[1].withOpacity(0.2),
                    slide.gradientColors[1].withOpacity(0.05),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          // Center glow
          Positioned(
            top: MediaQuery.of(context).size.height * 0.25,
            left: MediaQuery.of(context).size.width * 0.2,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    slide.orbColor.withOpacity(0.15),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSlide(OnboardingSlide slide, int index) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Icon container
          Container(
            padding: const EdgeInsets.all(36),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: slide.gradientColors,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: slide.gradientColors[0].withOpacity(0.5),
                  blurRadius: 50,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Icon(
              slide.icon,
              size: 72,
              color: Colors.white,
            ),
          )
          .animate(
            key: ValueKey(index),
          )
          .scale(duration: 500.ms, curve: Curves.easeOutBack)
          .shimmer(delay: 800.ms, duration: 1500.ms, color: Colors.white.withOpacity(0.4)),

          const SizedBox(height: 48),

          // Title
          Text(
            slide.title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
              fontWeight: FontWeight.w900,
              letterSpacing: 2,
              color: Colors.white,
            ),
          )
          .animate(key: ValueKey('title_$index'))
          .fadeIn(delay: 200.ms, duration: 400.ms)
          .slideY(begin: 0.3, end: 0, curve: Curves.easeOut),

          // Subtitle
          ShaderMask(
            shaderCallback: (bounds) => LinearGradient(
              colors: slide.gradientColors,
            ).createShader(bounds),
            child: Text(
              slide.subtitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w300,
                letterSpacing: 6,
                color: Colors.white,
              ),
            ),
          )
          .animate(key: ValueKey('subtitle_$index'))
          .fadeIn(delay: 350.ms, duration: 400.ms)
          .slideY(begin: 0.3, end: 0, curve: Curves.easeOut),

          const SizedBox(height: 32),

          // Description
          Text(
            slide.description,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: AppColors.textSecondary,
              height: 1.6,
            ),
          )
          .animate(key: ValueKey('desc_$index'))
          .fadeIn(delay: 500.ms, duration: 400.ms),
        ],
      ),
    );
  }
}

class OnboardingSlide {
  final IconData icon;
  final String title;
  final String subtitle;
  final String description;
  final List<Color> gradientColors;
  final Color orbColor;

  const OnboardingSlide({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.gradientColors,
    required this.orbColor,
  });
}
