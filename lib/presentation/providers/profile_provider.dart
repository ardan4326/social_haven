import 'package:flutter/material.dart';

import 'package:social_haven/data/models/user_model.dart';
import 'package:social_haven/data/repositories/user_repository_impl.dart';

class ProfileProvider extends ChangeNotifier {
  final UserRepositoryImpl _userRepository;

  bool _isLoading = false;
  UserModel? _profile;
  int _friendCount = 0;
  int _eventCount = 0;
  bool _isFriend = false;
  String? _friendRequestStatus;
  String? _errorMessage;

  ProfileProvider({
    UserRepositoryImpl? userRepository,
  }) : _userRepository = userRepository ?? UserRepositoryImpl();

  bool get isLoading => _isLoading;
  UserModel? get profile => _profile;
  int get friendCount => _friendCount;
  int get eventCount => _eventCount;
  bool get isFriend => _isFriend;
  String? get friendRequestStatus => _friendRequestStatus;
  String? get errorMessage => _errorMessage;

  Future<void> loadProfile({int? userId}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _userRepository.getProfile(userId: userId);

      _profile = UserModel.fromEntity(result);
      _friendCount = result.friendCount ?? 0;
      _eventCount = result.eventCount ?? 0;
      _isFriend = false;
      _friendRequestStatus = null;
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
      _profile = null;
      _friendCount = 0;
      _eventCount = 0;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateProfile({
    String? name,
    String? username,
    String? whatsapp,
    String? gender,
    String? city,
    String? favoriteSport,
    Object? photoFile,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final user = await _userRepository.updateProfile(
        name: name,
        username: username,
        whatsapp: whatsapp,
        gender: gender,
        city: city,
        favoriteSport: favoriteSport,
        photoFile: photoFile,
      );

      _profile = UserModel.fromEntity(user);
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updatePhoto(Object photo) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Ensure we send required fields (some backend validations require name/username)
      if (_profile == null) {
        final fetched = await _userRepository.getProfile();
        _profile = UserModel.fromEntity(fetched);
      }
      final user = await _userRepository.updateProfile(
        name: _profile?.name,
        username: _profile?.username,
        photoFile: photo,
      );
      _profile = UserModel.fromEntity(user);
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
