import 'package:flutter/material.dart';
import 'package:sales_bets/core/theme/app_colors.dart';
import 'package:sales_bets/core/widgets/sb_button.dart';

/// An error display widget for the Sales Bets app.
///
/// Shows an error icon, a descriptive message, and an optional retry button.
/// Commonly used as a fallback when data loading fails.
///
/// ```dart
/// SbErrorWidget(
///   message: 'Failed to load events.',
///   onRetry: () => ref.refresh(eventsProvider),
/// )
/// ```
class SbErrorWidget extends StatelessWidget {
  const SbErrorWidget({
    super.key,
    required this.message,
    this.onRetry,
    this.icon = Icons.error_outline_rounded,
    this.iconSize = 64,
    this.fullScreen = true,
  });

  /// The error message to display.
  final String message;

  /// Optional callback for a retry action.
  final VoidCallback? onRetry;

  /// Icon displayed above the message. Defaults to error outline.
  final IconData icon;

  /// Size of the error icon.
  final double iconSize;

  /// Whether to expand to fill available space.
  final bool fullScreen;

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: iconSize + 24,
            height: iconSize + 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.error.withValues(alpha: 0.1),
            ),
            child: Icon(
              icon,
              color: AppColors.error,
              size: iconSize,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            message,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 15,
              fontWeight: FontWeight.w400,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 24),
            SbButton(
              label: 'Retry',
              variant: SbButtonVariant.outlined,
              size: SbButtonSize.medium,
              icon: Icons.refresh_rounded,
              onPressed: onRetry,
            ),
          ],
        ],
      ),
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
