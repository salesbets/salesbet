import 'package:flutter/material.dart';
import 'package:sales_bets/core/constants/app_constants.dart';
import 'package:sales_bets/core/theme/app_colors.dart';
import 'package:sales_bets/features/betting/presentation/widgets/payout_calculator.dart';

/// Custom widget for selecting a bet amount.
///
/// Combines a continuous slider (1-500) with preset amount buttons
/// (50, 100, 250, 500). Shows the current selected amount and
/// potential payout in real-time as the user adjusts.
class BetAmountSelector extends StatelessWidget {
  const BetAmountSelector({
    super.key,
    required this.amount,
    required this.maxAvailable,
    required this.onAmountChanged,
  });

  /// The currently selected amount.
  final int amount;

  /// The maximum amount the user can bet (wallet balance or max bet, whichever is lower).
  final int maxAvailable;

  /// Callback when the amount changes via slider or preset button.
  final ValueChanged<int> onAmountChanged;

  @override
  Widget build(BuildContext context) {
    final effectiveMax = maxAvailable.clamp(
      AppConstants.minBetAmount,
      AppConstants.maxBetAmount,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header with amount display
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Bet Amount',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.monetization_on,
                    size: 16,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '$amount',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  if (amount == AppConstants.maxBetAmount) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.secondary.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        'MAX',
                        style: TextStyle(
                          color: AppColors.secondary,
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Slider
        SliderTheme(
          data: SliderThemeData(
            activeTrackColor: AppColors.primary,
            inactiveTrackColor: AppColors.surfaceLight,
            thumbColor: AppColors.primary,
            overlayColor: AppColors.primary.withValues(alpha: 0.1),
            trackHeight: 6,
            thumbShape: const RoundSliderThumbShape(
              enabledThumbRadius: 10,
              elevation: 2,
            ),
            overlayShape: const RoundSliderOverlayShape(
              overlayRadius: 20,
            ),
          ),
          child: Slider(
            value: amount.toDouble(),
            min: AppConstants.minBetAmount.toDouble(),
            max: effectiveMax.toDouble(),
            divisions: effectiveMax - AppConstants.minBetAmount,
            onChanged: (value) => onAmountChanged(value.round()),
          ),
        ),

        // Min/Max labels
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${AppConstants.minBetAmount}',
                style: const TextStyle(
                  color: AppColors.textTertiary,
                  fontSize: 11,
                ),
              ),
              Text(
                '$effectiveMax',
                style: const TextStyle(
                  color: AppColors.textTertiary,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Preset buttons
        Row(
          children: AppConstants.quickBetAmounts.map((preset) {
            final isDisabled = preset > effectiveMax;
            final isSelected = amount == preset;

            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: GestureDetector(
                  onTap: isDisabled ? null : () => onAmountChanged(preset),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primary
                          : isDisabled
                              ? AppColors.surfaceLight
                                  .withValues(alpha: 0.5)
                              : AppColors.surfaceLight,
                      borderRadius: BorderRadius.circular(
                        AppConstants.buttonBorderRadius,
                      ),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.border,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '$preset',
                      style: TextStyle(
                        color: isSelected
                            ? AppColors.background
                            : isDisabled
                                ? AppColors.textDisabled
                                : AppColors.textPrimary,
                        fontSize: 14,
                        fontWeight:
                            isSelected ? FontWeight.w800 : FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 20),

        // Payout calculator
        PayoutCalculator(amount: amount),
      ],
    );
  }
}
