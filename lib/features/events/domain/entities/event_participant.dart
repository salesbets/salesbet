import 'package:freezed_annotation/freezed_annotation.dart';

part 'event_participant.freezed.dart';
part 'event_participant.g.dart';

/// A participant in a Sales Bets event.
///
/// Participants can be either teams or individual athletes competing
/// in a sales challenge. Each participant has odds assigned and
/// real-time score tracking against a target.
@freezed
abstract class EventParticipant with _$EventParticipant {
  const EventParticipant._();

  const factory EventParticipant({
    /// Unique identifier for this participant.
    required String id,

    /// Whether this participant is a 'team' or 'athlete'.
    required String type,

    /// Display name of the participant.
    required String name,

    /// URL to the participant's avatar or logo image.
    required String imageUrl,

    /// Betting odds for this participant (e.g. 1.5, 2.0).
    required double odds,

    /// Current progress score in the event.
    @Default(0) double currentScore,

    /// Target score needed to win or complete the challenge.
    @Default(0) double targetScore,
  }) = _EventParticipant;

  factory EventParticipant.fromJson(Map<String, dynamic> json) =>
      _$EventParticipantFromJson(json);

  /// Progress percentage (0.0 to 1.0) towards the target score.
  double get progressPercent {
    if (targetScore <= 0) return 0.0;
    return (currentScore / targetScore).clamp(0.0, 1.0);
  }

  /// Whether the participant has reached or exceeded the target.
  bool get hasReachedTarget => currentScore >= targetScore;
}
