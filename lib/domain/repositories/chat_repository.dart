import 'dart:io';

import 'package:social_haven/domain/entities/chat_entity.dart';
import 'package:social_haven/domain/entities/message_entity.dart';

abstract class ChatRepository {
  Future<MessageEntity> sendMessage(
    int receiverId, {
    String? text,
    File? image,
    List<int>? imageBytes,
    String? imageName,
  });
  Future<List<ChatEntity>> getChatList();
  Future<List<MessageEntity>> getMessages(int chatId, {int page, int limit});
  Stream<List<MessageEntity>> streamMessages(int chatId);
  Stream<List<ChatEntity>> streamChatList(int userId);
  Future<void> markMessageRead(int chatId, int messageId);
  Future<void> setTypingStatus(int chatId, int userId, bool isTyping);
  Stream<Map<int, bool>> streamTypingStatus(int chatId);
}
