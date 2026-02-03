/// Application-wide constants for Sales Bets.
///
/// Centralizes magic numbers and configuration values
/// so they can be tuned from a single location.
class AppConstants {
  AppConstants._();

  // ── Branding ──────────────────────────────────────────────────────────
  static const String appName = 'Sales Bets';
  static const String appTagline = 'Bet on your team. Win big. Never lose.';
  static const String appVersion = '1.0.0';
  static const String supportEmail = 'support@salesbets.app';
  static const String privacyPolicyUrl = 'https://salesbets.app/privacy';
  static const String termsOfServiceUrl = 'https://salesbets.app/terms';

  // ── Credits & Betting ─────────────────────────────────────────────────
  static const int initialCredits = 1000;
  static const int minBetAmount = 1;
  static const int maxBetAmount = 500;
  static const int payoutMultiplier = 2;
  static const List<int> quickBetAmounts = [50, 100, 250, 500];
  static const int dailyBonusCredits = 100;
  static const int referralBonusCredits = 250;

  // ── Chat ──────────────────────────────────────────────────────────────
  static const int maxChatMessageLength = 500;
  static const int chatMessageLimit = 100;
  static const int chatPaginationSize = 25;

  // ── Pagination ────────────────────────────────────────────────────────
  static const int defaultPageSize = 20;
  static const int eventsPageSize = 15;
  static const int leaderboardPageSize = 50;
  static const int notificationsPageSize = 30;

  // ── Timings ───────────────────────────────────────────────────────────
  static const Duration animationDuration = Duration(milliseconds: 300);
  static const Duration animationDurationFast = Duration(milliseconds: 150);
  static const Duration animationDurationSlow = Duration(milliseconds: 500);
  static const Duration splashDuration = Duration(seconds: 2);
  static const Duration snackBarDuration = Duration(seconds: 3);
  static const Duration debounceDelay = Duration(milliseconds: 400);
  static const Duration pollInterval = Duration(seconds: 30);
  static const Duration tokenRefreshBuffer = Duration(minutes: 5);

  // ── Validation ────────────────────────────────────────────────────────
  static const int minPasswordLength = 8;
  static const int maxPasswordLength = 128;
  static const int minDisplayNameLength = 2;
  static const int maxDisplayNameLength = 50;
  static const int maxBioLength = 200;

  // ── Media ─────────────────────────────────────────────────────────────
  static const int maxAvatarSizeBytes = 5 * 1024 * 1024; // 5 MB
  static const double avatarRadius = 24.0;
  static const double avatarRadiusLarge = 48.0;

  // ── Layout ────────────────────────────────────────────────────────────
  static const double cardBorderRadius = 16.0;
  static const double buttonBorderRadius = 12.0;
  static const double inputBorderRadius = 12.0;
  static const double bottomSheetBorderRadius = 24.0;
  static const double horizontalPadding = 16.0;
  static const double verticalPadding = 16.0;
}
