import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sales_bets/features/betting/domain/entities/bet.dart';

/// Firestore data model for [Bet].
///
/// Handles conversion between Firestore documents (Timestamps, dynamic types)
/// and the domain [Bet] entity (DateTimes, strong types).
class BetModel {
  BetModel._();

  /// Creates a [Bet] domain entity from a raw JSON/Firestore map.
  ///
  /// Handles both [Timestamp] and [String] date formats for flexibility.
  static Bet fromJson(Map<String, dynamic> json) {
    return Bet(
      id: json['id'] as String? ?? '',
      userId: json['userId'] as String? ?? '',
      eventId: json['eventId'] as String? ?? '',
      eventTitle: json['eventTitle'] as String? ?? '',
      selectedParticipantId: json['selectedParticipantId'] as String? ?? '',
      selectedParticipantName: json['selectedParticipantName'] as String? ?? '',
      selectedParticipantType: json['selectedParticipantType'] as String? ?? 'team',
      amount: (json['amount'] as num?)?.toInt() ?? 0,
      potentialPayout: (json['potentialPayout'] as num?)?.toInt() ?? 0,
      status: json['status'] as String? ?? 'pending',
      isWin: json['isWin'] as bool?,
      payout: (json['payout'] as num?)?.toInt(),
      settledAt: _parseNullableDateTime(json['settledAt']),
      createdAt: _parseDateTime(json['createdAt']),
    );
  }

  /// Creates a [Bet] from a Firestore [DocumentSnapshot].
  ///
  /// Merges the document ID into the data map.
  static Bet fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    data['id'] = doc.id;
    return fromJson(data);
  }

  /// Converts a [Bet] to a Firestore-writable map.
  ///
  /// DateTime fields are converted to [Timestamp].
  /// The `id` field is excluded (Firestore uses document IDs).
  static Map<String, dynamic> toJson(Bet bet) {
    return {
      'userId': bet.userId,
      'eventId': bet.eventId,
      'eventTitle': bet.eventTitle,
      'selectedParticipantId': bet.selectedParticipantId,
      'selectedParticipantName': bet.selectedParticipantName,
      'selectedParticipantType': bet.selectedParticipantType,
      'amount': bet.amount,
      'potentialPayout': bet.potentialPayout,
      'status': bet.status,
      'isWin': bet.isWin,
      'payout': bet.payout,
      'settledAt':
          bet.settledAt != null ? Timestamp.fromDate(bet.settledAt!) : null,
      'createdAt': Timestamp.fromDate(bet.createdAt),
    };
  }

  // ── Private helpers ──────────────────────────────────────────────────────

  static DateTime _parseDateTime(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
    return DateTime.now();
  }

  static DateTime? _parseNullableDateTime(dynamic value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.tryParse(value);
    return null;
  }
}
