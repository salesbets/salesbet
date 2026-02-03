import 'package:flutter/widgets.dart';
import 'package:share_plus/share_plus.dart';

import '../constants/app_constants.dart';
import '../utils/logger.dart';

/// Thin wrapper around [share_plus] that standardises the share content
/// for common Sales Bets use-cases.
class ShareService {
  ShareService._();

  // ── Public methods ────────────────────────────────────────────────────

  /// Shares a live stream link.
  ///
  /// [title] – The stream title shown in the share sheet preview.
  /// [url]   – Deep link to the stream.
  static Future<void> shareStream({
    required String title,
    required String url,
  }) async {
    final text = 'Watch "$title" live on ${AppConstants.appName}!\n$url';
    await _share(text: text, subject: title);
  }

  /// Shares an achievement the user has unlocked.
  ///
  /// [title] – Achievement name, e.g. "Hot Streak: 10 wins in a row".
  static Future<void> shareAchievement({required String title}) async {
    final text = 'I just unlocked "$title" on ${AppConstants.appName}! '
        'Think you can beat that?';
    await _share(text: text, subject: 'Achievement Unlocked!');
  }

  /// Shares a betting event.
  ///
  /// [title] – Event name.
  /// [url]   – Deep link to the event detail page.
  static Future<void> shareEvent({
    required String title,
    required String url,
  }) async {
    final text = 'Check out "$title" on ${AppConstants.appName}! '
        'Place your bets now.\n$url';
    await _share(text: text, subject: title);
  }

  /// Shares a leaderboard rank.
  ///
  /// [rank]  – The user's current rank (1-based).
  /// [name]  – The user's display name.
  static Future<void> shareLeaderboardRank({
    required int rank,
    required String name,
  }) async {
    final ordinal = _ordinal(rank);
    final text = '$name is $ordinal on the ${AppConstants.appName} leaderboard! '
        'Can you do better?';
    await _share(text: text, subject: 'Leaderboard Rank');
  }

  /// Shares a bet result.
  ///
  /// [eventTitle] – Name of the event.
  /// [won]        – Whether the bet was won.
  /// [payout]     – Credits paid out (0 if lost).
  static Future<void> shareBetResult({
    required String eventTitle,
    required bool won,
    required int payout,
  }) async {
    final result = won
        ? 'I just won $payout credits betting on "$eventTitle"!'
        : 'Tough luck on "$eventTitle" -- next time for sure!';
    final text = '$result\nJoin me on ${AppConstants.appName}.';
    await _share(text: text, subject: 'Bet Result');
  }

  /// Shares arbitrary text with an optional [subject] for email clients.
  static Future<void> shareText({
    required String text,
    String? subject,
  }) async {
    await _share(text: text, subject: subject);
  }

  // ── Internal ──────────────────────────────────────────────────────────

  static Future<void> _share({
    required String text,
    String? subject,
  }) async {
    try {
      final params = ShareParams(
        text: text,
        subject: subject,
      );
      await SharePlus.instance.share(params);
      AppLogger.debug('Share completed.', tag: 'Share');
    } catch (e, st) {
      AppLogger.error(
        'Share failed.',
        tag: 'Share',
        error: e,
        stackTrace: st,
      );
    }
  }

  /// Returns the English ordinal for a positive integer (1st, 2nd, 3rd ...).
  static String _ordinal(int n) {
    if (n % 100 >= 11 && n % 100 <= 13) return '${n}th';
    switch (n % 10) {
      case 1:
        return '${n}st';
      case 2:
        return '${n}nd';
      case 3:
        return '${n}rd';
      default:
        return '${n}th';
    }
  }
}
