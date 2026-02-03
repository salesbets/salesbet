import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:sales_bets/core/theme/app_colors.dart';

/// A circular avatar widget for the Sales Bets app.
///
/// Displays a user's profile image from a URL or falls back to
/// initials derived from the user's name. Optionally shows a green
/// online status indicator.
///
/// ```dart
/// SbAvatar(
///   imageUrl: user.photoUrl,
///   name: user.displayName,
///   size: 48,
///   showOnlineIndicator: user.isOnline,
/// )
/// ```
class SbAvatar extends StatelessWidget {
  const SbAvatar({
    super.key,
    this.imageUrl,
    required this.name,
    this.size = 40,
    this.showOnlineIndicator = false,
    this.borderColor,
    this.borderWidth = 0,
    this.backgroundColor,
    this.onTap,
  });

  /// URL of the user's profile image.
  final String? imageUrl;

  /// Full name used to generate initials for the fallback.
  final String name;

  /// Diameter of the avatar circle.
  final double size;

  /// Whether to show the green online indicator dot.
  final bool showOnlineIndicator;

  /// Optional border color around the avatar.
  final Color? borderColor;

  /// Width of the border ring.
  final double borderWidth;

  /// Background color for the initials fallback.
  final Color? backgroundColor;

  /// Callback when the avatar is tapped.
  final VoidCallback? onTap;

  /// Extracts initials from a name string (up to 2 characters).
  String get _initials {
    if (name.trim().isEmpty) return '?';
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length == 1) {
      return parts[0][0].toUpperCase();
    }
    return '${parts[0][0]}${parts[parts.length - 1][0]}'.toUpperCase();
  }

  /// Deterministic background color based on the name hash.
  Color get _fallbackColor {
    if (backgroundColor != null) return backgroundColor!;
    final colors = [
      AppColors.primary,
      AppColors.secondary,
      AppColors.accent,
      const Color(0xFF2196F3),
      const Color(0xFFE91E63),
      const Color(0xFF9C27B0),
      const Color(0xFF00BCD4),
      const Color(0xFF4CAF50),
    ];
    final index = name.hashCode.abs() % colors.length;
    return colors[index];
  }

  double get _fontSize => size * 0.38;

  double get _onlineIndicatorSize => size * 0.28;

  @override
  Widget build(BuildContext context) {
    final avatar = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: borderWidth > 0 && borderColor != null
            ? Border.all(color: borderColor!, width: borderWidth)
            : null,
      ),
      child: ClipOval(
        child: _hasValidUrl
            ? CachedNetworkImage(
                imageUrl: imageUrl!,
                width: size,
                height: size,
                fit: BoxFit.cover,
                placeholder: (context, url) => _buildInitials(),
                errorWidget: (context, url, error) => _buildInitials(),
              )
            : _buildInitials(),
      ),
    );

    final avatarWithIndicator = showOnlineIndicator
        ? Stack(
            clipBehavior: Clip.none,
            children: [
              avatar,
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  width: _onlineIndicatorSize,
                  height: _onlineIndicatorSize,
                  decoration: BoxDecoration(
                    color: AppColors.success,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.surface,
                      width: 2,
                    ),
                  ),
                ),
              ),
            ],
          )
        : avatar;

    if (onTap != null) {
      return GestureDetector(
        onTap: onTap,
        child: avatarWithIndicator,
      );
    }

    return avatarWithIndicator;
  }

  bool get _hasValidUrl =>
      imageUrl != null && imageUrl!.trim().isNotEmpty;

  Widget _buildInitials() {
    return Container(
      width: size,
      height: size,
      color: _fallbackColor.withValues(alpha: 0.3),
      alignment: Alignment.center,
      child: Text(
        _initials,
        style: TextStyle(
          color: AppColors.textPrimary,
          fontSize: _fontSize,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
