import 'package:flutter/material.dart';
import 'package:sales_bets/core/constants/app_constants.dart';
import 'package:sales_bets/core/theme/app_colors.dart';

/// Displays the potential payout for a given bet amount.
///
/// Shows "Potential Payout: {amount * 2} credits" styled with
/// a gold accent to emphasize the reward. The multiplier is
/// sourced from [AppConstants.payoutMultiplier].
class PayoutCalculator extends StatelessWidget {
  const PayoutCalculator({
    super.key,
    required this.amount,
    this.compact = false,
  });

  /// The wager amount in credits.
  final int amount;

  /// If true, uses a smaller, inline display format.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final payout = amount * AppConstants.payoutMultiplier;

    if (compact) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.monetization_on,
            size: 16,
            color: AppColors.gold,
          ),
          const SizedBox(width: 4),
          Text(
            '$payout credits',
            style: const TextStyle(
              color: AppColors.gold,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.gold.withValues(alpha: 0.1),
            AppColors.gold.withValues(alpha: 0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.gold.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.monetization_on,
            size: 22,
            color: AppColors.gold,
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Potential Payout',
                style: TextStyle(
                  color: AppColors.textTertiary,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '$payout credits',
                style: const TextStyle(
                  color: AppColors.gold,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
            ],
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.gold.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              '${AppConstants.payoutMultiplier}x',
              style: const TextStyle(
                color: AppColors.gold,
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
