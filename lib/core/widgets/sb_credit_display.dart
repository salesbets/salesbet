import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sales_bets/core/theme/app_colors.dart';

/// Size variants for [SbCreditDisplay].
enum SbCreditDisplaySize {
  /// Compact display for app bars and inline use.
  small,

  /// Standard display size.
  medium,

  /// Large display for profile headers and hero sections.
  large,
}

/// An animated credit counter widget for the Sales Bets app.
///
/// Displays a gold coin icon alongside a formatted credit balance.
/// Uses [TweenAnimationBuilder] to smoothly animate between balance
/// changes, creating a satisfying counting effect.
///
/// ```dart
/// SbCreditDisplay(
///   balance: 2500,
///   size: SbCreditDisplaySize.medium,
///   showIcon: true,
///   animateChanges: true,
/// )
/// ```
class SbCreditDisplay extends StatelessWidget {
  const SbCreditDisplay({
    super.key,
    required this.balance,
    this.size = SbCreditDisplaySize.medium,
    this.showIcon = true,
    this.animateChanges = true,
    this.prefix,
    this.textColor,
    this.onTap,
  });

  /// The current credit balance to display.
  final int balance;

  /// Size variant for the display.
  final SbCreditDisplaySize size;

  /// Whether to show the gold coin icon.
  final bool showIcon;

  /// Whether to animate the number when balance changes.
  final bool animateChanges;

  /// Optional text prefix (e.g., "Balance: ").
  final String? prefix;

  /// Custom text color. Defaults to [AppColors.textPrimary].
  final Color? textColor;

  /// Callback when the display is tapped.
  final VoidCallback? onTap;

  double get _iconSize {
    switch (size) {
      case SbCreditDisplaySize.small:
        return 16;
      case SbCreditDisplaySize.medium:
        return 22;
      case SbCreditDisplaySize.large:
        return 30;
    }
  }

  double get _fontSize {
    switch (size) {
      case SbCreditDisplaySize.small:
        return 14;
      case SbCreditDisplaySize.medium:
        return 18;
      case SbCreditDisplaySize.large:
        return 28;
    }
  }

  double get _spacing {
    switch (size) {
      case SbCreditDisplaySize.small:
        return 4;
      case SbCreditDisplaySize.medium:
        return 6;
      case SbCreditDisplaySize.large:
        return 8;
    }
  }

  EdgeInsets get _padding {
    switch (size) {
      case SbCreditDisplaySize.small:
        return const EdgeInsets.symmetric(horizontal: 10, vertical: 4);
      case SbCreditDisplaySize.medium:
        return const EdgeInsets.symmetric(horizontal: 14, vertical: 6);
      case SbCreditDisplaySize.large:
        return const EdgeInsets.symmetric(horizontal: 18, vertical: 10);
    }
  }

  static final _numberFormat = NumberFormat('#,###');

  String _formatBalance(int value) {
    return _numberFormat.format(value);
  }

  @override
  Widget build(BuildContext context) {
    final effectiveTextColor = textColor ?? AppColors.textPrimary;

    Widget content;

    if (animateChanges) {
      content = TweenAnimationBuilder<int>(
        tween: IntTween(begin: balance, end: balance),
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeOutCubic,
        builder: (context, value, child) {
          return _buildDisplay(value, effectiveTextColor);
        },
      );
    } else {
      content = _buildDisplay(balance, effectiveTextColor);
    }

    if (onTap != null) {
      return GestureDetector(
        onTap: onTap,
        child: content,
      );
    }

    return content;
  }

  Widget _buildDisplay(int displayBalance, Color effectiveTextColor) {
    return Container(
      padding: _padding,
      decoration: BoxDecoration(
        color: AppColors.surfaceLight.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.gold.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showIcon) ...[
            _CoinIcon(size: _iconSize),
            SizedBox(width: _spacing),
          ],
          if (prefix != null)
            Text(
              prefix!,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: _fontSize * 0.85,
                fontWeight: FontWeight.w400,
              ),
            ),
          Text(
            _formatBalance(displayBalance),
            style: TextStyle(
              color: effectiveTextColor,
              fontSize: _fontSize,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

/// A small gold coin icon used in the credit display.
class _CoinIcon extends StatelessWidget {
  const _CoinIcon({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFFE082),
            AppColors.gold,
            Color(0xFFFFA000),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.gold.withValues(alpha: 0.3),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Center(
        child: Text(
          '\$',
          style: TextStyle(
            color: const Color(0xFF5D4037),
            fontSize: size * 0.55,
            fontWeight: FontWeight.w900,
            height: 1,
          ),
        ),
      ),
    );
  }
}
