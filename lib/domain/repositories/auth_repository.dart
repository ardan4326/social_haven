import 'dart:io';

import 'package:social_haven/domain/entities/user_entity.dart';

abstract class AuthRepository {
  bool get isSignedIn;
  Future<Map<String, dynamic>> login(String email, String password);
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
  });
  Future<void> logout();
  Future<UserEntity> checkToken();
  Future<void> forgotPassword(String email);
  Future<void> resetPassword(
    String email,
    String code,
    String newPassword,
    String confirmPassword,
  );
}
