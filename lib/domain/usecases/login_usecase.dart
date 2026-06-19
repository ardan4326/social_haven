import 'package:social_haven/domain/repositories/auth_repository.dart';

class LoginUseCase {
  final AuthRepository _authRepository;

  LoginUseCase(this._authRepository);

  Future<Map<String, dynamic>> call({
    required String email,
    required String password,
    bool rememberMe = false,
  }) {
    return _authRepository.login(email, password, rememberMe);
  }
}
