import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';
import 'package:sales_bets/core/constants/app_constants.dart';
import 'package:sales_bets/core/constants/asset_paths.dart';
import 'package:sales_bets/core/router/route_names.dart';
import 'package:sales_bets/core/theme/app_colors.dart';
import 'package:sales_bets/features/betting/presentation/providers/betting_provider.dart';
import 'package:sales_bets/features/betting/presentation/widgets/no_loss_indicator.dart';
import 'package:sales_bets/features/betting/presentation/widgets/win_animation_overlay.dart';

/// Result screen that watches a bet in real-time.
///
/// Displays different UI states:
/// - **Pending**: Loading animation with "Waiting for result..."
/// - **Won**: Confetti animation, "YOU WON!" text, payout counter,
///   and "Back to Home" button
/// - **Lost**: Empathetic message, no-loss assurance, and "Try Again" button
/// - **Cancelled**: Neutral message with refund info
class BetResultScreen extends ConsumerStatefulWidget {
  const BetResultScreen({
    super.key,
    required this.betId,
  });

  final String betId;

  @override
  ConsumerState<BetResultScreen> createState() => _BetResultScreenState();
}

class _BetResultScreenState extends ConsumerState<BetResultScreen> {
  bool _showWinOverlay = false;
  bool _hasTriggeredWinOverlay = false;

  @override
  Widget build(BuildContext context) {
    final betAsync = ref.watch(betDetailProvider(widget.betId));

    // Trigger win overlay once when bet transitions to won.
    ref.listen(betDetailProvider(widget.betId), (previous, next) {
      next.whenData((bet) {
        if (bet.isWon && !_hasTriggeredWinOverlay) {
          setState(() {
            _showWinOverlay = true;
            _hasTriggeredWinOverlay = true;
          });
        }
      });
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          SafeArea(
            child: betAsync.when(
              loading: () => _buildPendingState(),
              error: (error, stack) => _buildErrorState(),
              data: (bet) {
                if (bet.isPending) return _buildPendingState();
                if (bet.isWon) return _buildWonState(bet.payout ?? bet.potentialPayout);
                if (bet.isLost) return _buildLostState();
                if (bet.isCancelled) return _buildCancelledState();
                return _buildPendingState();
              },
            ),
          ),

          // Win animation overlay
          if (_showWinOverlay)
            betAsync.maybeWhen(
              data: (bet) => WinAnimationOverlay(
                payoutAmount: bet.payout ?? bet.potentialPayout,
                onDismiss: () {
                  setState(() => _showWinOverlay = false);
                },
              ),
              orElse: () => const SizedBox.shrink(),
            ),
        ],
      ),
    );
  }

  Widget _buildPendingState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 120,
              height: 120,
              child: Lottie.asset(
                AssetPaths.animLoading,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stack) {
                  return const CircularProgressIndicator(
                    color: AppColors.primary,
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Waiting for result...',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Your bet is in play. We\'ll update\nyou as soon as the event settles.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textTertiary,
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 32),
            const NoLossIndicator(compact: true),
            const SizedBox(height: 40),
            OutlinedButton(
              onPressed: () => context.goNamed(RouteNames.home),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.textSecondary,
                side: const BorderSide(color: AppColors.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                    AppConstants.buttonBorderRadius,
                  ),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 14,
                ),
              ),
              child: const Text(
                'Back to Home',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWonState(int payoutAmount) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Trophy
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                gradient: AppColors.goldGradient,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.gold.withValues(alpha: 0.3),
                    blurRadius: 20,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: const Icon(
                Icons.emoji_events,
                size: 40,
                color: AppColors.background,
              ),
            ),
            const SizedBox(height: 24),

            const Text(
              'YOU WON!',
              style: TextStyle(
                color: AppColors.gold,
                fontSize: 32,
                fontWeight: FontWeight.w900,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Congratulations on your win!',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 24),

            // Payout amount
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 16,
              ),
              decoration: BoxDecoration(
                color: AppColors.gold.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppColors.gold.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.monetization_on,
                    size: 28,
                    color: AppColors.gold,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    '+$payoutAmount credits',
                    style: const TextStyle(
                      color: AppColors.gold,
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),

            // Back to Home
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () => context.goNamed(RouteNames.home),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.background,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      AppConstants.buttonBorderRadius,
                    ),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'Back to Home',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLostState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icon
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppColors.textTertiary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.sentiment_neutral,
                size: 36,
                color: AppColors.textTertiary,
              ),
            ),
            const SizedBox(height: 24),

            const Text(
              'Better luck next time!',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Don\'t worry, your credits are always safe\nwith our no-loss guarantee.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textTertiary,
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 20),

            const NoLossIndicator(),
            const SizedBox(height: 40),

            // Try Again
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () => context.goNamed(RouteNames.events),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.background,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      AppConstants.buttonBorderRadius,
                    ),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'Try Again',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),

            TextButton(
              onPressed: () => context.goNamed(RouteNames.home),
              child: const Text(
                'Back to Home',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCancelledState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppColors.info.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.info_outline,
                size: 36,
                color: AppColors.info,
              ),
            ),
            const SizedBox(height: 24),

            const Text(
              'Bet Cancelled',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'This event was cancelled.\nYour credits have been refunded.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textTertiary,
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 40),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () => context.goNamed(RouteNames.home),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.background,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      AppConstants.buttonBorderRadius,
                    ),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'Back to Home',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: AppColors.error,
            ),
            const SizedBox(height: 16),
            const Text(
              'Something went wrong',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Could not load bet details.',
              style: TextStyle(
                color: AppColors.textTertiary,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () =>
                  ref.invalidate(betDetailProvider(widget.betId)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.background,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                    AppConstants.buttonBorderRadius,
                  ),
                ),
              ),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
