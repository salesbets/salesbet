import 'package:flutter/material.dart';
import 'package:sales_bets/core/theme/app_colors.dart';

/// Visual variant for [SbButton].
enum SbButtonVariant {
  /// Filled button with primary color background.
  primary,

  /// Filled button with secondary (orange) color background.
  secondary,

  /// Transparent button with a colored border.
  outlined,

  /// Text-only button with no background or border.
  text,
}

/// Size configuration for [SbButton].
enum SbButtonSize {
  /// Height 36, fontSize 13, horizontal padding 16.
  small,

  /// Height 48, fontSize 15, horizontal padding 24.
  medium,

  /// Height 56, fontSize 17, horizontal padding 32.
  large,
}

/// A multi-variant button widget for the Sales Bets app.
///
/// Supports primary, secondary, outlined, and text variants with three
/// size options. Handles loading states, optional icons, and full-width mode.
///
/// ```dart
/// SbButton(
///   label: 'Place Bet',
///   variant: SbButtonVariant.primary,
///   onPressed: () => placeBet(),
///   icon: Icons.casino,
///   isLoading: isSubmitting,
/// )
/// ```
class SbButton extends StatelessWidget {
  const SbButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = SbButtonVariant.primary,
    this.isLoading = false,
    this.icon,
    this.fullWidth = false,
    this.size = SbButtonSize.medium,
  });

  /// Button label text.
  final String label;

  /// Callback when pressed. Null disables the button.
  final VoidCallback? onPressed;

  /// Visual variant of the button.
  final SbButtonVariant variant;

  /// Whether the button is in a loading state.
  final bool isLoading;

  /// Optional leading icon.
  final IconData? icon;

  /// Whether the button stretches to full width.
  final bool fullWidth;

  /// Size of the button.
  final SbButtonSize size;

  double get _height {
    switch (size) {
      case SbButtonSize.small:
        return 36;
      case SbButtonSize.medium:
        return 48;
      case SbButtonSize.large:
        return 56;
    }
  }

  double get _fontSize {
    switch (size) {
      case SbButtonSize.small:
        return 13;
      case SbButtonSize.medium:
        return 15;
      case SbButtonSize.large:
        return 17;
    }
  }

  double get _horizontalPadding {
    switch (size) {
      case SbButtonSize.small:
        return 16;
      case SbButtonSize.medium:
        return 24;
      case SbButtonSize.large:
        return 32;
    }
  }

  double get _iconSize {
    switch (size) {
      case SbButtonSize.small:
        return 16;
      case SbButtonSize.medium:
        return 20;
      case SbButtonSize.large:
        return 22;
    }
  }

  double get _loaderSize {
    switch (size) {
      case SbButtonSize.small:
        return 14;
      case SbButtonSize.medium:
        return 18;
      case SbButtonSize.large:
        return 22;
    }
  }

  Color get _backgroundColor {
    switch (variant) {
      case SbButtonVariant.primary:
        return AppColors.primary;
      case SbButtonVariant.secondary:
        return AppColors.secondary;
      case SbButtonVariant.outlined:
      case SbButtonVariant.text:
        return Colors.transparent;
    }
  }

  Color get _foregroundColor {
    switch (variant) {
      case SbButtonVariant.primary:
        return AppColors.background;
      case SbButtonVariant.secondary:
        return Colors.white;
      case SbButtonVariant.outlined:
        return AppColors.primary;
      case SbButtonVariant.text:
        return AppColors.primary;
    }
  }

  Color? get _borderColor {
    switch (variant) {
      case SbButtonVariant.outlined:
        return AppColors.primary;
      default:
        return null;
    }
  }

  bool get _isEnabled => onPressed != null && !isLoading;

  @override
  Widget build(BuildContext context) {
    final buttonChild = AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      child: isLoading
          ? SizedBox(
              key: const ValueKey('loading'),
              width: _loaderSize,
              height: _loaderSize,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(_foregroundColor),
              ),
            )
          : Row(
              key: const ValueKey('content'),
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(
                    icon,
                    size: _iconSize,
                    color: _foregroundColor,
                  ),
                  const SizedBox(width: 8),
                ],
                Text(
                  label,
                  style: TextStyle(
                    color: _foregroundColor,
                    fontSize: _fontSize,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.2,
                  ),
                ),
              ],
            ),
    );

    final button = AnimatedOpacity(
      duration: const Duration(milliseconds: 150),
      opacity: _isEnabled ? 1.0 : 0.5,
      child: Material(
        color: _backgroundColor,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: _isEnabled ? onPressed : null,
          borderRadius: BorderRadius.circular(12),
          splashColor: _foregroundColor.withValues(alpha: 0.1),
          highlightColor: _foregroundColor.withValues(alpha: 0.05),
          child: Container(
            height: _height,
            padding: EdgeInsets.symmetric(horizontal: _horizontalPadding),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: _borderColor != null
                  ? Border.all(color: _borderColor!, width: 1.5)
                  : null,
            ),
            alignment: Alignment.center,
            child: buttonChild,
          ),
        ),
      ),
    );

    if (fullWidth) {
      return SizedBox(width: double.infinity, child: button);
    }

    return button;
  }
}
