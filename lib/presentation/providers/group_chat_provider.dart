import 'dart:async';
import 'package:social_haven/data/datasources/firebase/firebase_firestore_datasource.dart';
import 'package:social_haven/data/models/group_chat_model.dart';
import 'package:social_haven/data/models/message_model.dart';
import 'package:social_haven/presentation/providers/base_provider.dart';

class GroupChatProvider extends BaseProvider {
  final FirebaseFirestoreDatasource _firestoreDatasource;

  GroupChatProvider({FirebaseFirestoreDatasource? firestoreDatasource})
      : _firestoreDatasource = firestoreDatasource ?? FirebaseFirestoreDatasource();

  List<GroupChatModel> _groups = [];
  List<GroupChatModel> get groups => _groups;

  List<GroupChatModel> _publicGroups = [];
  List<GroupChatModel> get publicGroups => _publicGroups;

  List<MessageModel> _messages = [];
  List<MessageModel> get messages => _messages;

  List<Map<String, dynamic>> _joinRequests = [];
  List<Map<String, dynamic>> get joinRequests => _joinRequests;

  StreamSubscription<List<MessageModel>>? _messagesSub;

  Future<void> loadGroups(int userId) async {
    setLoading(true);
    clearError();
    try {
      _groups = await _firestoreDatasource.getGroupChats(userId);
      clearError();
    } catch (e) {
      setError(e.toString());
    } finally {
      setLoading(false);
      notifyListeners();
    }
  }

  Future<void> loadPublicGroups() async {
    setLoading(true);
    clearError();
    try {
      _publicGroups = await _firestoreDatasource.getPublicGroups();
      clearError();
    } catch (e) {
      setError(e.toString());
    } finally {
      setLoading(false);
      notifyListeners();
    }
  }

  Future<GroupChatModel> createGroup({
    required String name,
    required String? sportType,
    required int creatorId,
    required String creatorName,
    required List<int> memberIds,
    bool isPublic = false,
    String joinMode = 'direct',
  }) async {
    setLoading(true);
    clearError();
    try {
      final group = await _firestoreDatasource.createGroupChat(
        name: name,
        sportType: sportType,
        creatorId: creatorId,
        creatorName: creatorName,
        memberIds: memberIds,
        isPublic: isPublic,
        joinMode: joinMode,
      );
      _groups.insert(0, group);
      clearError();
      notifyListeners();
      return group;
    } catch (e) {
      setError(e.toString());
      rethrow;
    } finally {
      setLoading(false);
      notifyListeners();
    }
  }

  void subscribeMessages(int groupId) {
    _messagesSub?.cancel();
    _messagesSub = _firestoreDatasource
        .streamGroupMessages(groupId)
        .listen(
      (msgs) {
        _messages = msgs;
        notifyListeners();
      },
      onError: (_) {},
    );
  }

  void unsubscribeMessages() {
    _messagesSub?.cancel();
    _messagesSub = null;
    _messages = [];
  }

  Future<void> sendMessage(
    int groupId,
    int senderId, {
    String? text,
    String? image,
  }) async {
    try {
      await _firestoreDatasource.sendGroupMessage(
        groupId,
        senderId,
        text: text,
        image: image,
      );
    } catch (e) {
      setError(e.toString());
    }
  }

  Future<void> joinGroup(int groupId, int userId) async {
    try {
      await _firestoreDatasource.joinGroup(groupId, userId);
      await loadGroups(userId);
    } catch (e) {
      setError(e.toString());
    }
  }

  Future<void> leaveGroup(int groupId, int userId) async {
    try {
      await _firestoreDatasource.leaveGroup(groupId, userId);
      _groups.removeWhere((g) => g.id == groupId);
      notifyListeners();
    } catch (e) {
      setError(e.toString());
    }
  }

  Future<void> deleteGroup(int groupId) async {
    try {
      await _firestoreDatasource.deleteGroup(groupId);
      _groups.removeWhere((g) => g.id == groupId);
      notifyListeners();
    } catch (e) {
      setError(e.toString());
    }
  }

  // ─── Community Methods ────────────────────────────────────────

  Future<bool> hasPendingRequest(int groupId, int userId) async {
    return await _firestoreDatasource.hasPendingRequest(groupId, userId);
  }

  Future<void> joinGroupDirectly(int groupId, int userId) async {
    try {
      await _firestoreDatasource.joinGroupDirectly(groupId, userId);
      await loadGroups(userId);
      _publicGroups.removeWhere((g) => g.id == groupId);
      notifyListeners();
    } catch (e) {
      setError(e.toString());
    }
  }

  Future<void> requestJoinGroup(
    int groupId,
    int userId,
    String userName,
  ) async {
    try {
      await _firestoreDatasource.requestJoinGroup(groupId, userId, userName);
      notifyListeners();
    } catch (e) {
      setError(e.toString());
    }
  }

  Future<void> loadJoinRequests(int groupId) async {
    try {
      _joinRequests = await _firestoreDatasource.getJoinRequests(groupId);
      notifyListeners();
    } catch (e) {
      setError(e.toString());
    }
  }

  Future<void> approveJoinRequest(int groupId, int userId) async {
    try {
      await _firestoreDatasource.approveJoinRequest(groupId, userId);
      _joinRequests.removeWhere(
        (r) => r['group_id'] == groupId && r['user_id'] == userId,
      );
      notifyListeners();
    } catch (e) {
      setError(e.toString());
    }
  }

  Future<void> rejectJoinRequest(int groupId, int userId) async {
    try {
      await _firestoreDatasource.rejectJoinRequest(groupId, userId);
      _joinRequests.removeWhere(
        (r) => r['group_id'] == groupId && r['user_id'] == userId,
      );
      notifyListeners();
    } catch (e) {
      setError(e.toString());
    }
  }

  @override
  void dispose() {
    _messagesSub?.cancel();
    super.dispose();
  }
}
