import 'dart:async';

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:sales_bets/core/theme/app_colors.dart';

/// Full-screen overlay displayed when a user wins a bet.
///
/// Features:
/// - Confetti particle animation from the top of the screen
/// - "YOU WON!" text with scale-in animation
/// - Animated payout counter that counts up from 0
/// - Auto-dismisses after 4 seconds via [onDismiss] callback
class WinAnimationOverlay extends StatefulWidget {
  const WinAnimationOverlay({
    super.key,
    required this.payoutAmount,
    required this.onDismiss,
  });

  /// The payout amount to animate counting toward.
  final int payoutAmount;

  /// Callback invoked when the overlay should be dismissed
  /// (either after 4 seconds or on user tap).
  final VoidCallback onDismiss;

  @override
  State<WinAnimationOverlay> createState() => _WinAnimationOverlayState();
}

class _WinAnimationOverlayState extends State<WinAnimationOverlay>
    with SingleTickerProviderStateMixin {
  late final ConfettiController _confettiController;
  late final AnimationController _countController;
  Timer? _autoDismissTimer;

  @override
  void initState() {
    super.initState();

    _confettiController = ConfettiController(
      duration: const Duration(seconds: 3),
    )..play();

    _countController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..forward();

    // Auto-dismiss after 4 seconds.
    _autoDismissTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) {
        widget.onDismiss();
      }
    });
  }

  @override
  void dispose() {
    _autoDismissTimer?.cancel();
    _confettiController.dispose();
    _countController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onDismiss,
      child: Material(
        color: AppColors.background.withValues(alpha: 0.92),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Confetti
            Align(
              alignment: Alignment.topCenter,
              child: ConfettiWidget(
                confettiController: _confettiController,
                blastDirectionality: BlastDirectionality.explosive,
                shouldLoop: false,
                numberOfParticles: 30,
                maxBlastForce: 20,
                minBlastForce: 5,
                emissionFrequency: 0.08,
                gravity: 0.15,
                colors: const [
                  AppColors.gold,
                  AppColors.primary,
                  AppColors.secondary,
                  AppColors.accent,
                  AppColors.success,
                  Colors.white,
                ],
              ),
            ),

            // Content
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Trophy icon
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    gradient: AppColors.goldGradient,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.gold.withValues(alpha: 0.3),
                        blurRadius: 24,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.emoji_events,
                    size: 40,
                    color: AppColors.background,
                  ),
                )
                    .animate()
                    .scale(
                      begin: const Offset(0.0, 0.0),
                      end: const Offset(1.0, 1.0),
                      duration: 600.ms,
                      curve: Curves.elasticOut,
                    ),

                const SizedBox(height: 24),

                // YOU WON!
                const Text(
                  'YOU WON!',
                  style: TextStyle(
                    color: AppColors.gold,
                    fontSize: 36,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2,
                  ),
                )
                    .animate()
                    .fadeIn(delay: 200.ms, duration: 400.ms)
                    .scale(
                      begin: const Offset(0.5, 0.5),
                      end: const Offset(1.0, 1.0),
                      delay: 200.ms,
                      duration: 400.ms,
                      curve: Curves.easeOutBack,
                    ),

                const SizedBox(height: 16),

                // Animated payout counter
                AnimatedBuilder(
                  animation: _countController,
                  builder: (context, child) {
                    final currentValue =
                        (_countController.value * widget.payoutAmount).round();
                    return Column(
                      children: [
                        const Text(
                          'You earned',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.monetization_on,
                              size: 28,
                              color: AppColors.gold,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '$currentValue',
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 40,
                                fontWeight: FontWeight.w900,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                          ],
                        ),
                        const Text(
                          'credits',
                          style: TextStyle(
                            color: AppColors.textTertiary,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    );
                  },
                )
                    .animate()
                    .fadeIn(delay: 400.ms, duration: 400.ms),

                const SizedBox(height: 32),

                // Tap to dismiss hint
                const Text(
                  'Tap anywhere to continue',
                  style: TextStyle(
                    color: AppColors.textTertiary,
                    fontSize: 13,
                  ),
                )
                    .animate()
                    .fadeIn(delay: 1500.ms, duration: 600.ms),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
