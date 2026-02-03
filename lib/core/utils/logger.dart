import 'package:flutter/foundation.dart';

/// Lightweight logger that wraps [debugPrint] with severity levels.
///
/// All output is suppressed in release builds. In debug builds messages
/// are formatted with a timestamp, level tag, and optional tag prefix.
///
/// Usage:
/// ```dart
/// AppLogger.info('User signed in', tag: 'Auth');
/// AppLogger.error('Failed to place bet', error: e, stackTrace: st, tag: 'Betting');
/// ```
class AppLogger {
  AppLogger._();

  static const String _appTag = 'SalesBets';

  // ── Public API ────────────────────────────────────────────────────────

  /// Logs a debug-level message. Useful for development tracing.
  static void debug(String message, {String? tag}) {
    _log(_Level.debug, message, tag: tag);
  }

  /// Logs an informational message.
  static void info(String message, {String? tag}) {
    _log(_Level.info, message, tag: tag);
  }

  /// Logs a warning. Something unexpected happened but the app can continue.
  static void warning(String message, {String? tag, Object? error}) {
    _log(_Level.warning, message, tag: tag, error: error);
  }

  /// Logs an error. Something failed and probably needs attention.
  static void error(
    String message, {
    String? tag,
    Object? error,
    StackTrace? stackTrace,
  }) {
    _log(_Level.error, message, tag: tag, error: error, stackTrace: stackTrace);
  }

  // ── Internal ──────────────────────────────────────────────────────────

  static void _log(
    _Level level,
    String message, {
    String? tag,
    Object? error,
    StackTrace? stackTrace,
  }) {
    // Completely silent in release mode.
    if (kReleaseMode) return;

    final timestamp = DateTime.now().toIso8601String().substring(11, 23);
    final prefix = tag != null ? '$_appTag/$tag' : _appTag;
    final label = level.label;

    final buffer = StringBuffer()
      ..write('[$timestamp] $label $prefix: $message');

    if (error != null) {
      buffer.write('\n  Error: $error');
    }

    if (stackTrace != null) {
      buffer.write('\n  StackTrace:\n$stackTrace');
    }

    debugPrint(buffer.toString());
  }
}

/// Internal severity levels.
enum _Level {
  debug,
  info,
  warning,
  error;

  String get label {
    switch (this) {
      case _Level.debug:
        return '\u{1F41B} DEBUG';
      case _Level.info:
        return '\u{2139}\u{FE0F}  INFO';
      case _Level.warning:
        return '\u{26A0}\u{FE0F}  WARN';
      case _Level.error:
        return '\u{274C} ERROR';
    }
  }
}
