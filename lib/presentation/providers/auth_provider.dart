import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:social_haven/data/models/user_model.dart';
import 'package:social_haven/data/repositories/auth_repository_impl.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepositoryImpl _authRepository;

  bool _isLoading = false;
  bool _isLoggedIn = false;
  UserModel? _user;
  String? _token;
  String? _errorMessage;
  bool _rememberMe = false;

  AuthProvider({AuthRepositoryImpl? authRepository})
    : _authRepository = authRepository ?? AuthRepositoryImpl();

  bool get isLoading => _isLoading;
  bool get isLoggedIn => _isLoggedIn;
  UserModel? get user => _user;
  String? get token => _token;
  String? get errorMessage => _errorMessage;
  bool get rememberMe => _rememberMe;

  void setRememberMe(bool value) {
    _rememberMe = value;
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _authRepository.login(email, password, _rememberMe);

      final token = (result['token'] ?? result['auth_token']) as String?;
      if (token == null || token.isEmpty) {
        throw Exception('Token login tidak ditemukan');
      }

      _token = token;
      _user = UserModel.fromJson(result['user'] as Map<String, dynamic>);
      _isLoggedIn = true;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', _token!);

      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _isLoggedIn = false;
      _user = null;
      _token = null;
    } finally {
      _isLoading = false;
      notifyListeners();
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
    Object? photoFile,
  }) async {
    _isLoading = true;
    _errorMessage = null;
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
      );

      final token = (result['token'] ?? result['auth_token']) as String?;
      if (token == null || token.isEmpty) {
        throw Exception('Token registrasi tidak ditemukan');
      }

      _token = token;
      _user = UserModel.fromJson(result['user'] as Map<String, dynamic>);
      _isLoggedIn = true;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', _token!);

      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _isLoggedIn = false;
      _user = null;
      _token = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _authRepository.logout();
    } catch (_) {}

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');

    _token = null;
    _user = null;
    _isLoggedIn = false;
    _errorMessage = null;
    _isLoading = false;
    notifyListeners();
  }

  Future<void> checkAuthStatus() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final savedToken = prefs.getString('auth_token');

      if (savedToken == null || savedToken.isEmpty) {
        _isLoggedIn = false;
        _user = null;
        _token = null;
        return;
      }

      final user = await _authRepository.checkToken();

      _token = savedToken;
      _user = UserModel.fromEntity(user);
      _isLoggedIn = true;
      _errorMessage = null;
    } catch (e) {
      _token = null;
      _user = null;
      _isLoggedIn = false;

      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('auth_token');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> forgotPassword(String email) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _authRepository.forgotPassword(email);
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
    required String confirmPassword,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _authRepository.resetPassword(
        email,
        code,
        newPassword,
        confirmPassword,
      );
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void setUser(UserModel user) {
    _user = user;
    notifyListeners();
  }
}
