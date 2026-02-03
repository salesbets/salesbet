import '../constants/app_constants.dart';

/// Static validation methods for form fields and business rules.
///
/// Each method returns `null` when the input is valid, or an error message
/// string that can be shown directly in a [TextFormField.validator].
class Validators {
  Validators._();

  // ── Email ─────────────────────────────────────────────────────────────

  /// Validates an email address.
  ///
  /// Returns `null` if the email is valid, otherwise an error message.
  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }

    final trimmed = value.trim();

    // RFC 5322-ish pattern -- good enough for client-side gating.
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9.!#$%&*+/=?^_`{|}~-]+@'
      r'[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,253}[a-zA-Z0-9])?'
      r'(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,253}[a-zA-Z0-9])?)+$',
    );

    if (!emailRegex.hasMatch(trimmed)) {
      return 'Enter a valid email address';
    }

    return null;
  }

  // ── Password ──────────────────────────────────────────────────────────

  /// Validates a password.
  ///
  /// Requirements:
  ///  - At least 8 characters
  ///  - At most 128 characters
  ///  - Contains at least one uppercase letter
  ///  - Contains at least one digit
  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }

    if (value.length < AppConstants.minPasswordLength) {
      return 'Password must be at least ${AppConstants.minPasswordLength} characters';
    }

    if (value.length > AppConstants.maxPasswordLength) {
      return 'Password must be at most ${AppConstants.maxPasswordLength} characters';
    }

    if (!RegExp(r'[A-Z]').hasMatch(value)) {
      return 'Password must contain at least one uppercase letter';
    }

    if (!RegExp(r'[0-9]').hasMatch(value)) {
      return 'Password must contain at least one number';
    }

    return null;
  }

  /// Validates that [confirm] matches [original].
  static String? confirmPassword(String? confirm, String? original) {
    if (confirm == null || confirm.isEmpty) {
      return 'Please confirm your password';
    }

    if (confirm != original) {
      return 'Passwords do not match';
    }

    return null;
  }

  // ── Display Name ──────────────────────────────────────────────────────

  /// Validates a user display name (2-50 characters, letters/numbers/spaces).
  static String? displayName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Display name is required';
    }

    final trimmed = value.trim();

    if (trimmed.length < AppConstants.minDisplayNameLength) {
      return 'Display name must be at least ${AppConstants.minDisplayNameLength} characters';
    }

    if (trimmed.length > AppConstants.maxDisplayNameLength) {
      return 'Display name must be at most ${AppConstants.maxDisplayNameLength} characters';
    }

    // Allow letters, numbers, spaces, underscores, hyphens, periods.
    if (!RegExp(r'^[a-zA-Z0-9 _.\-]+$').hasMatch(trimmed)) {
      return 'Display name can only contain letters, numbers, spaces, and . _ -';
    }

    return null;
  }

  // ── Bet Amount ────────────────────────────────────────────────────────

  /// Validates a bet amount.
  ///
  /// [balance] is the user's current credit balance. The bet must be
  /// between 1 and [AppConstants.maxBetAmount] inclusive and must not
  /// exceed the available balance.
  static String? betAmount(String? value, {required int balance}) {
    if (value == null || value.trim().isEmpty) {
      return 'Enter a bet amount';
    }

    final amount = int.tryParse(value.trim());

    if (amount == null) {
      return 'Enter a valid number';
    }

    if (amount < AppConstants.minBetAmount) {
      return 'Minimum bet is ${AppConstants.minBetAmount} credit';
    }

    if (amount > AppConstants.maxBetAmount) {
      return 'Maximum bet is ${AppConstants.maxBetAmount} credits';
    }

    if (amount > balance) {
      return 'Insufficient credits (balance: $balance)';
    }

    return null;
  }

  // ── Chat Message ──────────────────────────────────────────────────────

  /// Validates a chat message (not blank, max 500 chars).
  static String? chatMessage(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Message cannot be empty';
    }

    if (value.trim().length > AppConstants.maxChatMessageLength) {
      return 'Message is too long (max ${AppConstants.maxChatMessageLength} characters)';
    }

    return null;
  }

  // ── Bio ───────────────────────────────────────────────────────────────

  /// Validates an optional bio field (max 200 chars).
  static String? bio(String? value) {
    if (value == null || value.isEmpty) return null; // bio is optional

    if (value.length > AppConstants.maxBioLength) {
      return 'Bio must be at most ${AppConstants.maxBioLength} characters';
    }

    return null;
  }

  // ── Generic ───────────────────────────────────────────────────────────

  /// Validates that a required field is not blank.
  static String? required(String? value, {String fieldName = 'This field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  /// Validates a URL string.
  static String? url(String? value) {
    if (value == null || value.trim().isEmpty) return null; // optional

    final urlRegex = RegExp(
      r'^https?://[^\s/$.?#].[^\s]*$',
      caseSensitive: false,
    );

    if (!urlRegex.hasMatch(value.trim())) {
      return 'Enter a valid URL';
    }

    return null;
  }
}
