/// Convenience helpers on [String] used throughout the Sales Bets UI.
extension StringExtensions on String {
  // ── Casing ────────────────────────────────────────────────────────────

  /// Capitalises the first character, lowercases the rest.
  /// Returns an empty string if [this] is empty.
  String get capitalize {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1).toLowerCase()}';
  }

  /// Capitalises the first character of every word.
  String get capitalizeWords {
    if (isEmpty) return this;
    return split(' ').map((w) => w.capitalize).join(' ');
  }

  // ── Truncation ────────────────────────────────────────────────────────

  /// Truncates to [maxLength] characters and appends an ellipsis if
  /// the string was longer.
  String truncate(int maxLength, {String suffix = '\u2026'}) {
    if (length <= maxLength) return this;
    return '${substring(0, maxLength)}$suffix';
  }

  // ── Avatar initials ───────────────────────────────────────────────────

  /// Extracts up to two initials from the string.
  ///
  /// "John Doe"   => "JD"
  /// "john"       => "J"
  /// ""           => ""
  /// "A B C D"    => "AD" (first and last word)
  String get initials {
    final trimmed = trim();
    if (trimmed.isEmpty) return '';

    final words = trimmed.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return '';
    if (words.length == 1) return words.first[0].toUpperCase();

    return '${words.first[0]}${words.last[0]}'.toUpperCase();
  }

  // ── Validation helpers ────────────────────────────────────────────────

  /// Whether the string looks like a valid email address.
  bool get isValidEmail {
    return RegExp(
      r'^[a-zA-Z0-9.!#$%&*+/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,253}[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,253}[a-zA-Z0-9])?)*$',
    ).hasMatch(this);
  }

  /// Whether the string is blank (empty or whitespace-only).
  bool get isBlank => trim().isEmpty;

  /// Whether the string is not blank.
  bool get isNotBlank => !isBlank;

  // ── Sanitisation ──────────────────────────────────────────────────────

  /// Removes leading and trailing whitespace and collapses internal runs
  /// of whitespace to a single space.
  String get normalizeWhitespace => trim().replaceAll(RegExp(r'\s+'), ' ');

  /// Strips all non-alphanumeric characters.
  String get alphanumericOnly => replaceAll(RegExp(r'[^a-zA-Z0-9]'), '');

  /// Strips all non-digit characters.
  String get digitsOnly => replaceAll(RegExp(r'[^0-9]'), '');

  // ── Parsing helpers ───────────────────────────────────────────────────

  /// Tries to parse the string as an [int]; returns `null` on failure.
  int? get toIntOrNull => int.tryParse(this);

  /// Tries to parse the string as a [double]; returns `null` on failure.
  double? get toDoubleOrNull => double.tryParse(this);

  // ── URL helpers ───────────────────────────────────────────────────────

  /// Whether the string looks like a URL (http or https).
  bool get isUrl =>
      RegExp(r'^https?://[^\s/$.?#].[^\s]*$', caseSensitive: false)
          .hasMatch(this);
}
