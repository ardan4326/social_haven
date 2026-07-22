import 'dart:async';
import 'dart:io';

// No material imports needed in provider
import 'package:social_haven/presentation/providers/base_provider.dart';
import 'package:social_haven/data/models/chat_model.dart';
import 'package:social_haven/data/models/message_model.dart';
import 'package:social_haven/data/repositories/chat_repository_impl.dart';
import 'package:social_haven/data/repositories/user_repository_impl.dart';
import 'package:social_haven/domain/entities/message_entity.dart';
import 'package:social_haven/domain/entities/chat_entity.dart';

class ChatProvider extends BaseProvider {
  final ChatRepositoryImpl _chatRepository;
  final UserRepositoryImpl _userRepository = UserRepositoryImpl();

  List<ChatModel> _chatList = [];
  List<MessageModel> _messages = [];
  int? _currentChatId;
  Map<int, bool> _typingStatus = {};

  StreamSubscription<List<MessageEntity>>? _messagesSub;
  StreamSubscription<List<ChatEntity>>? _chatListSub;
  StreamSubscription<Map<int, bool>>? _typingSub;

  ChatProvider({ChatRepositoryImpl? chatRepository})
    : _chatRepository = chatRepository ?? ChatRepositoryImpl();

  List<ChatModel> get chatList => _chatList;
  List<MessageModel> get messages => _messages;
  int? get currentChatId => _currentChatId;

  int get totalUnreadCount => _chatList.fold(0, (sum, c) => sum + c.unreadCount);
  Future<void> loadChatList() async {
    setLoading(true);
    clearError();
    notifyListeners();

    try {
      _chatList = (await _chatRepository.getChatList())
          .map((e) => ChatModel.fromEntity(e))
          .toList();
      clearError();
    } catch (e) {
      setError(e.toString());
    } finally {
      setLoading(false);
      notifyListeners();
    }
  }

  /// Subscribe to realtime chat list updates for current user
  Future<void> subscribeChatList() async {
    try {
      final user = await _userRepository.getProfile();
      _chatListSub?.cancel();
      _chatListSub = _chatRepository.streamChatList(user.id).listen((list) {
        _chatList = list.map((e) => ChatModel.fromEntity(e)).toList();
        notifyListeners();
      }, onError: (e) {
        setError(e.toString());
        notifyListeners();
      });
    } catch (e) {
      setError(e.toString());
      notifyListeners();
    }
  }

  Future<void> loadMessages(int chatId) async {
    setLoading(true);
    clearError();
    notifyListeners();

    try {
      _messages = (await _chatRepository.getMessages(
        chatId,
      )).map((e) => MessageModel.fromEntity(e)).toList();
      _currentChatId = chatId;
      clearError();
    } catch (e) {
      setError(e.toString());
    } finally {
      setLoading(false);
      notifyListeners();
    }
  }

  /// Subscribe to realtime messages for a chat
  Future<void> subscribeMessages(int chatId) async {
    _messagesSub?.cancel();
    _messagesSub = _chatRepository.streamMessages(chatId).listen((list) {
      _messages = list.map((e) => MessageModel.fromEntity(e)).toList();
      _currentChatId = chatId;
      notifyListeners();
    }, onError: (e) {
      setError(e.toString());
      notifyListeners();
    });
  }

  Future<MessageModel?> sendMessage(
    int receiverId, {
    String? text,
    File? image,
    List<int>? imageBytes,
    String? imageName,
  }) async {
    setLoading(true);
    clearError();
    notifyListeners();

    try {
      final message = await _chatRepository.sendMessage(
        receiverId,
        text: text,
        image: image,
        imageBytes: imageBytes,
        imageName: imageName,
      );

      final msgModel = MessageModel.fromEntity(message);
      _messages.add(msgModel);

      _currentChatId ??= msgModel.chatId;

      await refreshChatList();

      clearError();
      return msgModel;
    } catch (e) {
      setError(e.toString());
      return null;
    } finally {
      setLoading(false);
      notifyListeners();
    }
  }

  Future<void> markMessageRead(int chatId, int messageId) async {
    try {
      await _chatRepository.markMessageRead(chatId, messageId);
    } catch (e) {
      setError(e.toString());
      notifyListeners();
    }
  }

  Future<void> setTyping(bool isTyping) async {
    if (_currentChatId == null) return;
    try {
      final user = await _userRepository.getProfile();
      await _chatRepository.setTypingStatus(_currentChatId!, user.id, isTyping);
    } catch (e) {
      // ignore
    }
  }

  Future<void> subscribeTyping(int chatId) async {
    _typingSub?.cancel();
    _typingSub = _chatRepository.streamTypingStatus(chatId).listen((map) {
      _typingStatus = map;
      notifyListeners();
    }, onError: (e) {
      // ignore
    });
  }

  Future<void> getOrCreateChat(int otherUserId) async {
    try {
      final chatId = await _chatRepository.getOrCreateChat(otherUserId);
      _currentChatId = chatId;
      notifyListeners();
    } catch (e) {
      setError(e.toString());
      notifyListeners();
    }
  }

  void setCurrentChat(int chatId) {
    _currentChatId = chatId;
    notifyListeners();
  }

  Map<int, bool> get typingStatus => _typingStatus;

  @override
  void dispose() {
    _messagesSub?.cancel();
    _chatListSub?.cancel();
    _typingSub?.cancel();
    super.dispose();
  }

  void clearMessages() {
    _messages = [];
    _currentChatId = null;
    notifyListeners();
  }

  Future<void> refreshChatList() async {
    try {
      _chatList = (await _chatRepository.getChatList())
          .map((e) => ChatModel.fromEntity(e))
          .toList();
      clearError();
    } catch (e) {
      setError(e.toString());
    }
    notifyListeners();
  }
}
