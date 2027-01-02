import 'package:flutter/material.dart';
import 'package:webapp/core/services/preferences_service.dart';
import 'package:webapp/core/widgets/loading_button.dart';
import 'package:webapp/core/widgets/responsive_center.dart';

/// Three-page onboarding carousel shown only on first install.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.onComplete});

  final VoidCallback onComplete;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  bool _isSaving = false;

  static const _pages = [
    _OnboardingPageData(
      icon: Icons.auto_awesome_rounded,
      title: 'Build Stunning Sites',
      subtitle:
          'Design beautiful portfolio, e-commerce, and web experiences with our intuitive configurator.',
      gradient: [Color(0xFF6366F1), Color(0xFF8B5CF6), Color(0xFFA855F7)],
      accent: Color(0xFF818CF8),
    ),
    _OnboardingPageData(
      icon: Icons.devices_rounded,
      title: 'Web & Mobile Ready',
      subtitle:
          'Your creations look pixel-perfect on every screen — from desktop browsers to mobile devices.',
      gradient: [Color(0xFF0EA5E9), Color(0xFF3B82F6), Color(0xFF6366F1)],
      accent: Color(0xFF38BDF8),
    ),
    _OnboardingPageData(
      icon: Icons.rocket_launch_rounded,
      title: 'Launch in Minutes',
      subtitle:
          'Pick a template, customize your layout, and export your site — no coding required.',
      gradient: [Color(0xFF10B981), Color(0xFF14B8A6), Color(0xFF0EA5E9)],
      accent: Color(0xFF34D399),
    ),
  ];

  Future<void> _completeOnboarding() async {
    setState(() => _isSaving = true);
    await PreferencesService.completeOnboarding();
    if (!mounted) return;
    setState(() => _isSaving = false);
    widget.onComplete();
  }

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutCubic,
      );
    } else {
      _completeOnboarding();
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLastPage = _currentPage == _pages.length - 1;
    final pageGradient = _pages[_currentPage].gradient;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFF8FAFF), Color(0xFFEEF2FF), Color(0xFFF1F5F9)],
                stops: [0.0, 0.45, 1.0],
              ),
            ),
          ),
          _GlowBlob(
            color: pageGradient.first.withValues(alpha: 0.28),
            size: 280,
            top: -90,
            right: -70,
          ),
          _GlowBlob(
            color: pageGradient.last.withValues(alpha: 0.22),
            size: 240,
            bottom: 80,
            left: -80,
          ),
          SafeArea(
            child: ResponsiveCenter(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 4, 12, 0),
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: _isSaving ? null : _completeOnboarding,
                        style: TextButton.styleFrom(
                          foregroundColor: const Color(0xFF64748B),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        ),
                        child: const Text(
                          'Skip',
                          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: _pages.length,
                      onPageChanged: (index) => setState(() => _currentPage = index),
                      itemBuilder: (context, index) {
                        return _OnboardingPage(
                          data: _pages[index],
                          isActive: index == _currentPage,
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_pages.length, (index) {
                      final active = _currentPage == index;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 280),
                        curve: Curves.easeOutCubic,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: active ? 32 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(99),
                          gradient: active
                              ? LinearGradient(colors: pageGradient)
                              : null,
                          color: active ? null : const Color(0xFFCBD5E1).withValues(alpha: 0.9),
                          boxShadow: active
                              ? [
                                  BoxShadow(
                                    color: pageGradient.first.withValues(alpha: 0.35),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ]
                              : null,
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 28),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        gradient: LinearGradient(
                          colors: [pageGradient.first, pageGradient.length > 1 ? pageGradient[1] : pageGradient.last],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: pageGradient.first.withValues(alpha: 0.4),
                            blurRadius: 18,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: LoadingButton(
                        label: isLastPage ? 'Get Started' : 'Continue',
                        isLoading: _isSaving,
                        onPressed: _nextPage,
                        backgroundColor: Colors.transparent,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GlowBlob extends StatelessWidget {
  const _GlowBlob({
    required this.color,
    required this.size,
    this.top,
    this.bottom,
    this.left,
    this.right,
  });

  final Color color;
  final double size;
  final double? top;
  final double? bottom;
  final double? left;
  final double? right;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: top,
      bottom: bottom,
      left: left,
      right: right,
      child: IgnorePointer(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [color, color.withValues(alpha: 0)],
            ),
          ),
        ),
      ),
    );
  }
}

class _OnboardingPageData {
  const _OnboardingPageData({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.gradient,
    required this.accent,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final List<Color> gradient;
  final Color accent;
}

class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage({
    required this.data,
    required this.isActive,
  });

  final _OnboardingPageData data;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.92, end: isActive ? 1 : 0.92),
            duration: const Duration(milliseconds: 450),
            curve: Curves.easeOutCubic,
            builder: (context, scale, child) => Transform.scale(scale: scale, child: child),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        data.accent.withValues(alpha: 0.2),
                        data.accent.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
                Container(
                  width: 152,
                  height: 152,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(40),
                    gradient: LinearGradient(
                      colors: data.gradient,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: data.gradient.first.withValues(alpha: 0.45),
                        blurRadius: 36,
                        offset: const Offset(0, 16),
                      ),
                      BoxShadow(
                        color: data.gradient.last.withValues(alpha: 0.2),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Positioned(
                        top: 22,
                        right: 26,
                        child: Icon(
                          Icons.blur_on_rounded,
                          size: 22,
                          color: Colors.white.withValues(alpha: 0.35),
                        ),
                      ),
                      Icon(data.icon, size: 68, color: Colors.white.withValues(alpha: 0.98)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 52),
          Text(
            data.title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                  height: 1.15,
                  color: const Color(0xFF0F172A),
                ),
          ),
          const SizedBox(height: 18),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 340),
            child: Text(
              data.subtitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: const Color(0xFF64748B),
                    height: 1.55,
                    fontSize: 16,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}