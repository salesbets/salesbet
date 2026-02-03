import 'package:flutter/material.dart';

/// Convenience accessors on [BuildContext] that reduce boilerplate
/// throughout the widget tree.
extension ContextExtensions on BuildContext {
  // ── Theme ─────────────────────────────────────────────────────────────

  /// Shorthand for `Theme.of(context)`.
  ThemeData get theme => Theme.of(this);

  /// Shorthand for `Theme.of(context).colorScheme`.
  ColorScheme get colorScheme => Theme.of(this).colorScheme;

  /// Shorthand for `Theme.of(context).textTheme`.
  TextTheme get textTheme => Theme.of(this).textTheme;

  /// Whether the current theme is dark mode.
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;

  // ── Media query ───────────────────────────────────────────────────────

  /// Shorthand for `MediaQuery.of(context)`.
  MediaQueryData get mediaQuery => MediaQuery.of(this);

  /// Screen size from the closest [MediaQuery].
  Size get screenSize => MediaQuery.sizeOf(this);

  /// Screen width.
  double get screenWidth => MediaQuery.sizeOf(this).width;

  /// Screen height.
  double get screenHeight => MediaQuery.sizeOf(this).height;

  /// Safe-area padding (notches, status bar, navigation bar).
  EdgeInsets get padding => MediaQuery.paddingOf(this);

  /// Top safe-area inset (status bar height).
  double get topPadding => MediaQuery.paddingOf(this).top;

  /// Bottom safe-area inset (home indicator / nav bar).
  double get bottomPadding => MediaQuery.paddingOf(this).bottom;

  /// View insets (keyboard height, etc.).
  EdgeInsets get viewInsets => MediaQuery.viewInsetsOf(this);

  /// Whether the software keyboard is currently visible.
  bool get isKeyboardVisible => MediaQuery.viewInsetsOf(this).bottom > 0;

  /// Device pixel ratio.
  double get pixelRatio => MediaQuery.devicePixelRatioOf(this);

  /// Text scale factor set in system accessibility settings.
  TextScaler get textScaler => MediaQuery.textScalerOf(this);

  // ── Responsive helpers ────────────────────────────────────────────────

  /// `true` when the screen width is at least 600 logical pixels (tablet).
  bool get isTablet => screenWidth >= 600;

  /// `true` when the screen width is at least 1024 logical pixels (desktop).
  bool get isDesktop => screenWidth >= 1024;

  /// `true` for narrow phone screens (< 375 lp).
  bool get isSmallPhone => screenWidth < 375;

  // ── Navigation ────────────────────────────────────────────────────────

  /// Shorthand for `Navigator.of(context)`.
  NavigatorState get navigator => Navigator.of(this);

  /// Shorthand for `FocusScope.of(context).unfocus()`.
  void unfocus() => FocusScope.of(this).unfocus();

  // ── Snack bar ─────────────────────────────────────────────────────────

  /// Shows a [SnackBar] with the given [message].
  ScaffoldFeatureController<SnackBar, SnackBarClosedReason> showSnackBar(
    String message, {
    Duration duration = const Duration(seconds: 3),
    SnackBarAction? action,
  }) {
    ScaffoldMessenger.of(this).hideCurrentSnackBar();
    return ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: duration,
        action: action,
      ),
    );
  }

  /// Shows an error-styled [SnackBar].
  void showErrorSnackBar(String message) {
    ScaffoldMessenger.of(this).hideCurrentSnackBar();
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: colorScheme.error,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  /// Shows a success-styled [SnackBar].
  void showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(this).hideCurrentSnackBar();
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFF00E676),
        duration: const Duration(seconds: 3),
      ),
    );
  }
}
