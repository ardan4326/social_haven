class MessageEntity {
  final int id;
  final int chatId;
  final int senderId;
  final String? text;
  final String? image;
  final bool isRead;
  final String? timestamp;

  MessageEntity({
    required this.id,
    required this.chatId,
    required this.senderId,
    this.text,
    this.image,
    required this.isRead,
    this.timestamp,
  });
}
