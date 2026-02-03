import 'package:flutter/material.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:sales_bets/core/theme/app_colors.dart';

/// A circular progress ring showing achievement completion progress.
///
/// Displays a ring filled to [progress] (0.0 - 1.0) with an optional
/// fraction label in the center (e.g., "3/10").
class AchievementProgressRing extends StatelessWidget {
  const AchievementProgressRing({
    super.key,
    required this.progress,
    this.fractionText,
    this.radius = 24.0,
    this.lineWidth = 4.0,
    this.progressColor,
    this.backgroundColor,
    this.isUnlocked = false,
  });

  /// The progress value from 0.0 to 1.0.
  final double progress;

  /// Optional text to display in the center (e.g., "3/10").
  final String? fractionText;

  /// The radius of the circular indicator.
  final double radius;

  /// The width of the progress line.
  final double lineWidth;

  /// Custom color for the progress arc.
  final Color? progressColor;

  /// Custom color for the background arc.
  final Color? backgroundColor;

  /// Whether the achievement is unlocked (shows checkmark instead).
  final bool isUnlocked;

  @override
  Widget build(BuildContext context) {
    if (isUnlocked) {
      return Container(
        width: radius * 2,
        height: radius * 2,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.success.withValues(alpha: 0.15),
        ),
        child: Icon(
          Icons.check_rounded,
          color: AppColors.success,
          size: radius * 0.9,
        ),
      );
    }

    final effectiveProgressColor = progressColor ?? AppColors.primary;
    final effectiveBackgroundColor =
        backgroundColor ?? AppColors.border.withValues(alpha: 0.3);

    return CircularPercentIndicator(
      radius: radius,
      lineWidth: lineWidth,
      percent: progress.clamp(0.0, 1.0),
      progressColor: effectiveProgressColor,
      backgroundColor: effectiveBackgroundColor,
      circularStrokeCap: CircularStrokeCap.round,
      animation: true,
      animationDuration: 600,
      center: fractionText != null
          ? Text(
              fractionText!,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: radius * 0.4,
                fontWeight: FontWeight.w600,
                height: 1,
              ),
              textAlign: TextAlign.center,
            )
          : null,
    );
  }
}
