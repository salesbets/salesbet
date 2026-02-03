import 'package:freezed_annotation/freezed_annotation.dart';

part 'live_stream.freezed.dart';
part 'live_stream.g.dart';

/// Core domain entity representing a live stream in Sales Bets.
///
/// Streams can be upcoming, currently live, or ended. They are
/// associated with events and feature real-time chat, viewer counts,
/// and sharing capabilities.
@freezed
abstract class LiveStream with _$LiveStream {
  const LiveStream._();

  const factory LiveStream({
    /// Unique identifier for this stream.
    required String id,

    /// Title of the stream.
    required String title,

    /// Optional description of the stream content.
    String? description,

    /// URL to the stream thumbnail image.
    required String thumbnailUrl,

    /// URL to the video source (HLS, RTMP, etc.).
    required String videoUrl,

    /// Current lifecycle status: 'upcoming', 'live', or 'ended'.
    required String status,

    /// ID of the related event, if any.
    String? relatedEventId,

    /// Display name of the stream host.
    required String hostName,

    /// URL to the host's avatar image.
    String? hostAvatarUrl,

    /// Current number of viewers watching the stream.
    @Default(0) int viewerCount,

    /// When the stream starts (or started).
    required DateTime startTime,

    /// When the stream ended (null if still live or upcoming).
    DateTime? endTime,

    /// Whether the stream can be shared externally.
    @Default(true) bool isShareable,

    /// External share URL for this stream.
    String? shareUrl,
  }) = _LiveStream;

  factory LiveStream.fromJson(Map<String, dynamic> json) =>
      _$LiveStreamFromJson(json);

  /// Whether the stream is currently live.
  bool get isLive => status == 'live';

  /// Whether the stream is upcoming (not yet started).
  bool get isUpcoming => status == 'upcoming';

  /// Whether the stream has ended.
  bool get isEnded => status == 'ended';

  /// Formatted viewer count with abbreviations for large numbers.
  String get formattedViewerCount {
    if (viewerCount >= 1000000) {
      return '${(viewerCount / 1000000).toStringAsFixed(1)}M';
    } else if (viewerCount >= 1000) {
      return '${(viewerCount / 1000).toStringAsFixed(1)}K';
    }
    return '$viewerCount';
  }

  /// Duration until the stream starts.
  /// Returns [Duration.zero] if already started.
  Duration get timeUntilStart {
    final now = DateTime.now();
    if (startTime.isBefore(now)) return Duration.zero;
    return startTime.difference(now);
  }
}
