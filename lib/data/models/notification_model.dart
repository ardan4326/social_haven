class NotificationModel {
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

  NotificationModel({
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

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      userId: json['user_id'] is int
          ? json['user_id']
          : int.parse(json['user_id'].toString()),
      senderId: json['sender_id'] is int
          ? json['sender_id']
          : int.tryParse(json['sender_id']?.toString() ?? ''),
      type: json['type'],
      title: json['title'],
      body: json['body'],
      isRead: json['is_read'] == true || json['is_read'] == 1,
      createdAt: json['created_at'],
      eventId: json['event_id'] is int
          ? json['event_id']
          : int.tryParse(json['event_id']?.toString() ?? ''),
      senderName: json['sender_name'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'sender_id': senderId,
      'type': type,
      'title': title,
      'body': body,
      'is_read': isRead,
      'created_at': createdAt,
      'event_id': eventId,
      'sender_name': senderName,
    };
  }

  NotificationModel copyWith({
    int? id,
    int? userId,
    int? senderId,
    String? type,
    String? title,
    String? body,
    bool? isRead,
    String? createdAt,
    int? eventId,
    String? senderName,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      senderId: senderId ?? this.senderId,
      type: type ?? this.type,
      title: title ?? this.title,
      body: body ?? this.body,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
      eventId: eventId ?? this.eventId,
      senderName: senderName ?? this.senderName,
    );
  }
}
