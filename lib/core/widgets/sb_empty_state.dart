import 'package:flutter/material.dart';
import 'package:sales_bets/core/theme/app_colors.dart';
import 'package:sales_bets/core/widgets/sb_button.dart';

/// An empty content placeholder for the Sales Bets app.
///
/// Used when a list or section has no data to display.
/// Shows a large icon, title, optional subtitle, and optional CTA button.
///
/// ```dart
/// SbEmptyState(
///   icon: Icons.emoji_events_outlined,
///   title: 'No Events Yet',
///   subtitle: 'Check back soon for upcoming sales challenges.',
///   actionLabel: 'Browse Teams',
///   onAction: () => context.go('/teams'),
/// )
/// ```
class SbEmptyState extends StatelessWidget {
  const SbEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
    this.iconSize = 72,
    this.fullScreen = true,
  });

  /// Large icon displayed at the top.
  final IconData icon;

  /// Main heading text.
  final String title;

  /// Optional descriptive text below the title.
  final String? subtitle;

  /// Label for the optional call-to-action button.
  final String? actionLabel;

  /// Callback for the CTA button.
  final VoidCallback? onAction;

  /// Size of the icon.
  final double iconSize;

  /// Whether to expand to fill available space.
  final bool fullScreen;

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: iconSize + 32,
            height: iconSize + 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.surfaceLight.withValues(alpha: 0.6),
            ),
            child: Icon(
              icon,
              color: AppColors.textTertiary,
              size: iconSize,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            title,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.2,
            ),
            textAlign: TextAlign.center,
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 8),
            Text(
              subtitle!,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
                fontWeight: FontWeight.w400,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 28),
            SbButton(
              label: actionLabel!,
              variant: SbButtonVariant.primary,
              size: SbButtonSize.medium,
              onPressed: onAction,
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
