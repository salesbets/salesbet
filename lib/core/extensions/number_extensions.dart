import 'package:intl/intl.dart';

/// Convenience formatting helpers on numeric types.
extension NumExtensions on num {
  // ── Credit formatting ─────────────────────────────────────────────────

  /// Formats the number with commas as a credit balance.
  /// 1000  => "1,000"
  /// 12345 => "12,345"
  String get creditFormat => NumberFormat('#,##0').format(this);

  /// Formats with a coin/credit symbol prefix.
  /// 1000  => "C 1,000"
  String get creditLabel => 'C $creditFormat';

  // ── Compact formatting ────────────────────────────────────────────────

  /// Compact notation: 1200 => "1.2K", 1500000 => "1.5M".
  String get compact => NumberFormat.compact().format(this);

  /// Compact notation with one decimal place forced.
  String get compactLong => NumberFormat.compactLong().format(this);

  // ── Currency formatting ───────────────────────────────────────────────

  /// US dollar format: 9.99 => "\$9.99".
  String get currencyUSD => NumberFormat.simpleCurrency(name: 'USD').format(this);

  /// Generic currency format with the supplied [symbol].
  String currency({String symbol = '\$', int decimals = 2}) =>
      NumberFormat.currency(symbol: symbol, decimalDigits: decimals).format(this);

  // ── Percentage ────────────────────────────────────────────────────────

  /// Formats as a percentage with [decimals] decimal places.
  /// 0.856 => "85.6%"
  String percentage({int decimals = 1}) {
    final value = (this * 100).toStringAsFixed(decimals);
    return '$value%';
  }

  // ── Ordinal ───────────────────────────────────────────────────────────

  /// English ordinal suffix: 1 => "1st", 2 => "2nd", 23 => "23rd".
  String get ordinal {
    final n = toInt();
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

/// Integer-specific helpers.
extension IntExtensions on int {
  /// Pads the integer to at least [width] digits with leading zeros.
  /// 5.padLeft(2) => "05"
  String padLeft(int width) => toString().padLeft(width, '0');

  /// Whether this value sits within an inclusive range.
  bool isBetween(int min, int max) => this >= min && this <= max;

  /// Clamps between [min] and [max] (inclusive).
  int clampInt(int min, int max) {
    if (this < min) return min;
    if (this > max) return max;
    return this;
  }

  /// Returns a [Duration] treating this int as milliseconds.
  Duration get milliseconds => Duration(milliseconds: this);

  /// Returns a [Duration] treating this int as seconds.
  Duration get seconds => Duration(seconds: this);

  /// Returns a [Duration] treating this int as minutes.
  Duration get minutes => Duration(minutes: this);

  /// Returns a [Duration] treating this int as hours.
  Duration get hours => Duration(hours: this);

  /// Returns a [Duration] treating this int as days.
  Duration get days => Duration(days: this);
}
