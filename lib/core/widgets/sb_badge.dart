import 'package:flutter/material.dart';
import 'package:sales_bets/core/theme/app_colors.dart';

/// A notification count badge overlay for the Sales Bets app.
///
/// Wraps a child widget and positions a small count badge at the
/// top-right corner. Automatically hides when count is 0 and
/// displays "9+" for counts greater than 9.
///
/// ```dart
/// SbBadge(
///   count: 3,
///   child: Icon(Icons.notifications),
/// )
/// ```
class SbBadge extends StatelessWidget {
  const SbBadge({
    super.key,
    required this.count,
    this.color,
    required this.child,
    this.showZero = false,
    this.maxCount = 9,
    this.offset,
  });

  /// The number to display in the badge.
  final int count;

  /// Badge background color. Defaults to [AppColors.error].
  final Color? color;

  /// The widget to overlay the badge on.
  final Widget child;

  /// Whether to show the badge when count is 0. Defaults to false.
  final bool showZero;

  /// Maximum count before showing "+". Defaults to 9 (shows "9+").
  final int maxCount;

  /// Custom offset for badge positioning.
  final Offset? offset;

  String get _displayText {
    if (count > maxCount) return '$maxCount+';
    return count.toString();
  }

  bool get _shouldShow => count > 0 || showZero;

  @override
  Widget build(BuildContext context) {
    if (!_shouldShow) return child;

    final badgeColor = color ?? AppColors.error;
    final isWide = count > maxCount;
    final effectiveOffset = offset ?? const Offset(-4, 4);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        Positioned(
          right: effectiveOffset.dx,
          top: effectiveOffset.dy,
          child: AnimatedScale(
            scale: _shouldShow ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 200),
            curve: Curves.elasticOut,
            child: Container(
              constraints: BoxConstraints(
                minWidth: isWide ? 22 : 18,
                minHeight: 18,
              ),
              padding: EdgeInsets.symmetric(
                horizontal: isWide ? 4 : 2,
              ),
              decoration: BoxDecoration(
                color: badgeColor,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.surface,
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: badgeColor.withValues(alpha: 0.4),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: Text(
                _displayText,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  height: 1,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
