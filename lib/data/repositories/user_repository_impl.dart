import 'package:social_haven/core/network/api_client.dart';
import 'package:social_haven/data/datasources/user_datasource.dart';
import 'package:social_haven/data/models/user_model.dart';
import 'package:social_haven/domain/entities/user_entity.dart';
import 'package:social_haven/domain/repositories/user_repository.dart';

class UserRepositoryImpl implements UserRepository {
  final UserDatasource _userDatasource;

  UserRepositoryImpl({UserDatasource? userDatasource})
      : _userDatasource = userDatasource ?? UserDatasource(ApiClient.instance);

  @override
  Future<UserEntity> getProfile({int? userId}) async {
    final model = await _userDatasource.getProfile(userId: userId);
    return _toEntity(model);
  }

  @override
  Future<UserEntity> updateProfile({
    String? name,
    String? username,
    String? whatsapp,
    String? gender,
    String? city,
    String? favoriteSport,
    Object? photoFile,
  }) async {
    final model = await _userDatasource.updateProfile(
      name: name,
      username: username,
      whatsapp: whatsapp,
      gender: gender,
      city: city,
      favoriteSport: favoriteSport,
      photoFile: photoFile,
    );
    return _toEntity(model);
  }

  @override
  Future<List<UserEntity>> searchUsers(String query) async {
    final models = await _userDatasource.searchUsers(query);
    return models.map(_toEntity).toList();
  }

  UserEntity _toEntity(UserModel model) {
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
      friendCount: model.friendCount,
      eventCount: model.eventCount,
      latitude: model.latitude,
      longitude: model.longitude,
      distance: model.distance,
    );
  }

  @override
  Future<List<UserEntity>> getNearbyUsers({
    required double lat,
    required double lng,
    double radius = 50,
    String? sportType,
    int limit = 20,
  }) async {
    final models = await _userDatasource.getNearbyUsers(
      lat: lat,
      lng: lng,
      radius: radius,
      sportType: sportType,
      limit: limit,
    );
    return models.map(_toEntity).toList();
  }

  @override
  Future<void> updateLocation({
    required double latitude,
    required double longitude,
  }) async {
    await _userDatasource.updateLocation(
      latitude: latitude,
      longitude: longitude,
    );
  }
}
