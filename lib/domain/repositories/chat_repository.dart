import 'dart:io';

import 'package:social_haven/domain/entities/chat_entity.dart';
import 'package:social_haven/domain/entities/message_entity.dart';

abstract class ChatRepository {
  Future<MessageEntity> sendMessage(
    int receiverId, {
    String? text,
    File? image,
  });
  Future<List<ChatEntity>> getChatList();
  Future<List<MessageEntity>> getMessages(
    int chatId, {
    int page,
    int limit,
  });
}
