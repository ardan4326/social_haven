class NotificationEntity {
  final int id;
  final int userId;
  final int? senderId;
  final String? type;
  final String? title;
  final String? body;
  final bool isRead;
  final String? createdAt;

  NotificationEntity({
    required this.id,
    required this.userId,
    this.senderId,
    this.type,
    this.title,
    this.body,
    required this.isRead,
    this.createdAt,
  });
}
