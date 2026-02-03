import 'package:flutter/material.dart';
import 'package:sales_bets/core/theme/app_colors.dart';

/// A full-screen centered loading indicator for the Sales Bets app.
///
/// Displays a circular progress spinner with the primary accent color
/// and an optional descriptive message below.
///
/// ```dart
/// SbLoading(message: 'Placing your bet...')
/// ```
class SbLoading extends StatelessWidget {
  const SbLoading({
    super.key,
    this.message,
    this.size = 40,
    this.strokeWidth = 3,
    this.color,
    this.fullScreen = true,
  });

  /// Optional message displayed below the spinner.
  final String? message;

  /// Diameter of the progress indicator.
  final double size;

  /// Stroke width of the progress indicator.
  final double strokeWidth;

  /// Custom color for the spinner. Defaults to [AppColors.primary].
  final Color? color;

  /// Whether to expand to fill available space.
  /// When false, renders inline without Expanded constraints.
  final bool fullScreen;

  @override
  Widget build(BuildContext context) {
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: size,
          height: size,
          child: CircularProgressIndicator(
            strokeWidth: strokeWidth,
            valueColor: AlwaysStoppedAnimation<Color>(
              color ?? AppColors.primary,
            ),
            backgroundColor: AppColors.border.withValues(alpha: 0.3),
          ),
        ),
        if (message != null) ...[
          const SizedBox(height: 20),
          Text(
            message!,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
              fontWeight: FontWeight.w400,
              letterSpacing: 0.1,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );

    if (fullScreen) {
      return Container(
        color: AppColors.background,
        child: Center(child: content),
      );
    }

    return Center(child: content);
  }
}
