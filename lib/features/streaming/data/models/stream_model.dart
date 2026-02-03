import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sales_bets/features/streaming/domain/entities/live_stream.dart';

/// Firestore data model for [LiveStream].
///
/// Converts between Firestore documents and the domain [LiveStream] entity.
/// Handles Firestore-specific types like [Timestamp].
class LiveStreamModel {
  final String id;
  final String title;
  final String? description;
  final String thumbnailUrl;
  final String videoUrl;
  final String status;
  final String? relatedEventId;
  final String hostName;
  final String? hostAvatarUrl;
  final int viewerCount;
  final DateTime startTime;
  final DateTime? endTime;
  final bool isShareable;
  final String? shareUrl;

  const LiveStreamModel({
    required this.id,
    required this.title,
    this.description,
    required this.thumbnailUrl,
    required this.videoUrl,
    required this.status,
    this.relatedEventId,
    required this.hostName,
    this.hostAvatarUrl,
    required this.viewerCount,
    required this.startTime,
    this.endTime,
    required this.isShareable,
    this.shareUrl,
  });

  factory LiveStreamModel.fromJson(Map<String, dynamic> json,
      {String? docId}) {
    return LiveStreamModel(
      id: docId ?? json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String?,
      thumbnailUrl: json['thumbnailUrl'] as String? ?? '',
      videoUrl: json['videoUrl'] as String? ?? '',
      status: json['status'] as String? ?? 'upcoming',
      relatedEventId: json['relatedEventId'] as String?,
      hostName: json['hostName'] as String? ?? '',
      hostAvatarUrl: json['hostAvatarUrl'] as String?,
      viewerCount: (json['viewerCount'] as num?)?.toInt() ?? 0,
      startTime: json['startTime'] is Timestamp
          ? (json['startTime'] as Timestamp).toDate()
          : json['startTime'] is String
              ? DateTime.parse(json['startTime'] as String)
              : DateTime.now(),
      endTime: json['endTime'] is Timestamp
          ? (json['endTime'] as Timestamp).toDate()
          : json['endTime'] is String
              ? DateTime.parse(json['endTime'] as String)
              : null,
      isShareable: json['isShareable'] as bool? ?? true,
      shareUrl: json['shareUrl'] as String?,
    );
  }

  factory LiveStreamModel.fromFirestore(
      DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return LiveStreamModel.fromJson(data, docId: doc.id);
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'thumbnailUrl': thumbnailUrl,
      'videoUrl': videoUrl,
      'status': status,
      'relatedEventId': relatedEventId,
      'hostName': hostName,
      'hostAvatarUrl': hostAvatarUrl,
      'viewerCount': viewerCount,
      'startTime': Timestamp.fromDate(startTime),
      'endTime': endTime != null ? Timestamp.fromDate(endTime!) : null,
      'isShareable': isShareable,
      'shareUrl': shareUrl,
    };
  }

  LiveStream toEntity() {
    return LiveStream(
      id: id,
      title: title,
      description: description,
      thumbnailUrl: thumbnailUrl,
      videoUrl: videoUrl,
      status: status,
      relatedEventId: relatedEventId,
      hostName: hostName,
      hostAvatarUrl: hostAvatarUrl,
      viewerCount: viewerCount,
      startTime: startTime,
      endTime: endTime,
      isShareable: isShareable,
      shareUrl: shareUrl,
    );
  }

  factory LiveStreamModel.fromEntity(LiveStream stream) {
    return LiveStreamModel(
      id: stream.id,
      title: stream.title,
      description: stream.description,
      thumbnailUrl: stream.thumbnailUrl,
      videoUrl: stream.videoUrl,
      status: stream.status,
      relatedEventId: stream.relatedEventId,
      hostName: stream.hostName,
      hostAvatarUrl: stream.hostAvatarUrl,
      viewerCount: stream.viewerCount,
      startTime: stream.startTime,
      endTime: stream.endTime,
      isShareable: stream.isShareable,
      shareUrl: stream.shareUrl,
    );
  }
}
