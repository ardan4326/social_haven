import 'dart:io';

import 'package:flutter/material.dart';

import 'package:social_haven/data/models/chat_model.dart';
import 'package:social_haven/data/models/message_model.dart';
import 'package:social_haven/data/repositories/chat_repository_impl.dart';

class ChatProvider extends ChangeNotifier {
  final ChatRepositoryImpl _chatRepository;

  bool _isLoading = false;
  List<ChatModel> _chatList = [];
  List<MessageModel> _messages = [];
  int? _currentChatId;
  String? _errorMessage;

  ChatProvider({ChatRepositoryImpl? chatRepository})
      : _chatRepository = chatRepository ?? ChatRepositoryImpl();

  bool get isLoading => _isLoading;
  List<ChatModel> get chatList => _chatList;
  List<MessageModel> get messages => _messages;
  int? get currentChatId => _currentChatId;
  String? get errorMessage => _errorMessage;

  Future<void> loadChatList() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _chatList = (await _chatRepository.getChatList())
          .map((e) => ChatModel.fromEntity(e))
          .toList();
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMessages(int chatId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _messages = (await _chatRepository.getMessages(chatId))
          .map((e) => MessageModel.fromEntity(e))
          .toList();
      _currentChatId = chatId;
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<MessageModel?> sendMessage(
    int receiverId, {
    String? text,
    File? image,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final message = await _chatRepository.sendMessage(
        receiverId,
        text: text,
        image: image,
      );

      final msgModel = MessageModel.fromEntity(message);
      _messages.add(msgModel);

      _currentChatId ??= msgModel.chatId;

      if (image != null) {
        await loadChatList();
      }

      _errorMessage = null;
      return msgModel;
    } catch (e) {
      _errorMessage = e.toString();
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setCurrentChat(int chatId) {
    _currentChatId = chatId;
    notifyListeners();
  }

  Future<void> refreshChatList() async {
    try {
      _chatList = (await _chatRepository.getChatList())
          .map((e) => ChatModel.fromEntity(e))
          .toList();
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
    }
    notifyListeners();
  }
}
