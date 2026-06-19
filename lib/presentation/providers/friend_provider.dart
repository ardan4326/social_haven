import 'package:flutter/material.dart';

import 'package:social_haven/data/models/friend_request_model.dart';
import 'package:social_haven/data/models/user_model.dart';
import 'package:social_haven/data/repositories/friend_repository_impl.dart';

class FriendProvider extends ChangeNotifier {
  final FriendRepositoryImpl _friendRepository;

  bool _isLoading = false;
  List<UserModel> _friends = [];
  List<FriendRequestModel> _incomingRequests = [];
  List<FriendRequestModel> _outgoingRequests = [];
  List<UserModel> _searchResults = [];
  String? _errorMessage;

  FriendProvider({FriendRepositoryImpl? friendRepository})
    : _friendRepository = friendRepository ?? FriendRepositoryImpl();

  bool get isLoading => _isLoading;
  List<UserModel> get friends => _friends;
  List<FriendRequestModel> get incomingRequests => _incomingRequests;
  List<FriendRequestModel> get outgoingRequests => _outgoingRequests;
  List<UserModel> get searchResults => _searchResults;
  String? get errorMessage => _errorMessage;

  List<FriendRequestModel> get friendRequests => [
    ..._incomingRequests,
    ..._outgoingRequests,
  ];

  Future<void> loadFriends() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _friends = (await _friendRepository.getFriends())
          .map((e) => UserModel.fromEntity(e))
          .toList();
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadFriendRequests() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _friendRepository.getFriendRequests();

      _incomingRequests = (result['incoming'] ?? [])
          .map((e) => FriendRequestModel.fromEntity(e))
          .toList();
      _outgoingRequests = (result['outgoing'] ?? [])
          .map((e) => FriendRequestModel.fromEntity(e))
          .toList();
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> sendFriendRequest(int userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _friendRepository.sendFriendRequest(userId);
      await loadFriendRequests();
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> acceptFriendRequest(int requestId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _friendRepository.handleFriendRequest(requestId, 'accepted');
      await Future.wait([loadFriends(), loadFriendRequests()]);
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> rejectFriendRequest(int requestId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _friendRepository.handleFriendRequest(requestId, 'rejected');
      await loadFriendRequests();
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearSearchResults() {
    _searchResults = [];
    notifyListeners();
  }

  Future<List<UserModel>> searchUsers(String query) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final users = (await _friendRepository.searchUsers(
        query,
      )).map((e) => UserModel.fromEntity(e)).toList();
      _searchResults = users;
      _errorMessage = null;
      return users;
    } catch (e) {
      _searchResults = [];
      _errorMessage = e.toString();
      notifyListeners();
      return [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
