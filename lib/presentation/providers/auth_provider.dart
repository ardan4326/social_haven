import 'dart:io';

import 'package:social_haven/data/models/user_model.dart';
import 'package:social_haven/data/repositories/auth_repository_impl.dart';
import 'package:social_haven/presentation/providers/base_provider.dart';

class AuthProvider extends BaseProvider {
  final AuthRepositoryImpl _authRepository;

  bool _isLoggedIn = false;
  UserModel? _user;
  String? _token;

  AuthProvider({AuthRepositoryImpl? authRepository})
    : _authRepository = authRepository ?? AuthRepositoryImpl();

  bool get isLoggedIn => _isLoggedIn;
  UserModel? get user => _user;
  String? get token => _token;

  Future<void> login(String email, String password) async {
    setLoading(true);
    clearError();

    try {
      final result = await _authRepository.login(email, password);

      final token = result['token'] as String?;
      if (token == null || token.isEmpty) {
        throw Exception('Token login tidak ditemukan');
      }

      _token = token;
      _user = UserModel.fromJson(result['user'] as Map<String, dynamic>);
      _isLoggedIn = true;
      clearError();
    } catch (e) {
      String message;
      final errStr = e.toString();
      if (errStr.contains('password salah') || errStr.contains('wrong password') || errStr.contains('Invalid login credentials')) {
        message = 'Email atau password salah. Silakan coba lagi.';
      } else if (errStr.contains('Email belum dikonfirmasi') || errStr.contains('Email not confirmed')) {
        message = 'Email belum dikonfirmasi. Silakan cek inbox email Anda.';
      } else if (errStr.contains('Email belum terdaftar') || errStr.contains('User not found')) {
        message = 'Email belum terdaftar. Silakan daftar terlebih dahulu.';
      } else {
        message = errStr.replaceFirst('Exception: ', '').isNotEmpty ? errStr.replaceFirst('Exception: ', '') : 'Gagal masuk. Silakan coba lagi.';
      }
      setError(message);
      _isLoggedIn = false;
      _user = null;
      _token = null;
    } catch (e) {
      setError(e.toString().replaceFirst('Exception: ', ''));
      _isLoggedIn = false;
      _user = null;
      _token = null;
    } finally {
      setLoading(false);
    }
  }

  Future<void> register({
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
    setLoading(true);
    clearError();
    notifyListeners();

    try {
      final result = await _authRepository.register(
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

      final token = result['token'] as String?;
      if (token == null || token.isEmpty) {
        throw Exception('Token registrasi tidak ditemukan');
      }

      _token = token;
      _user = UserModel.fromJson(result['user'] as Map<String, dynamic>);
      _isLoggedIn = true;
      clearError();
    } catch (e) {
      setError(e.toString().replaceFirst('Exception: ', ''));
      _isLoggedIn = false;
      _user = null;
      _token = null;
    } finally {
      setLoading(false);
      notifyListeners();
    }
  }

  Future<void> logout() async {
    setLoading(true);
    notifyListeners();

    try {
      await _authRepository.logout();
    } catch (_) {}

    _token = null;
    _user = null;
    _isLoggedIn = false;
    clearError();
    setLoading(false);
    notifyListeners();
  }

  Future<void> checkAuthStatus() async {
    setLoading(true);
    notifyListeners();

    try {
      if (!_authRepository.isSignedIn) {
        _isLoggedIn = false;
        _user = null;
        _token = null;
        setLoading(false);
        return;
      }

      final userEntity = await _authRepository.checkToken();

      _token = userEntity.uid;
      _user = UserModel.fromEntity(userEntity);
      _isLoggedIn = true;
      clearError();
    } catch (_) {
      _token = null;
      _user = null;
      _isLoggedIn = false;
    } finally {
      setLoading(false);
      notifyListeners();
    }
  }

  Future<void> forgotPassword(String email) async {
    setLoading(true);
    clearError();
    notifyListeners();

    try {
      await _authRepository.forgotPassword(email);
      clearError();
    } catch (e) {
      setError(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      setLoading(false);
      notifyListeners();
    }
  }

  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
    required String confirmPassword,
  }) async {
    setLoading(true);
    clearError();
    notifyListeners();

    try {
      await _authRepository.resetPassword(
        email,
        code,
        newPassword,
        confirmPassword,
      );
      clearError();
    } catch (e) {
      setError(e.toString());
    } finally {
      setLoading(false);
      notifyListeners();
    }
  }
}
