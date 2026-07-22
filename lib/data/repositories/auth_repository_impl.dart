import 'dart:io';
import 'package:social_haven/data/datasources/firebase/firebase_auth_datasource.dart';
import 'package:social_haven/data/models/user_model.dart';
import 'package:social_haven/domain/entities/user_entity.dart';
import 'package:social_haven/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final FirebaseAuthDatasource _authDatasource;

  AuthRepositoryImpl({FirebaseAuthDatasource? authDatasource})
    : _authDatasource = authDatasource ?? FirebaseAuthDatasource();

  @override
  bool get isSignedIn => _authDatasource.currentFirebaseUser != null;

  @override
  Future<Map<String, dynamic>> login(String email, String password) async {
    return await _authDatasource.login(email, password);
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
    File? photoFile,
    List<int>? photoBytes,
    String? photoFileName,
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
      photoBytes: photoBytes,
      photoFileName: photoFileName,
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
    );
  }
}
