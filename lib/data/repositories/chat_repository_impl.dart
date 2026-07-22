import 'dart:io';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:social_haven/core/utils/image_helper.dart';
import 'package:social_haven/data/datasources/firebase/firebase_firestore_datasource.dart';
import 'package:social_haven/data/models/chat_model.dart';
import 'package:social_haven/data/models/message_model.dart';
import 'package:social_haven/data/models/user_model.dart';
import 'package:social_haven/domain/entities/chat_entity.dart';
import 'package:social_haven/domain/entities/message_entity.dart';
import 'package:social_haven/domain/entities/user_entity.dart';
import 'package:social_haven/domain/repositories/chat_repository.dart';

class ChatRepositoryImpl implements ChatRepository {
  final FirebaseFirestoreDatasource _firestoreDatasource;

  ChatRepositoryImpl({
    FirebaseFirestoreDatasource? firestoreDatasource,
  }) : _firestoreDatasource =
            firestoreDatasource ?? FirebaseFirestoreDatasource();

  @override
  Future<MessageEntity> sendMessage(
    int receiverId, {
    String? text,
    File? image,
    List<int>? imageBytes,
    String? imageName,
  }) async {
    final currentUser = FirebaseAuth.instance.currentUser!;
    final senderUser =
        await _firestoreDatasource.getUser(currentUser.uid);
    final senderId = senderUser.id;
    final senderName = senderUser.name;

    final chatId =
        await _firestoreDatasource.getOrCreateChat(senderId, receiverId);

    String? imageData;
    if (image != null) {
      imageData = ImageHelper.fileToBase64(image);
    } else if (imageBytes != null && imageName != null) {
      imageData = ImageHelper.bytesToBase64(
        Uint8List.fromList(imageBytes),
        imageName,
      );
    }

    final result = await _firestoreDatasource.sendMessage(
      chatId,
      senderId,
      receiverId,
      text: text,
      image: imageData,
      senderName: senderName,
    );
    final messageModel = result['message'] as MessageModel;
    return _toMessageEntity(messageModel);
  }

  Future<int> getOrCreateChat(int otherUserId) async {
    final currentUser = FirebaseAuth.instance.currentUser!;
    final senderUser = await _firestoreDatasource.getUser(currentUser.uid);
    return _firestoreDatasource.getOrCreateChat(senderUser.id, otherUserId);
  }

  @override
  Future<List<ChatEntity>> getChatList() async {
    final currentUser = FirebaseAuth.instance.currentUser!;
    final user = await _firestoreDatasource.getUser(currentUser.uid);
    final models = await _firestoreDatasource.getChatList(user.id);

    final result = <ChatEntity>[];
    for (final model in models) {
      final otherUserId =
          model.senderId == user.id ? model.receiverId : model.senderId;
      final otherUserIsWrong =
          model.otherUser != null && model.otherUser!.id == user.id;

      if (model.otherUser == null || otherUserIsWrong) {
        ChatModel updated = model;
        try {
          final otherUserSnapshot = await FirebaseFirestore.instance
              .collection('users')
              .where('id', isEqualTo: otherUserId)
              .limit(1)
              .get();
          if (otherUserSnapshot.docs.isNotEmpty) {
            updated = model.copyWith(otherUser: UserModel.fromJson(otherUserSnapshot.docs.first.data()));
          }
        } catch (_) {}
        result.add(_toChatEntity(updated));
      } else {
        result.add(_toChatEntity(model));
      }
    }
    return result;
  }

  @override
  Future<List<MessageEntity>> getMessages(
    int chatId, {
    int page = 1,
    int limit = 50,
  }) async {
    final result = await _firestoreDatasource.getMessages(
      chatId,
      page: page,
      limit: limit,
    );
    final messages = result['messages'] as List<MessageModel>;
    return messages.map(_toMessageEntity).toList();
  }

  @override
  Stream<List<MessageEntity>> streamMessages(int chatId) {
    return _firestoreDatasource
        .streamMessages(chatId)
        .map((models) => models.map(_toMessageEntity).toList());
  }

  @override
  Stream<List<ChatEntity>> streamChatList(int userId) async* {
    await for (final models in _firestoreDatasource.streamChatList(userId)) {
      final result = <ChatEntity>[];
      for (final model in models) {
        final otherUserId =
            model.senderId == userId ? model.receiverId : model.senderId;
        final otherUserIsWrong =
            model.otherUser != null && model.otherUser!.id == userId;

        if (model.otherUser == null || otherUserIsWrong) {
          ChatModel updated = model;
          try {
            final otherUserSnapshot = await FirebaseFirestore.instance
                .collection('users')
                .where('id', isEqualTo: otherUserId)
                .limit(1)
                .get();
            if (otherUserSnapshot.docs.isNotEmpty) {
              updated = model.copyWith(otherUser: UserModel.fromJson(otherUserSnapshot.docs.first.data()));
            }
          } catch (_) {}
          result.add(_toChatEntity(updated));
        } else {
          result.add(_toChatEntity(model));
        }
      }
      yield result;
    }
  }

  @override
  Future<void> markMessageRead(int chatId, int messageId) async {
    await _firestoreDatasource.markMessageRead(chatId, messageId);
  }

  @override
  Future<void> setTypingStatus(int chatId, int userId, bool isTyping) async {
    await _firestoreDatasource.setTypingStatus(chatId, userId, isTyping);
  }

  @override
  Stream<Map<int, bool>> streamTypingStatus(int chatId) {
    return _firestoreDatasource.streamTypingStatus(chatId);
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
