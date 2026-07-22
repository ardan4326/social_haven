import 'package:social_haven/domain/entities/notification_entity.dart';

abstract class NotificationRepository {
  Future<List<NotificationEntity>> getNotifications(int userId);

  Future<void> markAsRead(int notificationId);

  Stream<List<NotificationEntity>> streamNotifications(int userId);
}
