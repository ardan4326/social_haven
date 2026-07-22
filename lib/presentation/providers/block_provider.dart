import 'package:social_haven/data/datasources/firebase/firebase_firestore_datasource.dart';
import 'package:social_haven/presentation/providers/base_provider.dart';

class BlockProvider extends BaseProvider {
  final FirebaseFirestoreDatasource _firestoreDatasource;

  BlockProvider({FirebaseFirestoreDatasource? firestoreDatasource})
      : _firestoreDatasource = firestoreDatasource ?? FirebaseFirestoreDatasource();

  List<int> _blockedIds = [];
  List<int> get blockedIds => _blockedIds;

  Future<void> loadBlockedUsers(int userId) async {
    try {
      _blockedIds = await _firestoreDatasource.getBlockedUserIds(userId);
      notifyListeners();
    } catch (e) {
      setError(e.toString());
    }
  }

  bool isBlocked(int userId) => _blockedIds.contains(userId);

  Future<void> blockUser(int blockerId, int blockedId) async {
    setLoading(true);
    clearError();
    try {
      await _firestoreDatasource.blockUser(blockerId, blockedId);
      _blockedIds.add(blockedId);
      clearError();
    } catch (e) {
      setError(e.toString());
    } finally {
      setLoading(false);
      notifyListeners();
    }
  }

  Future<void> unblockUser(int blockerId, int blockedId) async {
    setLoading(true);
    clearError();
    try {
      await _firestoreDatasource.unblockUser(blockerId, blockedId);
      _blockedIds.remove(blockedId);
      clearError();
    } catch (e) {
      setError(e.toString());
    } finally {
      setLoading(false);
      notifyListeners();
    }
  }

  Future<void> reportUser({
    required int reporterId,
    required String reporterName,
    required int reportedId,
    required String reason,
    String? description,
  }) async {
    setLoading(true);
    clearError();
    try {
      await _firestoreDatasource.reportUser(
        reporterId: reporterId,
        reporterName: reporterName,
        reportedId: reportedId,
        reason: reason,
        description: description,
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
