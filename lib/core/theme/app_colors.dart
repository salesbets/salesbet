import 'package:flutter/material.dart';

/// Sales Bets colour palette.
///
/// Dark theme is the primary visual identity; light theme is provided as an
/// accessibility alternative. Every colour used in the app should come from
/// this class so that a full rebrand requires changing only one file.
class AppColors {
  AppColors._();

  // ═══════════════════════════════════════════════════════════════════════
  //  DARK THEME  (primary)
  // ═══════════════════════════════════════════════════════════════════════

  // ── Backgrounds & Surfaces ────────────────────────────────────────────
  static const Color background = Color(0xFF0D0D1A);
  static const Color surface = Color(0xFF1A1A2E);
  static const Color surfaceLight = Color(0xFF252542);
  static const Color surfaceVariant = Color(0xFF1F1F38);
  static const Color border = Color(0xFF2D2D4A);
  static const Color divider = Color(0xFF2D2D4A);
  static const Color shimmerBase = Color(0xFF1A1A2E);
  static const Color shimmerHighlight = Color(0xFF252542);

  // ── Brand ─────────────────────────────────────────────────────────────
  static const Color primary = Color(0xFF00D4AA);
  static const Color primaryDark = Color(0xFF00A888);
  static const Color primaryLight = Color(0xFF33DDBB);
  static const Color secondary = Color(0xFFFF6B35);
  static const Color secondaryDark = Color(0xFFCC5529);
  static const Color secondaryLight = Color(0xFFFF8A5C);
  static const Color accent = Color(0xFF7C4DFF);
  static const Color accentDark = Color(0xFF5E35CC);
  static const Color accentLight = Color(0xFF9E7BFF);

  // ── Semantic ──────────────────────────────────────────────────────────
  static const Color success = Color(0xFF00E676);
  static const Color successDark = Color(0xFF00B85C);
  static const Color error = Color(0xFFFF5252);
  static const Color errorDark = Color(0xFFCC4141);
  static const Color warning = Color(0xFFFFD740);
  static const Color warningDark = Color(0xFFCCAC33);
  static const Color info = Color(0xFF448AFF);
  static const Color infoDark = Color(0xFF336ECC);

  // ── Text ──────────────────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB0B0CC);
  static const Color textTertiary = Color(0xFF6E6E8A);
  static const Color textDisabled = Color(0xFF4A4A64);

  // ── Special ───────────────────────────────────────────────────────────
  static const Color gold = Color(0xFFFFD700);
  static const Color silver = Color(0xFFC0C0C0);
  static const Color bronze = Color(0xFFCD7F32);
  static const Color live = Color(0xFFFF3B3B);
  static const Color online = Color(0xFF00E676);
  static const Color offline = Color(0xFF6E6E8A);

  // ── Gradients ─────────────────────────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, Color(0xFF00B4D8)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient secondaryGradient = LinearGradient(
    colors: [secondary, Color(0xFFFF8A5C)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient accentGradient = LinearGradient(
    colors: [accent, Color(0xFFB388FF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [surface, surfaceLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient goldGradient = LinearGradient(
    colors: [Color(0xFFFFD700), Color(0xFFFFA000)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ═══════════════════════════════════════════════════════════════════════
  //  LIGHT THEME
  // ═══════════════════════════════════════════════════════════════════════

  static const Color lightBackground = Color(0xFFF5F5FA);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceLight = Color(0xFFF0F0F8);
  static const Color lightSurfaceVariant = Color(0xFFE8E8F0);
  static const Color lightBorder = Color(0xFFD0D0E0);
  static const Color lightDivider = Color(0xFFE0E0EA);
  static const Color lightShimmerBase = Color(0xFFE8E8F0);
  static const Color lightShimmerHighlight = Color(0xFFF5F5FA);

  static const Color lightPrimary = Color(0xFF00B894);
  static const Color lightSecondary = Color(0xFFE05520);
  static const Color lightAccent = Color(0xFF6C3FE0);

  static const Color lightSuccess = Color(0xFF00C853);
  static const Color lightError = Color(0xFFD32F2F);
  static const Color lightWarning = Color(0xFFFFC107);
  static const Color lightInfo = Color(0xFF1976D2);

  static const Color lightTextPrimary = Color(0xFF1A1A2E);
  static const Color lightTextSecondary = Color(0xFF5A5A7A);
  static const Color lightTextTertiary = Color(0xFF9090AA);
  static const Color lightTextDisabled = Color(0xFFBBBBCC);

  // ── Helpers ───────────────────────────────────────────────────────────

  /// Returns the colour with the given [opacity] applied, clamped 0-1.
  static Color withValues(Color color, double opacity) =>
      color.withValues(alpha: opacity.clamp(0.0, 1.0));

  /// Returns a shimmer gradient suitable for the current brightness.
  static LinearGradient shimmerGradient({required bool isDark}) {
    final base = isDark ? shimmerBase : lightShimmerBase;
    final highlight = isDark ? shimmerHighlight : lightShimmerHighlight;
    return LinearGradient(
      colors: [base, highlight, base],
      stops: const [0.0, 0.5, 1.0],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
  }
}
