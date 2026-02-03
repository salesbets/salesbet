import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sales_bets/core/theme/app_colors.dart';

/// A 2x2 grid of stat boxes used on the profile screen.
///
/// Each box shows a large value (24px bold, primary colour) and a
/// descriptive label (12px textSecondary).
///
/// ```dart
/// StatsGrid(
///   totalBets: 42,
///   totalWins: 28,
///   winRate: '66.7%',
///   credits: 3500,
/// )
/// ```
class StatsGrid extends StatelessWidget {
  const StatsGrid({
    super.key,
    required this.totalBets,
    required this.totalWins,
    required this.winRate,
    required this.credits,
  });

  /// Total number of bets placed.
  final int totalBets;

  /// Total number of bets won.
  final int totalWins;

  /// Win rate as a pre-formatted string (e.g. "65%").
  final String winRate;

  /// Credit balance (formatted with comma separators).
  final int credits;

  static final _numberFormat = NumberFormat('#,###');

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.6,
        children: [
          _StatBox(
            value: totalBets.toString(),
            label: 'Total Bets',
          ),
          _StatBox(
            value: totalWins.toString(),
            label: 'Wins',
          ),
          _StatBox(
            value: winRate,
            label: 'Win Rate',
          ),
          _StatBox(
            value: _numberFormat.format(credits),
            label: 'Credits',
          ),
        ],
      ),
    );
  }
}

/// A single stat box displaying a value and label inside a surface card.
class _StatBox extends StatelessWidget {
  const _StatBox({
    required this.value,
    required this.label,
  });

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.border,
          width: 1,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Large value
          Text(
            value,
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 24,
              fontWeight: FontWeight.w700,
              height: 1.2,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          // Label
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w500,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}
