import 'dart:async';
import 'package:social_haven/presentation/providers/base_provider.dart';
import 'package:social_haven/data/repositories/notification_repository_impl.dart';
import 'package:social_haven/data/models/notification_model.dart';

class NotificationProvider extends BaseProvider {
  final NotificationRepositoryImpl _repository;

  List<NotificationModel> _notifications = [];
  StreamSubscription? _subscription;

  NotificationProvider({NotificationRepositoryImpl? repository})
      : _repository = repository ?? NotificationRepositoryImpl();

  List<NotificationModel> get notifications => _notifications;

  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  void _sortNotifications() {
    _notifications.sort((a, b) {
      final aTime = DateTime.tryParse(a.createdAt ?? '');
      final bTime = DateTime.tryParse(b.createdAt ?? '');
      if (aTime == null && bTime == null) return 0;
      if (aTime == null) return 1;
      if (bTime == null) return -1;
      return bTime.compareTo(aTime);
    });
  }

  Future<void> loadNotifications(int userId) async {
    setLoading(true);
    clearError();
    notifyListeners();

    try {
      final entities = await _repository.getNotifications(userId);
      _notifications = entities
          .map((e) => NotificationModel(
                id: e.id,
                userId: e.userId,
                senderId: e.senderId,
                type: e.type,
                title: e.title,
                body: e.body,
                isRead: e.isRead,
                createdAt: e.createdAt,
                eventId: e.eventId,
                senderName: e.senderName,
              ))
          .toList();
      _sortNotifications();
      clearError();
    } catch (e) {
      setError(e.toString());
      _notifications = [];
    } finally {
      setLoading(false);
      notifyListeners();
    }
  }

  void listenToNotifications(int userId) {
    _subscription?.cancel();
    _subscription = _repository.streamNotifications(userId).listen(
      (entities) {
        _notifications = entities
            .map((e) => NotificationModel(
                  id: e.id,
                  userId: e.userId,
                  senderId: e.senderId,
                  type: e.type,
                  title: e.title,
                  body: e.body,
                  isRead: e.isRead,
                  createdAt: e.createdAt,
                  eventId: e.eventId,
                  senderName: e.senderName,
                ))
            .toList();
        _sortNotifications();
        notifyListeners();
      },
      onError: (e) {
        setError(e.toString());
      },
    );
  }

  Future<void> markAsRead(int notificationId) async {
    try {
      await _repository.markAsRead(notificationId);
      final idx = _notifications.indexWhere((n) => n.id == notificationId);
      if (idx != -1) {
        _notifications[idx] = _notifications[idx].copyWith(isRead: true);
        notifyListeners();
      }
    } catch (e) {
      setError(e.toString());
    }
  }

  void clearNotifications() {
    _subscription?.cancel();
    _subscription = null;
    _notifications = [];
    clearError();
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
