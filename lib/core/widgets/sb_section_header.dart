import 'package:flutter/material.dart';
import 'package:sales_bets/core/theme/app_colors.dart';

/// A section header row for the Sales Bets app.
///
/// Displays a bold title on the left and an optional "See All >"
/// navigation link on the right. Used to introduce content sections
/// in list-based layouts.
///
/// ```dart
/// SbSectionHeader(
///   title: 'Trending Events',
///   onSeeAll: () => context.push('/events'),
/// )
/// ```
class SbSectionHeader extends StatelessWidget {
  const SbSectionHeader({
    super.key,
    required this.title,
    this.onSeeAll,
    this.seeAllLabel = 'See All',
    this.titleStyle,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    this.trailing,
  });

  /// The section title text.
  final String title;

  /// Callback when "See All" is tapped. Null hides the link.
  final VoidCallback? onSeeAll;

  /// Custom label for the see-all link. Defaults to "See All".
  final String seeAllLabel;

  /// Custom style for the title. Overrides the default.
  final TextStyle? titleStyle;

  /// Padding around the header row.
  final EdgeInsetsGeometry padding;

  /// Optional custom trailing widget (overrides "See All" link).
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Text(
              title,
              style: titleStyle ??
                  const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                  ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (trailing != null)
            trailing!
          else if (onSeeAll != null)
            GestureDetector(
              onTap: onSeeAll,
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      seeAllLabel,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 2),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.primary,
                      size: 20,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
