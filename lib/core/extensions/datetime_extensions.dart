import 'package:intl/intl.dart';

/// Convenience helpers on [DateTime] used across the Sales Bets UI.
extension DateTimeExtensions on DateTime {
  // ── Relative time ─────────────────────────────────────────────────────

  /// Human-friendly relative timestamp, e.g. "just now", "2h ago", "3d ago".
  String get timeAgo {
    final now = DateTime.now();
    final diff = now.difference(this);

    if (diff.isNegative) {
      // Future date -- show countdown instead
      return _countdownString(this);
    }

    if (diff.inSeconds < 60) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    if (diff.inDays < 30) return '${(diff.inDays / 7).floor()}w ago';
    if (diff.inDays < 365) return '${(diff.inDays / 30).floor()}mo ago';
    return '${(diff.inDays / 365).floor()}y ago';
  }

  /// Like [timeAgo] but uses full words ("2 hours ago").
  String get timeAgoFull {
    final now = DateTime.now();
    final diff = now.difference(this);

    if (diff.isNegative) return _countdownString(this);

    if (diff.inSeconds < 60) return 'just now';
    if (diff.inMinutes == 1) return '1 minute ago';
    if (diff.inMinutes < 60) return '${diff.inMinutes} minutes ago';
    if (diff.inHours == 1) return '1 hour ago';
    if (diff.inHours < 24) return '${diff.inHours} hours ago';
    if (diff.inDays == 1) return 'yesterday';
    if (diff.inDays < 7) return '${diff.inDays} days ago';
    if (diff.inDays < 30) {
      final weeks = (diff.inDays / 7).floor();
      return weeks == 1 ? '1 week ago' : '$weeks weeks ago';
    }
    if (diff.inDays < 365) {
      final months = (diff.inDays / 30).floor();
      return months == 1 ? '1 month ago' : '$months months ago';
    }
    final years = (diff.inDays / 365).floor();
    return years == 1 ? '1 year ago' : '$years years ago';
  }

  // ── Formatted date ────────────────────────────────────────────────────

  /// e.g. "Jan 15, 2025"
  String get formattedDate => DateFormat.yMMMd().format(this);

  /// e.g. "January 15, 2025"
  String get formattedDateLong => DateFormat.yMMMMd().format(this);

  /// e.g. "01/15/2025"
  String get formattedDateShort => DateFormat('MM/dd/yyyy').format(this);

  /// e.g. "Jan 15"
  String get formattedDateCompact => DateFormat.MMMd().format(this);

  /// e.g. "Mon, Jan 15"
  String get formattedDayDate => DateFormat('EEE, MMM d').format(this);

  // ── Formatted time ────────────────────────────────────────────────────

  /// e.g. "2:30 PM"
  String get formattedTime => DateFormat.jm().format(this);

  /// e.g. "14:30"
  String get formattedTime24 => DateFormat.Hm().format(this);

  /// e.g. "Jan 15, 2:30 PM"
  String get formattedDateTime => DateFormat('MMM d, h:mm a').format(this);

  /// e.g. "Jan 15, 2025 at 2:30 PM"
  String get formattedDateTimeFull =>
      DateFormat("MMM d, yyyy 'at' h:mm a").format(this);

  // ── Day checks ────────────────────────────────────────────────────────

  /// Whether this date is today.
  bool get isToday {
    final now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }

  /// Whether this date is yesterday.
  bool get isYesterday {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return year == yesterday.year &&
        month == yesterday.month &&
        day == yesterday.day;
  }

  /// Whether this date is tomorrow.
  bool get isTomorrow {
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    return year == tomorrow.year &&
        month == tomorrow.month &&
        day == tomorrow.day;
  }

  /// Whether this date falls within the current week (Mon-Sun).
  bool get isThisWeek {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final endOfWeek = startOfWeek.add(const Duration(days: 6));
    return !isBefore(DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day)) &&
        !isAfter(DateTime(endOfWeek.year, endOfWeek.month, endOfWeek.day, 23, 59, 59));
  }

  /// Whether this date is in the past.
  bool get isPast => isBefore(DateTime.now());

  /// Whether this date is in the future.
  bool get isFuture => isAfter(DateTime.now());

  // ── Countdown ─────────────────────────────────────────────────────────

  /// Countdown string from now to this date, e.g. "2d 3h 15m".
  /// Returns "Ended" if the date is in the past.
  String get countdown => _countdownString(this);

  /// Compact countdown showing only the largest unit, e.g. "2d" or "3h".
  String get countdownCompact {
    final diff = difference(DateTime.now());
    if (diff.isNegative) return 'Ended';
    if (diff.inDays > 0) return '${diff.inDays}d';
    if (diff.inHours > 0) return '${diff.inHours}h';
    if (diff.inMinutes > 0) return '${diff.inMinutes}m';
    return '${diff.inSeconds}s';
  }

  // ── Smart label ───────────────────────────────────────────────────────

  /// Returns a smart contextual label: "Today", "Tomorrow", "Yesterday",
  /// or the formatted date.
  String get smartLabel {
    if (isToday) return 'Today';
    if (isTomorrow) return 'Tomorrow';
    if (isYesterday) return 'Yesterday';
    return formattedDate;
  }

  // ── Helpers ───────────────────────────────────────────────────────────

  /// Start of day (00:00:00).
  DateTime get startOfDay => DateTime(year, month, day);

  /// End of day (23:59:59.999).
  DateTime get endOfDay => DateTime(year, month, day, 23, 59, 59, 999);
}

// ── Private helper ────────────────────────────────────────────────────────

String _countdownString(DateTime target) {
  final diff = target.difference(DateTime.now());
  if (diff.isNegative) return 'Ended';

  final days = diff.inDays;
  final hours = diff.inHours % 24;
  final minutes = diff.inMinutes % 60;
  final seconds = diff.inSeconds % 60;

  if (days > 0) return '${days}d ${hours}h ${minutes}m';
  if (hours > 0) return '${hours}h ${minutes}m';
  if (minutes > 0) return '${minutes}m ${seconds}s';
  return '${seconds}s';
}
