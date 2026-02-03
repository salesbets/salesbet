import 'package:flutter/material.dart';
import 'package:sales_bets/core/theme/app_colors.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

/// A page-indicator wrapper around [SmoothPageIndicator].
///
/// Renders expanding dots using the primary brand colour against
/// the dark background. Designed for the onboarding flow.
class OnboardingDots extends StatelessWidget {
  const OnboardingDots({
    super.key,
    required this.controller,
    required this.count,
  });

  /// The [PageController] driving the [PageView].
  final PageController controller;

  /// Total number of onboarding pages.
  final int count;

  @override
  Widget build(BuildContext context) {
    return SmoothPageIndicator(
      controller: controller,
      count: count,
      effect: ExpandingDotsEffect(
        dotHeight: 8,
        dotWidth: 8,
        expansionFactor: 3,
        spacing: 8,
        activeDotColor: AppColors.primary,
        dotColor: AppColors.surfaceLight,
      ),
    );
  }
}
