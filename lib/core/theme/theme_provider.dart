import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Key used to persist the theme mode selection.
const String _themePrefKey = 'sales_bets_theme_mode';

/// Provides the current [ThemeMode] across the app.
///
/// Persists the user's choice to [SharedPreferences] so it survives
/// app restarts.
final themeProvider = NotifierProvider<ThemeNotifier, ThemeMode>(ThemeNotifier.new);

/// Notifier that manages and persists the active [ThemeMode].
class ThemeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    _loadTheme();
    return ThemeMode.dark;
  }

  /// Reads the persisted theme mode from shared preferences.
  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString(_themePrefKey);
    if (stored != null) {
      state = _modeFromString(stored);
    }
  }

  /// Switches to the given [mode] and persists the choice.
  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themePrefKey, _modeToString(mode));
  }

  /// Toggles between dark and light. If system is currently selected,
  /// falls back to dark.
  Future<void> toggleTheme() async {
    final next = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    await setThemeMode(next);
  }

  /// Whether the current effective theme is dark.
  ///
  /// When [ThemeMode.system] is active this returns `true` because the
  /// app's primary identity is the dark theme.
  bool get isDark => state != ThemeMode.light;

  // ── Serialisation helpers ─────────────────────────────────────────────

  static String _modeToString(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.light:
        return 'light';
      case ThemeMode.system:
        return 'system';
    }
  }

  static ThemeMode _modeFromString(String value) {
    switch (value) {
      case 'dark':
        return ThemeMode.dark;
      case 'light':
        return ThemeMode.light;
      case 'system':
        return ThemeMode.system;
      default:
        return ThemeMode.dark;
    }
  }
}
