class NotificationEntity {
  final int id;
  final int userId;
  final int? senderId;
  final String? type;
  final String? title;
  final String? body;
  final bool isRead;
  final String? createdAt;
  final int? eventId;
  final String? senderName;

  NotificationEntity({
    required this.id,
    required this.userId,
    this.senderId,
    this.type,
    this.title,
    this.body,
    required this.isRead,
    this.createdAt,
    this.eventId,
    this.senderName,
  });
}
