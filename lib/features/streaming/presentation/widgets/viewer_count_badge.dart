import 'package:flutter/material.dart';
import 'package:sales_bets/core/theme/app_colors.dart';

/// A compact badge showing the eye icon and current viewer count.
///
/// Uses a semi-transparent dark background for overlay readability
/// on both light and dark video content.
class ViewerCountBadge extends StatelessWidget {
  const ViewerCountBadge({
    super.key,
    required this.count,
    this.textColor = Colors.white,
  });

  /// The number of viewers to display.
  final int count;

  /// Text and icon color. Defaults to white for video overlay usage.
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.background.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.visibility_rounded,
            size: 14,
            color: textColor,
          ),
          const SizedBox(width: 4),
          Text(
            _formatCount(count),
            style: TextStyle(
              color: textColor,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  /// Formats the viewer count with abbreviations for large numbers.
  String _formatCount(int count) {
    if (count >= 1000000) {
      return '${(count / 1000000).toStringAsFixed(1)}M';
    } else if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}K';
    }
    return '$count';
  }
}
