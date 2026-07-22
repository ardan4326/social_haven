import 'package:social_haven/data/models/user_model.dart';
import 'package:social_haven/domain/entities/chat_entity.dart';

class ChatModel {
  final int id;
  final int senderId;
  final int receiverId;
  final String? lastMessage;
  final String? lastTime;
  final UserModel? otherUser;
  final int unreadCount;

  ChatModel({
    required this.id,
    required this.senderId,
    required this.receiverId,
    this.lastMessage,
    this.lastTime,
    this.otherUser,
    this.unreadCount = 0,
  });

  factory ChatModel.fromEntity(ChatEntity entity) {
    return ChatModel(
      id: entity.id,
      senderId: entity.senderId,
      receiverId: entity.receiverId,
      lastMessage: entity.lastMessage,
      lastTime: entity.lastTime,
      otherUser: entity.otherUser != null
          ? UserModel.fromEntity(entity.otherUser!)
          : null,
      unreadCount: entity.unreadCount,
    );
  }

  factory ChatModel.fromJson(Map<String, dynamic> json) {
    int safeParse(dynamic val) {
      if (val == null) return 0;
      if (val is int) return val;
      return int.tryParse(val.toString()) ?? 0;
    }

    UserModel? parseOtherUser(Map<String, dynamic> j) {
      if (j['other_user'] != null && j['other_user'] is Map) {
        return UserModel.fromJson(j['other_user']);
      }
      if (j['user_id'] != null) {
        return UserModel.fromJson({
          'id': j['user_id'],
          'uid': '',
          'name': j['name'] ?? '',
          'username': j['username'] ?? '',
          'email': '',
          'whatsapp': null,
          'gender': null,
          'city': null,
          'photo': j['photo'] ?? j['other_user_photo'],
          'favorite_sport':
              j['favorite_sport'] ?? j['other_user_favorite_sport'],
          'status': j['status'],
          'last_seen': null,
          'created_at': null,
        });
      }
      return null;
    }

    return ChatModel(
      id: safeParse(json['id']),
      senderId: safeParse(json['sender_id']),
      receiverId: safeParse(json['receiver_id']),
      lastMessage: json['last_message'],
      lastTime: json['last_time'],
      otherUser: parseOtherUser(json),
      unreadCount: safeParse(json['unread_count']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sender_id': senderId,
      'receiver_id': receiverId,
      'last_message': lastMessage,
      'last_time': lastTime,
      'other_user': otherUser?.toJson(),
      'unread_count': unreadCount,
    };
  }

  int? get otherUserId => otherUser?.id;
  String get otherUserName => otherUser?.name ?? '';
  String? get otherUserPhotoUrl => otherUser?.photo;
  bool get otherUserIsOnline => otherUser?.status == 'online';
  String? get lastMessageTime => lastTime;

  ChatModel copyWith({
    int? id,
    int? senderId,
    int? receiverId,
    String? lastMessage,
    String? lastTime,
    UserModel? otherUser,
    int? unreadCount,
  }) {
    return ChatModel(
      id: id ?? this.id,
      senderId: senderId ?? this.senderId,
      receiverId: receiverId ?? this.receiverId,
      lastMessage: lastMessage ?? this.lastMessage,
      lastTime: lastTime ?? this.lastTime,
      otherUser: otherUser ?? this.otherUser,
      unreadCount: unreadCount ?? this.unreadCount,
    );
  }
}
