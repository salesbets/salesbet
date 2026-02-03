import 'package:sales_bets/features/betting/domain/entities/bet.dart';

/// Contract for bet data access.
///
/// Provides operations for creating bets and watching their status
/// in real-time. The [placeBet] method handles the full atomic
/// transaction: creating the bet, debiting the wallet, and updating
/// event statistics.
abstract class BetRepository {
  /// Places a new bet on an event.
  ///
  /// This operation is atomic: it creates the bet document, debits the
  /// user's wallet, and increments the event's bet count in a single
  /// Firestore transaction.
  ///
  /// Throws if the user has insufficient balance.
  Future<Bet> placeBet({
    required String userId,
    required String eventId,
    required String eventTitle,
    required String participantId,
    required String participantName,
    required String participantType,
    required int amount,
  });

  /// Watches all active (pending) bets for a user.
  ///
  /// Returns a real-time stream ordered by creation date descending.
  Stream<List<Bet>> watchActiveBets(String userId);

  /// Watches the complete bet history for a user (all statuses).
  ///
  /// Returns a real-time stream ordered by creation date descending.
  Stream<List<Bet>> watchBetHistory(String userId);

  /// Watches a single bet by its [betId].
  ///
  /// Emits updated snapshots whenever the bet document changes
  /// (e.g., when it transitions from pending to won/lost).
  Stream<Bet> watchBet(String betId);
}
