import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sales_bets/features/wallet/domain/entities/wallet_transaction.dart';

/// Firestore data model for [WalletTransaction].
///
/// Handles serialisation between Firestore documents and the domain
/// entity, including [Timestamp] <-> [DateTime] conversion.
class TransactionModel {
  TransactionModel._();

  /// Creates a [WalletTransaction] from a raw JSON / Firestore map.
  static WalletTransaction fromJson(Map<String, dynamic> json) {
    return WalletTransaction(
      id: json['id'] as String? ?? '',
      type: json['type'] as String? ?? 'credit',
      amount: (json['amount'] as num?)?.toInt() ?? 0,
      category: json['category'] as String? ?? '',
      description: json['description'] as String? ?? '',
      relatedBetId: json['relatedBetId'] as String?,
      balanceAfter: (json['balanceAfter'] as num?)?.toInt() ?? 0,
      createdAt: _parseDateTime(json['createdAt']),
    );
  }

  /// Creates a [WalletTransaction] from a Firestore [DocumentSnapshot].
  ///
  /// Merges the document ID into the data map so the domain entity
  /// always has a valid id.
  static WalletTransaction fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};
    data['id'] = doc.id;
    return fromJson(data);
  }

  /// Converts a [WalletTransaction] to a Firestore-writable map.
  ///
  /// The `id` field is omitted because Firestore uses document IDs.
  static Map<String, dynamic> toJson(WalletTransaction transaction) {
    return {
      'type': transaction.type,
      'amount': transaction.amount,
      'category': transaction.category,
      'description': transaction.description,
      'relatedBetId': transaction.relatedBetId,
      'balanceAfter': transaction.balanceAfter,
      'createdAt': Timestamp.fromDate(transaction.createdAt),
    };
  }

  /// Converts a [WalletTransaction] to a Firestore map using
  /// [FieldValue.serverTimestamp] for the createdAt field, which is
  /// preferred for new documents.
  static Map<String, dynamic> toJsonForCreate(WalletTransaction transaction) {
    return {
      'id': transaction.id,
      'type': transaction.type,
      'amount': transaction.amount,
      'category': transaction.category,
      'description': transaction.description,
      'relatedBetId': transaction.relatedBetId,
      'balanceAfter': transaction.balanceAfter,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  // ── Private helpers ──────────────────────────────────────────────────────

  static DateTime _parseDateTime(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
    return DateTime.now();
  }
}
