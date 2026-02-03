import 'package:flutter/material.dart';
import 'package:sales_bets/core/theme/app_colors.dart';

/// A base card widget for the Sales Bets app.
///
/// Provides a consistent dark-themed container with rounded corners,
/// subtle borders, optional gradient overlay, and tap support.
///
/// ```dart
/// SbCard(
///   onTap: () => navigateToDetail(),
///   gradient: LinearGradient(colors: [color1, color2]),
///   child: Text('Card content'),
/// )
/// ```
class SbCard extends StatelessWidget {
  const SbCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.onTap,
    this.gradient,
    this.borderColor,
    this.borderRadius = 16,
    this.backgroundColor,
    this.elevation = 0,
    this.clipBehavior = Clip.antiAlias,
  });

  /// The content of the card.
  final Widget child;

  /// Inner padding for the card content.
  final EdgeInsetsGeometry padding;

  /// Outer margin around the card.
  final EdgeInsetsGeometry? margin;

  /// Callback when the card is tapped.
  final VoidCallback? onTap;

  /// Optional gradient overlay applied to the card background.
  final Gradient? gradient;

  /// Custom border color. Defaults to [AppColors.border].
  final Color? borderColor;

  /// Corner radius of the card. Defaults to 16.
  final double borderRadius;

  /// Background color. Defaults to [AppColors.surface].
  final Color? backgroundColor;

  /// Elevation shadow depth.
  final double elevation;

  /// How to clip the card content.
  final Clip clipBehavior;

  @override
  Widget build(BuildContext context) {
    final effectiveBorderColor = borderColor ?? AppColors.border;
    final effectiveBackgroundColor = backgroundColor ?? AppColors.surface;

    Widget cardContent = Padding(
      padding: padding,
      child: child,
    );

    if (gradient != null) {
      cardContent = DecoratedBox(
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        child: cardContent,
      );
    }

    final card = AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: margin,
      decoration: BoxDecoration(
        color: gradient == null ? effectiveBackgroundColor : null,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: effectiveBorderColor,
          width: 1,
        ),
        boxShadow: elevation > 0
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2 * elevation),
                  blurRadius: 4 * elevation,
                  offset: Offset(0, 2 * elevation),
                ),
              ]
            : null,
      ),
      clipBehavior: clipBehavior,
      child: cardContent,
    );

    if (onTap != null) {
      return Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(borderRadius),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(borderRadius),
          splashColor: AppColors.primary.withValues(alpha: 0.08),
          highlightColor: AppColors.primary.withValues(alpha: 0.04),
          child: card,
        ),
      );
    }

    return card;
  }
}
