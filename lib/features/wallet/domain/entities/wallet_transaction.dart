import 'package:freezed_annotation/freezed_annotation.dart';

part 'wallet_transaction.freezed.dart';
part 'wallet_transaction.g.dart';

/// A single credit or debit transaction in a user's wallet.
///
/// All amounts are stored as positive integers. The [type] field
/// indicates the direction (credit adds, debit subtracts).
/// [balanceAfter] records the wallet balance immediately after this
/// transaction was applied, providing an audit trail.
@freezed
abstract class WalletTransaction with _$WalletTransaction {
  const WalletTransaction._();

  const factory WalletTransaction({
    /// Unique identifier for this transaction.
    required String id,

    /// Direction: 'credit' or 'debit'.
    required String type,

    /// The amount of credits involved (always positive).
    required int amount,

    /// Why this transaction occurred.
    /// One of: signup_bonus, bet_placed, bet_won, achievement_bonus,
    /// referral_bonus.
    required String category,

    /// Human-readable description of the transaction.
    required String description,

    /// Optional ID of the bet associated with this transaction.
    String? relatedBetId,

    /// The wallet balance immediately after this transaction.
    required int balanceAfter,

    /// When this transaction was created.
    required DateTime createdAt,
  }) = _WalletTransaction;

  factory WalletTransaction.fromJson(Map<String, dynamic> json) =>
      _$WalletTransactionFromJson(json);

  /// Whether this transaction added credits to the wallet.
  bool get isCredit => type == 'credit';

  /// Whether this transaction removed credits from the wallet.
  bool get isDebit => type == 'debit';

  /// Signed amount: positive for credits, negative for debits.
  int get signedAmount => isCredit ? amount : -amount;

  /// Human-readable category label.
  String get categoryLabel {
    switch (category) {
      case 'signup_bonus':
        return 'Sign-up Bonus';
      case 'bet_placed':
        return 'Bet Placed';
      case 'bet_won':
        return 'Bet Won';
      case 'achievement_bonus':
        return 'Achievement Bonus';
      case 'referral_bonus':
        return 'Referral Bonus';
      default:
        return category;
    }
  }
}
