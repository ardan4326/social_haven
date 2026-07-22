import 'package:firebase_auth/firebase_auth.dart';
import 'package:social_haven/data/datasources/firebase/firebase_firestore_datasource.dart';
import 'package:social_haven/domain/entities/friend_request_entity.dart';
import 'package:social_haven/domain/entities/user_entity.dart';
import 'package:social_haven/domain/repositories/friend_repository.dart';

class FriendRepositoryImpl implements FriendRepository {
  final FirebaseFirestoreDatasource _firestoreDatasource;

  FriendRepositoryImpl({FirebaseFirestoreDatasource? firestoreDatasource})
    : _firestoreDatasource =
          firestoreDatasource ?? FirebaseFirestoreDatasource();

  Future<int> _getCurrentUserId() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final user = await _firestoreDatasource.getUser(uid);
    return user.id;
  }

  @override
  Future<void> sendFriendRequest(int receiverId) async {
    final senderId = await _getCurrentUserId();
    await _firestoreDatasource.sendFriendRequest(senderId, receiverId);
  }

  @override
  Future<void> handleFriendRequest(int requestId, String action) async {
    await _firestoreDatasource.handleFriendRequest(requestId, action);
  }

  @override
  Future<List<UserEntity>> getFriends() async {
    final userId = await _getCurrentUserId();
    final models = await _firestoreDatasource.getFriends(userId);
    return models.map(_toUserEntity).toList();
  }

  @override
  Future<Map<String, List<FriendRequestEntity>>> getFriendRequests() async {
    final userId = await _getCurrentUserId();
    final models = await _firestoreDatasource.getFriendRequests(userId);
    return {
      'incoming':
          models['incoming']?.map(_toFriendRequestEntity).toList() ?? [],
      'outgoing':
          models['outgoing']?.map(_toFriendRequestEntity).toList() ?? [],
    };
  }

  @override
  Future<void> unfriend(int friendId) async {
    final userId = await _getCurrentUserId();
    await _firestoreDatasource.unfriend(userId, friendId);
  }

  Future<List<UserEntity>> searchUsers(String query) async {
    final models = await _firestoreDatasource.searchUsers(query);
    return models.map(_toUserEntity).toList();
  }

  UserEntity _toUserEntity(dynamic model) {
    return UserEntity(
      id: model.id,
      uid: model.uid,
      name: model.name,
      username: model.username,
      email: model.email,
      whatsapp: model.whatsapp,
      gender: model.gender,
      city: model.city,
      photo: model.photo,
      favoriteSport: model.favoriteSport,
      status: model.status,
      lastSeen: model.lastSeen,
      createdAt: model.createdAt,
    );
  }

  FriendRequestEntity _toFriendRequestEntity(dynamic model) {
    return FriendRequestEntity(
      id: model.id,
      senderId: model.senderId,
      receiverId: model.receiverId,
      status: model.status,
      sender: model.sender != null ? _toUserEntity(model.sender!) : null,
      receiver:
          model.receiver != null ? _toUserEntity(model.receiver!) : null,
      createdAt: model.createdAt,
    );
  }
}
