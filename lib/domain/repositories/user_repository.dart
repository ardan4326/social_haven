import 'dart:io';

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
    File? photoFile,
    List<int>? photoBytes,
    String? photoFileName,
    List<int>? coverPhotoBytes,
    String? coverPhotoFileName,
    String? bio,
  });
  Future<List<UserEntity>> searchUsers(String query);
}
