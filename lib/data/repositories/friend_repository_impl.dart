import 'package:social_haven/core/network/api_client.dart';
import 'package:social_haven/data/datasources/friend_datasource.dart';
import 'package:social_haven/data/datasources/user_datasource.dart';
import 'package:social_haven/data/models/friend_request_model.dart';
import 'package:social_haven/data/models/user_model.dart';
import 'package:social_haven/domain/entities/friend_request_entity.dart';
import 'package:social_haven/domain/entities/user_entity.dart';
import 'package:social_haven/domain/repositories/friend_repository.dart';

class FriendRepositoryImpl implements FriendRepository {
  final FriendDatasource _friendDatasource;
  final UserDatasource _userDatasource;

  FriendRepositoryImpl({FriendDatasource? friendDatasource})
    : _friendDatasource =
          friendDatasource ?? FriendDatasource(ApiClient.instance),
      _userDatasource = UserDatasource(ApiClient.instance);

  @override
  Future<void> sendFriendRequest(int receiverId) async {
    await _friendDatasource.sendFriendRequest(receiverId);
  }

  @override
  Future<void> handleFriendRequest(int requestId, String action) async {
    await _friendDatasource.handleFriendRequest(requestId, action);
  }

  @override
  Future<List<UserEntity>> getFriends() async {
    final models = await _friendDatasource.getFriends();
    return models.map(_toUserEntity).toList();
  }

  @override
  Future<Map<String, List<FriendRequestEntity>>> getFriendRequests() async {
    final models = await _friendDatasource.getFriendRequests();
    return {
      'incoming':
          models['incoming']?.map(_toFriendRequestEntity).toList() ?? [],
      'outgoing':
          models['outgoing']?.map(_toFriendRequestEntity).toList() ?? [],
    };
  }

  Future<List<UserEntity>> searchUsers(String query) async {
    final models = await _userDatasource.searchUsers(query);
    return models.map(_toUserEntity).toList();
  }

  UserEntity _toUserEntity(UserModel model) {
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

  FriendRequestEntity _toFriendRequestEntity(FriendRequestModel model) {
    return FriendRequestEntity(
      id: model.id,
      senderId: model.senderId,
      receiverId: model.receiverId,
      status: model.status,
      sender: model.sender != null ? _toUserEntity(model.sender!) : null,
      receiver: model.receiver != null ? _toUserEntity(model.receiver!) : null,
      createdAt: model.createdAt,
    );
  }
}
