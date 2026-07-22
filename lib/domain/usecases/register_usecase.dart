import 'dart:io';
import 'package:social_haven/domain/repositories/auth_repository.dart';

class RegisterUseCase {
  final AuthRepository _authRepository;

  RegisterUseCase(this._authRepository);

  Future<Map<String, dynamic>> call({
    required String name,
    required String username,
    required String email,
    required String password,
    required String confirmPassword,
    required String whatsapp,
    required String gender,
    required String city,
    File? photoFile,
  }) {
    return _authRepository.register(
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
}
