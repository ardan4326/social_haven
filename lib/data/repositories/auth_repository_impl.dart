import 'package:social_haven/core/network/api_client.dart';
import 'package:social_haven/data/datasources/auth_datasource.dart';
import 'package:social_haven/data/models/user_model.dart';
import 'package:social_haven/domain/entities/user_entity.dart';
import 'package:social_haven/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthDatasource _authDatasource;

  AuthRepositoryImpl({AuthDatasource? authDatasource})
      : _authDatasource = authDatasource ?? AuthDatasource(ApiClient.instance);

  @override
  Future<Map<String, dynamic>> login(
    String email,
    String password,
    bool rememberMe,
  ) async {
    return await _authDatasource.login(email, password, rememberMe);
  }

  @override
  Future<Map<String, dynamic>> register({
    required String name,
    required String username,
    required String email,
    required String password,
    required String confirmPassword,
    required String whatsapp,
    required String gender,
    required String city,
    Object? photoFile,
  }) async {
    return await _authDatasource.register(
      name: name,
      username: username,
      email: email,
      password: password,
      confirmPassword: confirmPassword,
      whatsapp: whatsapp,
      gender: gender,
      city: city,
      photoFile: photoFile,
    );
  }

  @override
  Future<void> logout() async {
    await _authDatasource.logout();
  }

  @override
  Future<UserEntity> checkToken() async {
    final model = await _authDatasource.checkToken();
    return _toEntity(model);
  }

  @override
  Future<void> forgotPassword(String email) async {
    await _authDatasource.forgotPassword(email);
  }

  @override
  Future<void> resetPassword(
    String email,
    String code,
    String newPassword,
    String confirmPassword,
  ) async {
    await _authDatasource.resetPassword(
      email,
      code,
      newPassword,
      confirmPassword,
    );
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
    );
  }
}
