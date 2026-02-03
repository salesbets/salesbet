import 'package:flutter/material.dart';
import 'package:sales_bets/core/theme/app_colors.dart';

/// Custom snackbar utility for the Sales Bets app.
///
/// Provides static methods for showing styled snackbars with colored
/// left borders, icons, and auto-dismiss behavior.
///
/// ```dart
/// SbSnackbar.success(context, 'Bet placed successfully!');
/// SbSnackbar.error(context, 'Insufficient credits.');
/// SbSnackbar.info(context, 'New event available.');
/// ```
class SbSnackbar {
  SbSnackbar._();

  /// Shows a success snackbar with a green accent.
  static void success(BuildContext context, String message) {
    _show(
      context,
      message: message,
      icon: Icons.check_circle_rounded,
      accentColor: AppColors.success,
    );
  }

  /// Shows an error snackbar with a red accent.
  static void error(BuildContext context, String message) {
    _show(
      context,
      message: message,
      icon: Icons.error_rounded,
      accentColor: AppColors.error,
    );
  }

  /// Shows an informational snackbar with a primary accent.
  static void info(BuildContext context, String message) {
    _show(
      context,
      message: message,
      icon: Icons.info_rounded,
      accentColor: AppColors.primary,
    );
  }

  /// Shows a warning snackbar with a gold accent.
  static void warning(BuildContext context, String message) {
    _show(
      context,
      message: message,
      icon: Icons.warning_rounded,
      accentColor: AppColors.gold,
    );
  }

  static void _show(
    BuildContext context, {
    required String message,
    required IconData icon,
    required Color accentColor,
    Duration duration = const Duration(seconds: 3),
  }) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: _SbSnackbarContent(
            message: message,
            icon: icon,
            accentColor: accentColor,
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
          behavior: SnackBarBehavior.floating,
          duration: duration,
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
  }
}

/// Internal content widget for the snackbar.
class _SbSnackbarContent extends StatelessWidget {
  const _SbSnackbarContent({
    required this.message,
    required this.icon,
    required this.accentColor,
  });

  final String message;
  final IconData icon;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.border,
          width: 0.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: IntrinsicHeight(
          child: Row(
            children: [
              // Colored left accent bar
              Container(
                width: 4,
                color: accentColor,
              ),
              const SizedBox(width: 12),
              // Icon
              Icon(
                icon,
                color: accentColor,
                size: 22,
              ),
              const SizedBox(width: 10),
              // Message text
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Text(
                    message,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      height: 1.3,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Dismiss button
              GestureDetector(
                onTap: () {
                  ScaffoldMessenger.of(context).hideCurrentSnackBar();
                },
                child: const Padding(
                  padding: EdgeInsets.all(8),
                  child: Icon(
                    Icons.close_rounded,
                    color: AppColors.textTertiary,
                    size: 18,
                  ),
                ),
              ),
              const SizedBox(width: 4),
            ],
          ),
        ),
      ),
    );
  }
}
