import 'package:social_haven/domain/repositories/notification_repository.dart';
import 'package:social_haven/data/datasources/firebase/firebase_firestore_datasource.dart';
import 'package:social_haven/data/models/notification_model.dart';
import 'package:social_haven/domain/entities/notification_entity.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  final FirebaseFirestoreDatasource _firestore = FirebaseFirestoreDatasource();

  @override
  Future<List<NotificationEntity>> getNotifications(int userId) async {
    try {
      final List<NotificationModel> models =
          await _firestore.getNotifications(userId);
      return models.map(_toEntity).toList();
    } catch (e) {
      throw Exception('Failed to load notifications: ${e.toString()}');
    }
  }

  @override
  Future<void> markAsRead(int notificationId) async {
    try {
      await _firestore.markNotificationRead(notificationId);
    } catch (e) {
      throw Exception('Failed to mark notification read: ${e.toString()}');
    }
  }

  @override
  Stream<List<NotificationEntity>> streamNotifications(int userId) {
    return _firestore
        .streamNotifications(userId)
        .map((models) => models.map(_toEntity).toList());
  }

  NotificationEntity _toEntity(NotificationModel m) {
    return NotificationEntity(
      id: m.id,
      userId: m.userId,
      senderId: m.senderId,
      type: m.type,
      title: m.title,
      body: m.body,
      isRead: m.isRead,
      createdAt: m.createdAt,
      eventId: m.eventId,
      senderName: m.senderName,
    );
  }
}
