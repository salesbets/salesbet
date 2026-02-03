import 'package:sales_bets/features/betting/data/datasources/bet_remote_datasource.dart';
import 'package:sales_bets/features/betting/domain/entities/bet.dart';
import 'package:sales_bets/features/betting/domain/repositories/bet_repository.dart';

/// Concrete implementation of [BetRepository].
///
/// Delegates all operations to the [BetRemoteDatasource]. This thin
/// layer enables swapping the datasource (e.g., adding local caching)
/// without modifying domain or presentation code.
class BetRepositoryImpl implements BetRepository {
  BetRepositoryImpl({required BetRemoteDatasource remoteDatasource})
      : _remoteDatasource = remoteDatasource;

  final BetRemoteDatasource _remoteDatasource;

  @override
  Future<Bet> placeBet({
    required String userId,
    required String eventId,
    required String eventTitle,
    required String participantId,
    required String participantName,
    required String participantType,
    required int amount,
  }) {
    return _remoteDatasource.placeBet(
      userId: userId,
      eventId: eventId,
      eventTitle: eventTitle,
      participantId: participantId,
      participantName: participantName,
      participantType: participantType,
      amount: amount,
    );
  }

  @override
  Stream<List<Bet>> watchActiveBets(String userId) {
    return _remoteDatasource.watchActiveBets(userId);
  }

  @override
  Stream<List<Bet>> watchBetHistory(String userId) {
    return _remoteDatasource.watchBetHistory(userId);
  }

  @override
  Stream<Bet> watchBet(String betId) {
    return _remoteDatasource.watchBet(betId);
  }
}
