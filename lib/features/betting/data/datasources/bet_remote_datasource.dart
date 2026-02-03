import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import 'package:sales_bets/core/constants/app_constants.dart';
import 'package:sales_bets/core/constants/firestore_paths.dart';
import 'package:sales_bets/features/betting/data/models/bet_model.dart';
import 'package:sales_bets/features/betting/domain/entities/bet.dart';

/// Remote data source for bet operations backed by Cloud Firestore.
///
/// The critical [placeBet] method uses a Firestore transaction to
/// atomically create the bet, debit the wallet, record a wallet
/// transaction, and update event statistics.
class BetRemoteDatasource {
  BetRemoteDatasource({
    required FirebaseFirestore firestore,
  })  : _firestore = firestore,
        _uuid = const Uuid();

  final FirebaseFirestore _firestore;
  final Uuid _uuid;

  /// Reference to the top-level bets collection.
  CollectionReference<Map<String, dynamic>> get _betsRef =>
      _firestore.collection(FirestorePaths.bets);

  /// Places a bet using a Firestore transaction to ensure atomicity.
  ///
  /// The transaction performs three operations:
  /// 1. Creates a new bet document with status 'pending'.
  /// 2. Debits the user's wallet (decrements balance, creates a
  ///    debit transaction in the wallet subcollection).
  /// 3. Increments the event's totalBetsPlaced and totalCreditsWagered.
  ///
  /// An idempotency key is embedded in the wallet transaction to
  /// prevent duplicate charges on retry.
  Future<Bet> placeBet({
    required String userId,
    required String eventId,
    required String eventTitle,
    required String participantId,
    required String participantName,
    required String participantType,
    required int amount,
  }) async {
    final betId = _uuid.v4();
    final idempotencyKey = _uuid.v4();
    final now = DateTime.now();
    final potentialPayout = amount * AppConstants.payoutMultiplier;

    final bet = Bet(
      id: betId,
      userId: userId,
      eventId: eventId,
      eventTitle: eventTitle,
      selectedParticipantId: participantId,
      selectedParticipantName: participantName,
      selectedParticipantType: participantType,
      amount: amount,
      potentialPayout: potentialPayout,
      status: 'pending',
      createdAt: now,
    );

    final betDocRef = _betsRef.doc(betId);
    final walletDocRef =
        _firestore.doc(FirestorePaths.walletDoc(userId));
    final txnDocRef = _firestore
        .collection(FirestorePaths.walletTransactions(userId))
        .doc(idempotencyKey);
    final eventDocRef =
        _firestore.doc(FirestorePaths.eventDoc(eventId));

    await _firestore.runTransaction((transaction) async {
      // Read wallet to verify balance.
      final walletSnap = await transaction.get(walletDocRef);

      if (!walletSnap.exists) {
        throw StateError('Wallet not found for user $userId');
      }

      final walletData = walletSnap.data()!;
      final currentBalance = (walletData['balance'] as num?)?.toInt() ?? 0;

      if (currentBalance < amount) {
        throw StateError(
          'Insufficient balance. Current: $currentBalance, Required: $amount',
        );
      }

      // 1. Create the bet document.
      transaction.set(betDocRef, BetModel.toJson(bet));

      // 2. Debit the wallet.
      transaction.update(walletDocRef, {
        'balance': FieldValue.increment(-amount),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // 3. Record the wallet transaction.
      transaction.set(txnDocRef, {
        'type': 'debit',
        'amount': amount,
        'description': 'Bet on: $eventTitle',
        'reference': betId,
        'referenceType': 'bet',
        'idempotencyKey': idempotencyKey,
        'createdAt': FieldValue.serverTimestamp(),
      });

      // 4. Increment event bet statistics.
      transaction.update(eventDocRef, {
        'totalBetsPlaced': FieldValue.increment(1),
        'totalCreditsWagered': FieldValue.increment(amount),
      });
    });

    return bet;
  }

  /// Watches all pending bets for a user, ordered by creation date.
  Stream<List<Bet>> watchActiveBets(String userId) {
    return _betsRef
        .where('userId', isEqualTo: userId)
        .where('status', isEqualTo: 'pending')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map(BetModel.fromFirestore).toList();
    });
  }

  /// Watches all bets for a user regardless of status.
  Stream<List<Bet>> watchBetHistory(String userId) {
    return _betsRef
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map(BetModel.fromFirestore).toList();
    });
  }

  /// Watches a single bet document by [betId].
  Stream<Bet> watchBet(String betId) {
    return _betsRef.doc(betId).snapshots().map((snapshot) {
      if (!snapshot.exists) {
        throw StateError('Bet $betId not found');
      }
      return BetModel.fromFirestore(snapshot);
    });
  }
}
