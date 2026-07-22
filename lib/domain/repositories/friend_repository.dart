import 'package:social_haven/domain/entities/friend_request_entity.dart';
import 'package:social_haven/domain/entities/user_entity.dart';

abstract class FriendRepository {
  Future<void> sendFriendRequest(int receiverId);
  Future<void> handleFriendRequest(int requestId, String action);
  Future<List<UserEntity>> getFriends();
  Future<Map<String, List<FriendRequestEntity>>> getFriendRequests();
  Future<void> unfriend(int friendId);
}
