import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sales_bets/features/betting/data/datasources/bet_remote_datasource.dart';
import 'package:sales_bets/features/betting/data/repositories/bet_repository_impl.dart';
import 'package:sales_bets/features/betting/domain/entities/bet.dart';
import 'package:sales_bets/features/betting/domain/repositories/bet_repository.dart';

/// Provides the Firestore instance used by betting providers.
///
/// This is the same Firestore instance used across the app.
/// If a shared provider exists at the core level, consider
/// depending on that instead.
final _firestoreProvider = Provider<FirebaseFirestore>((ref) {
  return FirebaseFirestore.instance;
});

/// Provides the [BetRemoteDatasource] backed by Firestore.
final betRemoteDatasourceProvider = Provider<BetRemoteDatasource>((ref) {
  return BetRemoteDatasource(
    firestore: ref.watch(_firestoreProvider),
  );
});

/// Provides the [BetRepository] implementation.
///
/// All betting-related providers should depend on this rather than
/// the datasource directly.
final betRepositoryProvider = Provider<BetRepository>((ref) {
  return BetRepositoryImpl(
    remoteDatasource: ref.watch(betRemoteDatasourceProvider),
  );
});

/// Watches active (pending) bets for the current user.
///
/// Requires a [userId] parameter. Emits real-time updates
/// as bets are placed or settled.
final activeBetsProvider =
    StreamProvider.family<List<Bet>, String>((ref, userId) {
  final repo = ref.watch(betRepositoryProvider);
  return repo.watchActiveBets(userId);
});

/// Watches the full bet history for the current user.
///
/// Includes bets of all statuses: pending, won, lost, cancelled.
final betHistoryProvider =
    StreamProvider.family<List<Bet>, String>((ref, userId) {
  final repo = ref.watch(betRepositoryProvider);
  return repo.watchBetHistory(userId);
});

/// Watches a single bet by its ID for real-time status updates.
///
/// Used on the bet result screen to show live transitions
/// from pending to won/lost.
final betDetailProvider =
    StreamProvider.family<Bet, String>((ref, betId) {
  final repo = ref.watch(betRepositoryProvider);
  return repo.watchBet(betId);
});
