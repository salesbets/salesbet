import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sales_bets/core/theme/app_colors.dart';
import 'package:sales_bets/core/theme/app_text_styles.dart';
import 'package:sales_bets/core/widgets/sb_button.dart';
import 'package:sales_bets/features/onboarding/presentation/providers/onboarding_provider.dart';
import 'package:sales_bets/features/onboarding/presentation/widgets/onboarding_dots.dart';
import 'package:sales_bets/features/onboarding/presentation/widgets/onboarding_page.dart';

/// Full 4-page onboarding screen shown to first-time users.
///
/// Pages:
/// 1. Welcome to Sales Bets
/// 2. Bet on Champions
/// 3. Win, Never Lose
/// 4. Let's Go! (with "Get Started" button)
///
/// Features smooth_page_indicator dots, a Skip button on pages 1-3,
/// and a Next / Get Started action button. On completion the
/// onboarding state is persisted and the user is routed to /home.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  late final PageController _pageController;

  static const int _totalPages = 4;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  // ── Navigation helpers ──────────────────────────────────────────────────

  void _onPageChanged(int page) {
    ref.read(onboardingPageProvider.notifier).state = page;
  }

  void _nextPage() {
    _pageController.nextPage(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  void _skip() {
    _pageController.animateToPage(
      _totalPages - 1,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  Future<void> _completeOnboarding() async {
    await ref.read(onboardingCompletedProvider.notifier).completeOnboarding();
    if (mounted) {
      context.go('/home');
    }
  }

  // ── Build ───────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final currentPage = ref.watch(onboardingPageProvider);
    final isLastPage = currentPage == _totalPages - 1;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // ── Skip button (pages 1-3 only) ──────────────────────────
            Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.only(top: 16, right: 16),
                child: AnimatedOpacity(
                  opacity: isLastPage ? 0.0 : 1.0,
                  duration: const Duration(milliseconds: 200),
                  child: IgnorePointer(
                    ignoring: isLastPage,
                    child: TextButton(
                      onPressed: _skip,
                      child: Text(
                        'Skip',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // ── Page content ──────────────────────────────────────────
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: _onPageChanged,
                children: const [
                  // Page 1
                  OnboardingPage(
                    icon: Icons.emoji_events,
                    title: 'Welcome to Sales Bets',
                    subtitle: 'The future of business competition',
                    iconColor: AppColors.gold,
                  ),

                  // Page 2
                  OnboardingPage(
                    icon: Icons.groups,
                    title: 'Bet on Champions',
                    subtitle:
                        'Back your favorite teams in business challenges',
                    iconColor: AppColors.primary,
                  ),

                  // Page 3
                  OnboardingPage(
                    icon: Icons.shield,
                    title: 'Win, Never Lose',
                    subtitle:
                        'Start with 1,000 credits. Win 2x. Credits always safe.',
                    iconColor: AppColors.accent,
                  ),

                  // Page 4
                  OnboardingPage(
                    icon: Icons.rocket_launch,
                    title: "Let's Go!",
                    subtitle:
                        'Your journey to the top starts now. Place your first bet and join the competition.',
                    iconColor: AppColors.secondary,
                  ),
                ],
              ),
            ),

            // ── Dots + action button ──────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
              child: Column(
                children: [
                  // Page indicator dots
                  OnboardingDots(
                    controller: _pageController,
                    count: _totalPages,
                  ),
                  const SizedBox(height: 32),

                  // Next / Get Started button
                  SbButton(
                    label: isLastPage ? 'Get Started' : 'Next',
                    fullWidth: true,
                    size: SbButtonSize.large,
                    icon: isLastPage ? Icons.arrow_forward_rounded : null,
                    onPressed: isLastPage ? _completeOnboarding : _nextPage,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
