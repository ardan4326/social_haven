// No material imports needed in provider

import 'package:social_haven/data/models/friend_request_model.dart';
import 'package:social_haven/data/models/user_model.dart';
import 'package:social_haven/data/repositories/friend_repository_impl.dart';
import 'package:social_haven/presentation/providers/base_provider.dart';

class FriendProvider extends BaseProvider {
  final FriendRepositoryImpl _friendRepository;

  List<UserModel> _friends = [];
  List<FriendRequestModel> _incomingRequests = [];
  List<FriendRequestModel> _outgoingRequests = [];
  List<UserModel> _searchResults = [];

  FriendProvider({FriendRepositoryImpl? friendRepository})
    : _friendRepository = friendRepository ?? FriendRepositoryImpl();

  List<UserModel> get friends => _friends;
  List<FriendRequestModel> get incomingRequests => _incomingRequests;
  List<FriendRequestModel> get outgoingRequests => _outgoingRequests;
  List<UserModel> get searchResults => _searchResults;
  bool get isUnauthorized =>
      errorMessage != null && errorMessage!.toLowerCase().contains('unauthor');

  List<FriendRequestModel> get friendRequests => [
    ..._incomingRequests,
    ..._outgoingRequests,
  ];

  void reset() {
    _friends = [];
    _incomingRequests = [];
    _outgoingRequests = [];
    _searchResults = [];
    clearError();
    setLoading(false);
    notifyListeners();
  }

  Future<void> loadFriends() async {
    setLoading(true);
    clearError();
    notifyListeners();

    try {
      _friends = (await _friendRepository.getFriends())
          .map((e) => UserModel.fromEntity(e))
          .toList();
      clearError();
    } catch (e) {
      setError(e.toString());
    } finally {
      setLoading(false);
      notifyListeners();
    }
  }

  Future<void> loadFriendRequests() async {
    setLoading(true);
    clearError();
    notifyListeners();

    try {
      final result = await _friendRepository.getFriendRequests();

      _incomingRequests = (result['incoming'] ?? [])
          .map((e) => FriendRequestModel.fromEntity(e))
          .toList();
      _outgoingRequests = (result['outgoing'] ?? [])
          .map((e) => FriendRequestModel.fromEntity(e))
          .toList();
      clearError();
    } catch (e) {
      _incomingRequests = [];
      _outgoingRequests = [];
      setError(e.toString());
    } finally {
      setLoading(false);
      notifyListeners();
    }
  }

  Future<void> sendFriendRequest(int userId, {UserModel? user}) async {
    setLoading(true);
    clearError();
    notifyListeners();

    // optimistic UI: add temporary outgoing request so sender sees it immediately
    final int tempId = -DateTime.now().millisecondsSinceEpoch;
    FriendRequestModel? tempRequest;
    if (user != null) {
      tempRequest = FriendRequestModel(
        id: tempId,
        senderId: 0,
        receiverId: userId,
        status: 'pending',
        sender: null,
        receiver: user,
        createdAt: DateTime.now().toIso8601String(),
      );
      _outgoingRequests.insert(0, tempRequest);
      notifyListeners();
    }

    try {
      await _friendRepository.sendFriendRequest(userId);
      // refresh from server to get canonical data
      await loadFriendRequests();
      clearError();
    } catch (e) {
      // remove optimistic entry if present
      if (tempRequest != null) {
        _outgoingRequests.removeWhere((r) => r.id == tempId);
      }
      setError(e.toString());
    } finally {
      setLoading(false);
      notifyListeners();
    }
  }

  Future<void> acceptFriendRequest(int requestId) async {
    setLoading(true);
    clearError();
    notifyListeners();

    try {
      await _friendRepository.handleFriendRequest(requestId, 'accepted');
      await Future.wait([loadFriends(), loadFriendRequests()]);
      clearError();
    } catch (e) {
      setError(e.toString());
    } finally {
      setLoading(false);
      notifyListeners();
    }
  }

  Future<void> unfriend(int friendId) async {
    setLoading(true);
    clearError();
    notifyListeners();

    try {
      await _friendRepository.unfriend(friendId);
      _friends.removeWhere((f) => f.id == friendId);
      clearError();
    } catch (e) {
      setError(e.toString());
    } finally {
      setLoading(false);
      notifyListeners();
    }
  }

  Future<void> rejectFriendRequest(int requestId) async {
    setLoading(true);
    clearError();
    notifyListeners();

    try {
      await _friendRepository.handleFriendRequest(requestId, 'rejected');
      await loadFriendRequests();
      clearError();
    } catch (e) {
      setError(e.toString());
    } finally {
      setLoading(false);
      notifyListeners();
    }
  }

  void clearSearchResults() {
    _searchResults = [];
    notifyListeners();
  }

  Future<List<UserModel>> searchUsers(String query) async {
    setLoading(true);
    clearError();
    notifyListeners();

    try {
      final users = (await _friendRepository.searchUsers(
        query,
      )).map((e) => UserModel.fromEntity(e)).toList();
      _searchResults = users;
      clearError();
      return users;
    } catch (e) {
      _searchResults = [];
      setError(e.toString());
      notifyListeners();
      return [];
    } finally {
      setLoading(false);
      notifyListeners();
    }
  }
}
