import 'package:social_haven/domain/entities/user_entity.dart';

class ChatEntity {
  final int id;
  final int senderId;
  final int receiverId;
  final String? lastMessage;
  final String? lastTime;
  final UserEntity? otherUser;
  final int unreadCount;

  ChatEntity({
    required this.id,
    required this.senderId,
    required this.receiverId,
    this.lastMessage,
    this.lastTime,
    this.otherUser,
    this.unreadCount = 0,
  });
}
