import 'dart:io';

// No material imports needed in provider

import 'package:social_haven/data/models/user_model.dart';
import 'package:social_haven/data/repositories/user_repository_impl.dart';
import 'package:social_haven/presentation/providers/base_provider.dart';

class ProfileProvider extends BaseProvider {
  final UserRepositoryImpl _userRepository;

  UserModel? _profile;
  int _friendCount = 0;
  int _eventCount = 0;
  bool _isFriend = false;
  String? _friendRequestStatus;

  ProfileProvider({UserRepositoryImpl? userRepository})
    : _userRepository = userRepository ?? UserRepositoryImpl();

  UserModel? get profile => _profile;
  int get friendCount => _friendCount;
  int get eventCount => _eventCount;
  bool get isFriend => _isFriend;
  String? get friendRequestStatus => _friendRequestStatus;
  Future<void> loadProfile({int? userId}) async {
    setLoading(true);
    clearError();
    notifyListeners();

    try {
      final result = await _userRepository.getProfile(userId: userId);

      _profile = UserModel.fromEntity(result);
      _friendCount = result.friendCount > 0 ? result.friendCount : 0;
      _eventCount = result.eventCount > 0 ? result.eventCount : 0;
      _isFriend = false;
      _friendRequestStatus = null;
      clearError();
    } catch (e) {
      setError(e.toString());
    } finally {
      setLoading(false);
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
    String? bio,
  }) async {
    setLoading(true);
    clearError();
    notifyListeners();

    try {
      final user = await _userRepository.updateProfile(
        name: name,
        username: username,
        whatsapp: whatsapp,
        gender: gender,
        city: city,
        favoriteSport: favoriteSport,
        bio: bio,
      );
      _profile = UserModel.fromEntity(user);
      clearError();
    } catch (e) {
      setError(e.toString());
      rethrow;
    } finally {
      setLoading(false);
      notifyListeners();
    }
  }

  Future<void> updatePhoto(File photo) async {
    setLoading(true);
    clearError();
    notifyListeners();

    try {
      final user = await _userRepository.updateProfile(photoFile: photo);
      _profile = UserModel.fromEntity(user);
      clearError();
    } catch (e) {
      setError(e.toString());
      rethrow;
    } finally {
      setLoading(false);
      notifyListeners();
    }
  }

  Future<void> updatePhotoBytes(List<int> bytes, {String? fileName}) async {
    setLoading(true);
    clearError();
    notifyListeners();

    try {
      final user = await _userRepository.updateProfile(
        photoBytes: bytes,
        photoFileName: fileName,
      );
      _profile = UserModel.fromEntity(user);
      clearError();
    } catch (e) {
      setError(e.toString());
      rethrow;
    } finally {
      setLoading(false);
      notifyListeners();
    }
  }

  Future<void> updateCoverPhotoBytes(List<int> bytes, {String? fileName}) async {
    setLoading(true);
    clearError();
    notifyListeners();

    try {
      final user = await _userRepository.updateProfile(
        coverPhotoBytes: bytes,
        coverPhotoFileName: fileName,
      );
      _profile = UserModel.fromEntity(user);
      clearError();
    } catch (e) {
      setError(e.toString());
      rethrow;
    } finally {
      setLoading(false);
      notifyListeners();
    }
  }
}
