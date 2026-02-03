import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sales_bets/features/events/domain/entities/event_participant.dart';

part 'event.freezed.dart';
part 'event.g.dart';

/// Core domain entity representing a Sales Bets event.
///
/// Events are the central concept around which betting activity revolves.
/// Each event represents a business challenge (sales target, deal closing,
/// lead generation, etc.) with participants competing and users placing bets.
@freezed
abstract class Event with _$Event {
  const Event._();

  const factory Event({
    /// Unique identifier for this event.
    required String id,

    /// Human-readable title of the event.
    required String title,

    /// Detailed description of the event rules and goals.
    required String description,

    /// Category of the business challenge.
    /// One of: sales_target, deal_closing, lead_generation,
    /// demo_marathon, revenue_race.
    required String category,

    /// Current lifecycle status of the event.
    /// One of: upcoming, live, completed, cancelled.
    required String status,

    /// Optional hero/banner image URL for the event.
    String? imageUrl,

    /// When the event begins.
    required DateTime startTime,

    /// When the event ends.
    required DateTime endTime,

    /// List of participants (teams or athletes) competing.
    @Default([]) List<EventParticipant> participants,

    /// ID of the winning participant, set after event completes.
    String? winnerId,

    /// Type of the winner ('team' or 'athlete'), set after completion.
    String? winnerType,

    /// Total number of bets placed on this event.
    @Default(0) int totalBetsPlaced,

    /// Total credits wagered across all bets on this event.
    @Default(0) int totalCreditsWagered,

    /// ID of a related live stream, if one exists.
    String? relatedStreamId,

    /// Searchable tags for filtering and discovery.
    @Default([]) List<String> tags,

    /// Whether this event is featured on the home screen.
    @Default(false) bool isFeatured,

    /// When this event was created.
    required DateTime createdAt,
  }) = _Event;

  factory Event.fromJson(Map<String, dynamic> json) => _$EventFromJson(json);

  /// Whether the event is currently accepting bets (only upcoming or live).
  bool get isBettable => status == 'upcoming' || status == 'live';

  /// Whether the event is live right now.
  bool get isLive => status == 'live';

  /// Whether the event has finished.
  bool get isCompleted => status == 'completed';

  /// Whether the event has been cancelled.
  bool get isCancelled => status == 'cancelled';

  /// Whether the event hasn't started yet.
  bool get isUpcoming => status == 'upcoming';

  /// Duration remaining until the event starts.
  /// Returns [Duration.zero] if the event has already started.
  Duration get timeUntilStart {
    final now = DateTime.now();
    if (startTime.isBefore(now)) return Duration.zero;
    return startTime.difference(now);
  }

  /// Duration remaining until the event ends.
  /// Returns [Duration.zero] if the event has already ended.
  Duration get timeUntilEnd {
    final now = DateTime.now();
    if (endTime.isBefore(now)) return Duration.zero;
    return endTime.difference(now);
  }

  /// Human-readable category label.
  String get categoryLabel {
    switch (category) {
      case 'sales_target':
        return 'Sales Target';
      case 'deal_closing':
        return 'Deal Closing';
      case 'lead_generation':
        return 'Lead Gen';
      case 'demo_marathon':
        return 'Demo Marathon';
      case 'revenue_race':
        return 'Revenue Race';
      default:
        return category;
    }
  }

  /// The winning participant entity, if the event is completed.
  EventParticipant? get winner {
    if (winnerId == null) return null;
    try {
      return participants.firstWhere((p) => p.id == winnerId);
    } catch (_) {
      return null;
    }
  }
}
