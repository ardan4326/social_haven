import 'dart:io';
import 'package:social_haven/core/network/api_client.dart';
import 'package:social_haven/data/datasources/chat_datasource.dart';
import 'package:social_haven/data/models/chat_model.dart';
import 'package:social_haven/data/models/message_model.dart';
import 'package:social_haven/domain/entities/chat_entity.dart';
import 'package:social_haven/domain/entities/message_entity.dart';
import 'package:social_haven/domain/entities/user_entity.dart';
import 'package:social_haven/domain/repositories/chat_repository.dart';

class ChatRepositoryImpl implements ChatRepository {
  final ChatDatasource _chatDatasource;

  ChatRepositoryImpl({ChatDatasource? chatDatasource})
      : _chatDatasource = chatDatasource ?? ChatDatasource(ApiClient.instance);

  @override
  Future<MessageEntity> sendMessage(
    int receiverId, {
    String? text,
    File? image,
  }) async {
    final result = await _chatDatasource.sendMessage(
      receiverId,
      text: text,
      image: image,
    );
    final model = MessageModel.fromJson(result);
    return _toMessageEntity(model);
  }

  @override
  Future<List<ChatEntity>> getChatList() async {
    final models = await _chatDatasource.getChatList();
    return models.map(_toChatEntity).toList();
  }

  @override
  Future<List<MessageEntity>> getMessages(
    int chatId, {
    int page = 1,
    int limit = 50,
  }) async {
    final result = await _chatDatasource.getMessages(
      chatId,
      page: page,
      limit: limit,
    );
    final messages = result['messages'] as List<dynamic>? ?? [];
    return messages
        .map((e) => MessageModel.fromJson(e as Map<String, dynamic>))
        .map(_toMessageEntity)
        .toList();
  }

  MessageEntity _toMessageEntity(MessageModel model) {
    return MessageEntity(
      id: model.id,
      chatId: model.chatId,
      senderId: model.senderId,
      text: model.text,
      image: model.image,
      isRead: model.isRead,
      timestamp: model.timestamp,
    );
  }

  ChatEntity _toChatEntity(ChatModel model) {
    return ChatEntity(
      id: model.id,
      senderId: model.senderId,
      receiverId: model.receiverId,
      lastMessage: model.lastMessage,
      lastTime: model.lastTime,
      otherUser: model.otherUser != null
          ? UserEntity(
              id: model.otherUser!.id,
              uid: model.otherUser!.uid,
              name: model.otherUser!.name,
              username: model.otherUser!.username,
              email: model.otherUser!.email,
              whatsapp: model.otherUser!.whatsapp,
              gender: model.otherUser!.gender,
              city: model.otherUser!.city,
              photo: model.otherUser!.photo,
              favoriteSport: model.otherUser!.favoriteSport,
              status: model.otherUser!.status,
              lastSeen: model.otherUser!.lastSeen,
              createdAt: model.otherUser!.createdAt,
            )
          : null,
      unreadCount: model.unreadCount,
    );
  }
}
