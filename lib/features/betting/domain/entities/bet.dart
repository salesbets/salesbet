import 'package:freezed_annotation/freezed_annotation.dart';

part 'bet.freezed.dart';
part 'bet.g.dart';

/// Core domain entity representing a user's bet on an event.
///
/// A bet ties a user to an event participant with a credit wager.
/// Bets are created as 'pending' and settled to 'won' or 'lost'
/// when the event completes. The payout model is a fixed 2x multiplier
/// with a no-loss guarantee (credits are always refunded at minimum).
@freezed
abstract class Bet with _$Bet {
  const Bet._();

  const factory Bet({
    /// Unique identifier for this bet.
    required String id,

    /// The user who placed the bet.
    required String userId,

    /// The event this bet is placed on.
    required String eventId,

    /// Human-readable title of the event (denormalized for list display).
    required String eventTitle,

    /// The participant the user is betting on.
    required String selectedParticipantId,

    /// Display name of the selected participant (denormalized).
    required String selectedParticipantName,

    /// Type of participant: 'team' or 'athlete'.
    required String selectedParticipantType,

    /// The number of credits wagered.
    required int amount,

    /// The potential payout if the bet wins (amount * multiplier).
    required int potentialPayout,

    /// Current status: 'pending', 'won', 'lost', 'cancelled'.
    required String status,

    /// Whether this bet won. Null while pending.
    bool? isWin,

    /// Actual payout credited to the user. Null while pending.
    int? payout,

    /// When the bet was settled (won/lost/cancelled). Null while pending.
    DateTime? settledAt,

    /// When the bet was placed.
    required DateTime createdAt,
  }) = _Bet;

  factory Bet.fromJson(Map<String, dynamic> json) => _$BetFromJson(json);

  /// Whether the bet is still awaiting the event result.
  bool get isPending => status == 'pending';

  /// Whether the bet has been settled as a win.
  bool get isWon => status == 'won';

  /// Whether the bet has been settled as a loss.
  bool get isLost => status == 'lost';

  /// Whether the bet was cancelled (e.g., event cancelled).
  bool get isCancelled => status == 'cancelled';

  /// Whether the bet has been resolved (won, lost, or cancelled).
  bool get isSettled => !isPending;

  /// Net profit from this bet (payout - amount), or 0 if unresolved.
  int get netProfit {
    if (payout == null) return 0;
    return payout! - amount;
  }
}
