import 'package:flutter/material.dart';

/// A gradient background container for the Sales Bets app.
///
/// Wraps child content in a [ClipRRect] with a gradient decoration.
/// Useful for hero cards, promotional banners, and accent sections.
///
/// ```dart
/// SbGradientContainer(
///   gradient: LinearGradient(
///     colors: [AppColors.primary, AppColors.accent],
///   ),
///   borderRadius: 20,
///   padding: EdgeInsets.all(24),
///   child: Text('Featured Event'),
/// )
/// ```
class SbGradientContainer extends StatelessWidget {
  const SbGradientContainer({
    super.key,
    required this.gradient,
    required this.child,
    this.borderRadius = 16,
    this.padding,
    this.margin,
    this.width,
    this.height,
    this.border,
    this.boxShadow,
    this.alignment,
    this.onTap,
  });

  /// The gradient applied as the container background.
  final Gradient gradient;

  /// The content displayed inside the container.
  final Widget child;

  /// Corner radius for the rounded rectangle. Defaults to 16.
  final double borderRadius;

  /// Inner padding around the child.
  final EdgeInsetsGeometry? padding;

  /// Outer margin around the container.
  final EdgeInsetsGeometry? margin;

  /// Fixed width of the container.
  final double? width;

  /// Fixed height of the container.
  final double? height;

  /// Optional border around the container.
  final BoxBorder? border;

  /// Optional box shadows.
  final List<BoxShadow>? boxShadow;

  /// Alignment of the child within the container.
  final AlignmentGeometry? alignment;

  /// Callback when the container is tapped.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    Widget container = ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Container(
        width: width,
        height: height,
        margin: margin,
        padding: padding,
        alignment: alignment,
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(borderRadius),
          border: border,
          boxShadow: boxShadow,
        ),
        child: child,
      ),
    );

    if (onTap != null) {
      return GestureDetector(
        onTap: onTap,
        child: container,
      );
    }

    return container;
  }
}
