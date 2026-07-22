import 'package:social_haven/domain/entities/user_entity.dart';

class FriendRequestEntity {
  final int id;
  final int senderId;
  final int receiverId;
  final String? status;
  final UserEntity? sender;
  final UserEntity? receiver;
  final String? createdAt;

  FriendRequestEntity({
    required this.id,
    required this.senderId,
    required this.receiverId,
    this.status,
    this.sender,
    this.receiver,
    this.createdAt,
  });
}
