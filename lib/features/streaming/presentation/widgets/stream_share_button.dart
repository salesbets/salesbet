import 'package:flutter/material.dart';
import 'package:sales_bets/core/theme/app_colors.dart';
import 'package:share_plus/share_plus.dart';

/// A share icon button for live streams.
///
/// On tap, uses the share_plus package to invoke the platform's native
/// share sheet with the stream title and URL.
class StreamShareButton extends StatelessWidget {
  const StreamShareButton({
    super.key,
    required this.title,
    this.shareUrl,
    this.iconSize = 22,
    this.iconColor,
    this.showBackground = true,
  });

  /// The title of the stream to include in the share text.
  final String title;

  /// The URL to share. If null, only the title is shared.
  final String? shareUrl;

  /// Size of the share icon.
  final double iconSize;

  /// Color of the share icon. Defaults to white.
  final Color? iconColor;

  /// Whether to show a semi-transparent background behind the icon.
  final bool showBackground;

  @override
  Widget build(BuildContext context) {
    final effectiveColor = iconColor ?? Colors.white;

    return GestureDetector(
      onTap: () => _handleShare(context),
      child: showBackground
          ? Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.background.withValues(alpha: 0.6),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.share_rounded,
                size: iconSize,
                color: effectiveColor,
              ),
            )
          : Icon(
              Icons.share_rounded,
              size: iconSize,
              color: effectiveColor,
            ),
    );
  }

  Future<void> _handleShare(BuildContext context) async {
    final StringBuffer shareText = StringBuffer();
    shareText.write('Watch "$title" on Sales Bets!');

    if (shareUrl != null && shareUrl!.isNotEmpty) {
      shareText.write('\n\n$shareUrl');
    }

    final box = context.findRenderObject() as RenderBox?;
    final sharePositionOrigin = box != null
        ? box.localToGlobal(Offset.zero) & box.size
        : null;

    await Share.share(
      shareText.toString(),
      sharePositionOrigin: sharePositionOrigin,
    );
  }
}
