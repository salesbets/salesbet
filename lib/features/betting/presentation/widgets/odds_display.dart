import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:sales_bets/core/theme/app_colors.dart';

/// Displays the betting odds for a participant with an animated indicator.
///
/// Shows the odds multiplier (e.g., "2.0x") with a colour-coded
/// background that fades in on first render. Higher odds use warmer
/// colours to convey greater risk/reward.
class OddsDisplay extends StatelessWidget {
  const OddsDisplay({
    super.key,
    required this.odds,
    this.large = false,
    this.animate = true,
  });

  /// The odds multiplier to display.
  final double odds;

  /// Whether to use a larger display format.
  final bool large;

  /// Whether to animate the appearance.
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final color = _colorForOdds(odds);

    Widget widget = Container(
      padding: EdgeInsets.symmetric(
        horizontal: large ? 14 : 10,
        vertical: large ? 8 : 4,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(large ? 12 : 8),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.trending_up,
            size: large ? 18 : 14,
            color: color,
          ),
          SizedBox(width: large ? 6 : 4),
          Text(
            '${odds.toStringAsFixed(1)}x',
            style: TextStyle(
              color: color,
              fontSize: large ? 18 : 14,
              fontWeight: FontWeight.w800,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );

    if (animate) {
      widget = widget
          .animate()
          .fadeIn(duration: 400.ms)
          .scale(
            begin: const Offset(0.8, 0.8),
            end: const Offset(1.0, 1.0),
            duration: 400.ms,
            curve: Curves.easeOutBack,
          );
    }

    return widget;
  }

  /// Returns a colour based on the odds value.
  ///
  /// Lower odds (safer bets) use cool colours.
  /// Higher odds (riskier bets) use warm colours.
  Color _colorForOdds(double odds) {
    if (odds <= 1.5) return AppColors.primary;
    if (odds <= 2.0) return AppColors.info;
    if (odds <= 3.0) return AppColors.accent;
    if (odds <= 5.0) return AppColors.secondary;
    return AppColors.gold;
  }
}
