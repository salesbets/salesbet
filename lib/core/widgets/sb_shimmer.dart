import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:sales_bets/core/theme/app_colors.dart';

/// A shimmer loading placeholder for the Sales Bets app.
///
/// Displays a pulsing gradient animation used as a content placeholder
/// while data is being fetched. Uses dark theme colors to match the
/// app's visual style.
///
/// ```dart
/// SbShimmer(width: 200, height: 20, borderRadius: 8)
/// ```
class SbShimmer extends StatelessWidget {
  const SbShimmer({
    super.key,
    this.width,
    this.height,
    this.borderRadius = 8,
    this.shape = BoxShape.rectangle,
  });

  /// Width of the shimmer placeholder. Null uses available width.
  final double? width;

  /// Height of the shimmer placeholder. Null uses available height.
  final double? height;

  /// Corner radius of the placeholder rectangle. Defaults to 8.
  final double borderRadius;

  /// Shape of the shimmer placeholder.
  final BoxShape shape;

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.surface,
      highlightColor: AppColors.surfaceLight,
      period: const Duration(milliseconds: 1500),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius:
              shape == BoxShape.rectangle
                  ? BorderRadius.circular(borderRadius)
                  : null,
          shape: shape,
        ),
      ),
    );
  }
}

/// A collection of preset shimmer placeholders for common UI patterns.
class SbShimmerPresets {
  SbShimmerPresets._();

  /// A shimmer placeholder for a single line of text.
  static Widget textLine({
    double width = 120,
    double height = 14,
  }) {
    return SbShimmer(
      width: width,
      height: height,
      borderRadius: 4,
    );
  }

  /// A shimmer placeholder for a multi-line text block.
  static Widget textBlock({
    int lines = 3,
    double lineHeight = 14,
    double spacing = 8,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: List.generate(lines, (index) {
        final isLast = index == lines - 1;
        return Padding(
          padding: EdgeInsets.only(bottom: isLast ? 0 : spacing),
          child: SbShimmer(
            width: isLast ? 80 : double.infinity,
            height: lineHeight,
            borderRadius: 4,
          ),
        );
      }),
    );
  }

  /// A shimmer placeholder for a circular avatar.
  static Widget avatar({double size = 40}) {
    return SbShimmer(
      width: size,
      height: size,
      shape: BoxShape.circle,
    );
  }

  /// A shimmer placeholder for a card layout.
  static Widget card({
    double height = 120,
    double borderRadius = 16,
  }) {
    return SbShimmer(
      width: double.infinity,
      height: height,
      borderRadius: borderRadius,
    );
  }

  /// A shimmer placeholder for a list item with avatar and text.
  static Widget listItem() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          avatar(size: 48),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SbShimmer(
                  width: 140,
                  height: 14,
                  borderRadius: 4,
                ),
                const SizedBox(height: 8),
                SbShimmer(
                  width: 200,
                  height: 12,
                  borderRadius: 4,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// A shimmer placeholder for a list of items.
  static Widget list({int itemCount = 5}) {
    return Column(
      children: List.generate(itemCount, (_) => listItem()),
    );
  }
}
