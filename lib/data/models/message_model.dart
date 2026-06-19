import 'package:social_haven/domain/entities/message_entity.dart';

class MessageModel {
  final int id;
  final int chatId;
  final int senderId;
  final String? text;
  final String? image;
  final bool isRead;
  final String? timestamp;

  MessageModel({
    required this.id,
    required this.chatId,
    required this.senderId,
    this.text,
    this.image,
    required this.isRead,
    this.timestamp,
  });

  factory MessageModel.fromEntity(MessageEntity entity) {
    return MessageModel(
      id: entity.id,
      chatId: entity.chatId,
      senderId: entity.senderId,
      text: entity.text,
      image: entity.image,
      isRead: entity.isRead,
      timestamp: entity.timestamp,
    );
  }

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      chatId: json['chat_id'] is int
          ? json['chat_id']
          : int.parse(json['chat_id'].toString()),
      senderId: json['sender_id'] is int
          ? json['sender_id']
          : int.parse(json['sender_id'].toString()),
      text: json['text'],
      image: json['image'],
      isRead: json['is_read'] == true || json['is_read'] == 1,
      timestamp: json['timestamp'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'chat_id': chatId,
      'sender_id': senderId,
      'text': text,
      'image': image,
      'is_read': isRead,
      'timestamp': timestamp,
    };
  }

  String? get imageUrl => image;
  DateTime? get timestampDateTime =>
      timestamp != null ? DateTime.tryParse(timestamp!) : null;

  MessageModel copyWith({
    int? id,
    int? chatId,
    int? senderId,
    String? text,
    String? image,
    bool? isRead,
    String? timestamp,
  }) {
    return MessageModel(
      id: id ?? this.id,
      chatId: chatId ?? this.chatId,
      senderId: senderId ?? this.senderId,
      text: text ?? this.text,
      image: image ?? this.image,
      isRead: isRead ?? this.isRead,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}
