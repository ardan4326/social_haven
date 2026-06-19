import 'package:social_haven/domain/entities/user_entity.dart';

abstract class UserRepository {
  Future<UserEntity> getProfile({int? userId});
  Future<UserEntity> updateProfile({
    String? name,
    String? username,
    String? whatsapp,
    String? gender,
    String? city,
    String? favoriteSport,
    Object? photoFile,
  });
  Future<List<UserEntity>> searchUsers(String query);
  Future<List<UserEntity>> getNearbyUsers({
    required double lat,
    required double lng,
    double radius = 50,
    String? sportType,
    int limit = 20,
  });
  Future<void> updateLocation({
    required double latitude,
    required double longitude,
  });
}
