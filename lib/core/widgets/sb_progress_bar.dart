import 'package:flutter/material.dart';
import 'package:sales_bets/core/theme/app_colors.dart';

/// An animated horizontal progress bar for the Sales Bets app.
///
/// Displays a rounded progress indicator with optional label.
/// Smoothly animates between value changes using [AnimatedContainer].
///
/// ```dart
/// SbProgressBar(
///   progress: 0.75,
///   color: AppColors.primary,
///   label: '75%',
///   height: 10,
/// )
/// ```
class SbProgressBar extends StatelessWidget {
  const SbProgressBar({
    super.key,
    required this.progress,
    this.color,
    this.backgroundColor,
    this.label,
    this.height = 8,
    this.animate = true,
    this.animationDuration = const Duration(milliseconds: 600),
    this.borderRadius,
    this.gradient,
    this.showPercentage = false,
  });

  /// Progress value from 0.0 to 1.0.
  final double progress;

  /// Color of the filled portion. Defaults to [AppColors.primary].
  final Color? color;

  /// Background color of the unfilled portion.
  final Color? backgroundColor;

  /// Optional label displayed to the right of the bar.
  final String? label;

  /// Height of the progress bar. Defaults to 8.
  final double height;

  /// Whether to animate progress changes. Defaults to true.
  final bool animate;

  /// Duration of the animation.
  final Duration animationDuration;

  /// Custom border radius. Defaults to half of height for rounded ends.
  final double? borderRadius;

  /// Optional gradient for the filled portion (overrides [color]).
  final Gradient? gradient;

  /// Whether to show the percentage as the label.
  final bool showPercentage;

  double get _clampedProgress => progress.clamp(0.0, 1.0);

  double get _effectiveBorderRadius => borderRadius ?? (height / 2);

  String get _percentageLabel =>
      '${(_clampedProgress * 100).round()}%';

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? AppColors.primary;
    final effectiveBackgroundColor =
        backgroundColor ?? AppColors.border.withValues(alpha: 0.4);
    final displayLabel = label ?? (showPercentage ? _percentageLabel : null);

    return Row(
      children: [
        Expanded(
          child: Container(
            height: height,
            decoration: BoxDecoration(
              color: effectiveBackgroundColor,
              borderRadius: BorderRadius.circular(_effectiveBorderRadius),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final maxWidth = constraints.maxWidth;
                final fillWidth = maxWidth * _clampedProgress;

                Widget bar;
                if (animate) {
                  bar = AnimatedContainer(
                    duration: animationDuration,
                    curve: Curves.easeOutCubic,
                    width: fillWidth,
                    height: height,
                    decoration: BoxDecoration(
                      color: gradient == null ? effectiveColor : null,
                      gradient: gradient,
                      borderRadius:
                          BorderRadius.circular(_effectiveBorderRadius),
                      boxShadow: _clampedProgress > 0
                          ? [
                              BoxShadow(
                                color: effectiveColor.withValues(alpha: 0.3),
                                blurRadius: 4,
                                offset: const Offset(0, 1),
                              ),
                            ]
                          : null,
                    ),
                  );
                } else {
                  bar = Container(
                    width: fillWidth,
                    height: height,
                    decoration: BoxDecoration(
                      color: gradient == null ? effectiveColor : null,
                      gradient: gradient,
                      borderRadius:
                          BorderRadius.circular(_effectiveBorderRadius),
                    ),
                  );
                }

                return ClipRRect(
                  borderRadius:
                      BorderRadius.circular(_effectiveBorderRadius),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: bar,
                  ),
                );
              },
            ),
          ),
        ),
        if (displayLabel != null) ...[
          const SizedBox(width: 10),
          Text(
            displayLabel,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ],
    );
  }
}
