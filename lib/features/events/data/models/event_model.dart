import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sales_bets/features/events/domain/entities/event.dart';
import 'package:sales_bets/features/events/domain/entities/event_participant.dart';

/// Firestore data model for [EventParticipant].
///
/// Handles serialisation between Firestore maps and the domain entity,
/// including any type coercions needed for numeric fields.
class EventParticipantModel {
  EventParticipantModel._();

  /// Converts a Firestore map into an [EventParticipant] domain entity.
  static EventParticipant fromJson(Map<String, dynamic> json) {
    return EventParticipant(
      id: json['id'] as String? ?? '',
      type: json['type'] as String? ?? 'team',
      name: json['name'] as String? ?? '',
      imageUrl: json['imageUrl'] as String? ?? '',
      odds: (json['odds'] as num?)?.toDouble() ?? 1.0,
      currentScore: (json['currentScore'] as num?)?.toDouble() ?? 0,
      targetScore: (json['targetScore'] as num?)?.toDouble() ?? 0,
    );
  }

  /// Converts an [EventParticipant] domain entity to a Firestore-compatible map.
  static Map<String, dynamic> toJson(EventParticipant participant) {
    return {
      'id': participant.id,
      'type': participant.type,
      'name': participant.name,
      'imageUrl': participant.imageUrl,
      'odds': participant.odds,
      'currentScore': participant.currentScore,
      'targetScore': participant.targetScore,
    };
  }
}

/// Firestore data model for [Event].
///
/// Handles conversion between Firestore documents (with Timestamps)
/// and the domain [Event] entity (with DateTimes). All date fields
/// stored as Firestore [Timestamp] are converted to Dart [DateTime].
class EventModel {
  EventModel._();

  /// Creates an [Event] domain entity from a raw JSON/Firestore map.
  ///
  /// Handles both [Timestamp] and [String] date formats for flexibility
  /// during development and testing.
  static Event fromJson(Map<String, dynamic> json) {
    return Event(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      category: json['category'] as String? ?? 'sales_target',
      status: json['status'] as String? ?? 'upcoming',
      imageUrl: json['imageUrl'] as String?,
      startTime: _parseDateTime(json['startTime']),
      endTime: _parseDateTime(json['endTime']),
      participants: _parseParticipants(json['participants']),
      winnerId: json['winnerId'] as String?,
      winnerType: json['winnerType'] as String?,
      totalBetsPlaced: (json['totalBetsPlaced'] as num?)?.toInt() ?? 0,
      totalCreditsWagered: (json['totalCreditsWagered'] as num?)?.toInt() ?? 0,
      relatedStreamId: json['relatedStreamId'] as String?,
      tags: _parseTags(json['tags']),
      isFeatured: json['isFeatured'] as bool? ?? false,
      createdAt: _parseDateTime(json['createdAt']),
    );
  }

  /// Creates an [Event] from a Firestore [DocumentSnapshot].
  ///
  /// Merges the document ID into the data map so downstream code
  /// does not need to handle it separately.
  static Event fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    data['id'] = doc.id;
    return fromJson(data);
  }

  /// Converts an [Event] domain entity to a Firestore-writable map.
  ///
  /// DateTime fields are converted to [Timestamp] for Firestore storage.
  /// The `id` field is excluded because Firestore uses document IDs.
  static Map<String, dynamic> toJson(Event event) {
    return {
      'title': event.title,
      'description': event.description,
      'category': event.category,
      'status': event.status,
      'imageUrl': event.imageUrl,
      'startTime': Timestamp.fromDate(event.startTime),
      'endTime': Timestamp.fromDate(event.endTime),
      'participants':
          event.participants.map(EventParticipantModel.toJson).toList(),
      'winnerId': event.winnerId,
      'winnerType': event.winnerType,
      'totalBetsPlaced': event.totalBetsPlaced,
      'totalCreditsWagered': event.totalCreditsWagered,
      'relatedStreamId': event.relatedStreamId,
      'tags': event.tags,
      'isFeatured': event.isFeatured,
      'createdAt': Timestamp.fromDate(event.createdAt),
    };
  }

  // ── Private helpers ──────────────────────────────────────────────────────

  static DateTime _parseDateTime(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
    return DateTime.now();
  }

  static List<EventParticipant> _parseParticipants(dynamic value) {
    if (value is! List) return [];
    return value
        .whereType<Map<String, dynamic>>()
        .map(EventParticipantModel.fromJson)
        .toList();
  }

  static List<String> _parseTags(dynamic value) {
    if (value is! List) return [];
    return value.whereType<String>().toList();
  }
}
