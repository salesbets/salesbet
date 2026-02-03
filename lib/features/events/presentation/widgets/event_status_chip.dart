import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:sales_bets/core/theme/app_colors.dart';

/// A chip widget that displays the current status of an event.
///
/// Visual treatment varies by status:
/// - **Live**: Red background with a pulsing animation to draw attention.
/// - **Upcoming**: Primary teal colour, static.
/// - **Completed**: Green with a checkmark icon.
/// - **Cancelled**: Grey with muted styling.
class EventStatusChip extends StatelessWidget {
  const EventStatusChip({
    super.key,
    required this.status,
    this.compact = false,
  });

  /// The event status string: 'live', 'upcoming', 'completed', 'cancelled'.
  final String status;

  /// If true, uses a smaller font and less padding.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final config = _chipConfig;

    Widget chip = Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 12,
        vertical: compact ? 2 : 4,
      ),
      decoration: BoxDecoration(
        color: config.backgroundColor,
        borderRadius: BorderRadius.circular(compact ? 8 : 12),
        border: Border.all(
          color: config.borderColor,
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (config.icon != null) ...[
            Icon(
              config.icon,
              size: compact ? 10 : 12,
              color: config.textColor,
            ),
            SizedBox(width: compact ? 2 : 4),
          ],
          Text(
            config.label,
            style: TextStyle(
              color: config.textColor,
              fontSize: compact ? 10 : 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );

    // Apply pulsing animation for live events.
    if (status == 'live') {
      chip = chip
          .animate(
            onPlay: (controller) => controller.repeat(reverse: true),
          )
          .fadeIn(duration: 600.ms)
          .then()
          .custom(
            duration: 1200.ms,
            builder: (context, value, child) {
              return Opacity(
                opacity: 0.7 + (0.3 * value),
                child: child,
              );
            },
          );
    }

    return chip;
  }

  _ChipConfig get _chipConfig {
    switch (status) {
      case 'live':
        return _ChipConfig(
          label: 'LIVE',
          backgroundColor: AppColors.live.withValues(alpha: 0.2),
          borderColor: AppColors.live.withValues(alpha: 0.5),
          textColor: AppColors.live,
          icon: Icons.circle,
        );
      case 'upcoming':
        return _ChipConfig(
          label: 'UPCOMING',
          backgroundColor: AppColors.primary.withValues(alpha: 0.15),
          borderColor: AppColors.primary.withValues(alpha: 0.4),
          textColor: AppColors.primary,
          icon: Icons.schedule,
        );
      case 'completed':
        return _ChipConfig(
          label: 'COMPLETED',
          backgroundColor: AppColors.success.withValues(alpha: 0.15),
          borderColor: AppColors.success.withValues(alpha: 0.4),
          textColor: AppColors.success,
          icon: Icons.check_circle,
        );
      case 'cancelled':
        return _ChipConfig(
          label: 'CANCELLED',
          backgroundColor: AppColors.textTertiary.withValues(alpha: 0.15),
          borderColor: AppColors.textTertiary.withValues(alpha: 0.3),
          textColor: AppColors.textTertiary,
          icon: Icons.cancel,
        );
      default:
        return _ChipConfig(
          label: status.toUpperCase(),
          backgroundColor: AppColors.surface,
          borderColor: AppColors.border,
          textColor: AppColors.textSecondary,
          icon: null,
        );
    }
  }
}

class _ChipConfig {
  const _ChipConfig({
    required this.label,
    required this.backgroundColor,
    required this.borderColor,
    required this.textColor,
    required this.icon,
  });

  final String label;
  final Color backgroundColor;
  final Color borderColor;
  final Color textColor;
  final IconData? icon;
}
