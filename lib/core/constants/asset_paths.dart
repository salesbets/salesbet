/// Centralised asset path references.
///
/// Every asset referenced in the app should be declared here so that
/// missing-asset errors surface as compile-time constant references
/// rather than runtime path typos.
class AssetPaths {
  AssetPaths._();

  // ── Root directories ──────────────────────────────────────────────────
  static const String _animations = 'assets/animations';
  static const String _images = 'assets/images';
  static const String _icons = 'assets/icons';
  static const String _videos = 'assets/videos';
  static const String _fonts = 'assets/fonts';

  // ── Lottie animations ─────────────────────────────────────────────────
  static const String animConfetti = '$_animations/confetti.json';
  static const String animLoading = '$_animations/loading.json';
  static const String animSuccess = '$_animations/success.json';
  static const String animError = '$_animations/error.json';
  static const String animEmpty = '$_animations/empty.json';
  static const String animCoin = '$_animations/coin.json';
  static const String animTrophy = '$_animations/trophy.json';
  static const String animFireworks = '$_animations/fireworks.json';
  static const String animOnboarding1 = '$_animations/onboarding_1.json';
  static const String animOnboarding2 = '$_animations/onboarding_2.json';
  static const String animOnboarding3 = '$_animations/onboarding_3.json';
  static const String animLive = '$_animations/live_pulse.json';
  static const String animSplash = '$_animations/splash.json';

  // ── Images ────────────────────────────────────────────────────────────
  static const String imgLogo = '$_images/logo.png';
  static const String imgLogoFull = '$_images/logo_full.png';
  static const String imgSplash = '$_images/splash_bg.png';
  static const String imgOnboarding1 = '$_images/onboarding_1.png';
  static const String imgOnboarding2 = '$_images/onboarding_2.png';
  static const String imgOnboarding3 = '$_images/onboarding_3.png';
  static const String imgAvatarPlaceholder = '$_images/avatar_placeholder.png';
  static const String imgEmptyState = '$_images/empty_state.png';
  static const String imgLeaderboard = '$_images/leaderboard_bg.png';
  static const String imgStreakBadge = '$_images/streak_badge.png';

  // ── Icons (SVG) ───────────────────────────────────────────────────────
  static const String icHome = '$_icons/home.svg';
  static const String icEvents = '$_icons/events.svg';
  static const String icBets = '$_icons/bets.svg';
  static const String icLeaderboard = '$_icons/leaderboard.svg';
  static const String icProfile = '$_icons/profile.svg';
  static const String icWallet = '$_icons/wallet.svg';
  static const String icNotification = '$_icons/notification.svg';
  static const String icSettings = '$_icons/settings.svg';
  static const String icLive = '$_icons/live.svg';
  static const String icTrophy = '$_icons/trophy.svg';
  static const String icFire = '$_icons/fire.svg';
  static const String icCoin = '$_icons/coin.svg';
  static const String icShare = '$_icons/share.svg';
  static const String icChat = '$_icons/chat.svg';
  static const String icGoogle = '$_icons/google.svg';
  static const String icApple = '$_icons/apple.svg';
  static const String icArrowUp = '$_icons/arrow_up.svg';
  static const String icArrowDown = '$_icons/arrow_down.svg';
  static const String icCheck = '$_icons/check.svg';
  static const String icClose = '$_icons/close.svg';
  static const String icSearch = '$_icons/search.svg';
  static const String icFilter = '$_icons/filter.svg';

  // ── Videos ────────────────────────────────────────────────────────────
  static const String vidIntro = '$_videos/intro.mp4';
  static const String vidTutorial = '$_videos/tutorial.mp4';

  // ── Fonts directory (for reference) ───────────────────────────────────
  static const String fontsDir = _fonts;
}
