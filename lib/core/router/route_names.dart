/// Centralized route name constants for the entire application.
///
/// Using a single source of truth for route names prevents typos and
/// makes refactoring navigation paths straightforward.
abstract class RouteNames {
  RouteNames._();

  // ── Auth & Onboarding ───────────────────────────────────────────────────
  static const String splash = 'splash';
  static const String onboarding = 'onboarding';
  static const String login = 'login';
  static const String register = 'register';
  static const String forgotPassword = 'forgotPassword';

  // ── Main Tabs ───────────────────────────────────────────────────────────
  static const String home = 'home';
  static const String events = 'events';
  static const String streams = 'streams';
  static const String teams = 'teams';
  static const String profile = 'profile';

  // ── Events ──────────────────────────────────────────────────────────────
  static const String eventDetail = 'eventDetail';

  // ── Bet Flow ────────────────────────────────────────────────────────────
  static const String placeBet = 'placeBet';
  static const String betConfirm = 'betConfirm';
  static const String betResult = 'betResult';

  // ── Streams ─────────────────────────────────────────────────────────────
  static const String streamViewer = 'streamViewer';

  // ── Teams & Athletes ────────────────────────────────────────────────────
  static const String teamDetail = 'teamDetail';
  static const String athleteDetail = 'athleteDetail';

  // ── Leaderboard ─────────────────────────────────────────────────────────
  static const String leaderboard = 'leaderboard';

  // ── Profile & Account ───────────────────────────────────────────────────
  static const String editProfile = 'editProfile';
  static const String wallet = 'wallet';
  static const String achievements = 'achievements';
  static const String myBets = 'myBets';
  static const String notifications = 'notifications';
}
