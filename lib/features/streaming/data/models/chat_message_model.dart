import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sales_bets/features/streaming/domain/entities/chat_message.dart';

/// Firestore data model for [ChatMessage].
///
/// Converts between Firestore documents and the domain [ChatMessage] entity.
/// Handles Firestore-specific types like [Timestamp].
class ChatMessageModel {
  final String id;
  final String userId;
  final String userName;
  final String? userAvatarUrl;
  final String text;
  final String type;
  final DateTime createdAt;

  const ChatMessageModel({
    required this.id,
    required this.userId,
    required this.userName,
    this.userAvatarUrl,
    required this.text,
    required this.type,
    required this.createdAt,
  });

  factory ChatMessageModel.fromJson(Map<String, dynamic> json,
      {String? docId}) {
    return ChatMessageModel(
      id: docId ?? json['id'] as String? ?? '',
      userId: json['userId'] as String? ?? '',
      userName: json['userName'] as String? ?? '',
      userAvatarUrl: json['userAvatarUrl'] as String?,
      text: json['text'] as String? ?? '',
      type: json['type'] as String? ?? 'text',
      createdAt: json['createdAt'] is Timestamp
          ? (json['createdAt'] as Timestamp).toDate()
          : json['createdAt'] is String
              ? DateTime.parse(json['createdAt'] as String)
              : DateTime.now(),
    );
  }

  factory ChatMessageModel.fromFirestore(
      DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return ChatMessageModel.fromJson(data, docId: doc.id);
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'userName': userName,
      'userAvatarUrl': userAvatarUrl,
      'text': text,
      'type': type,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  ChatMessage toEntity() {
    return ChatMessage(
      id: id,
      userId: userId,
      userName: userName,
      userAvatarUrl: userAvatarUrl,
      text: text,
      type: type,
      createdAt: createdAt,
    );
  }

  factory ChatMessageModel.fromEntity(ChatMessage message) {
    return ChatMessageModel(
      id: message.id,
      userId: message.userId,
      userName: message.userName,
      userAvatarUrl: message.userAvatarUrl,
      text: message.text,
      type: message.type,
      createdAt: message.createdAt,
    );
  }
}
