import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:social_haven/presentation/providers/auth_provider.dart';
import 'package:social_haven/presentation/providers/chat_provider.dart';
import 'package:social_haven/presentation/providers/profile_provider.dart';
import 'package:social_haven/data/models/user_model.dart';
import 'package:social_haven/data/models/message_model.dart';
import 'package:social_haven/core/themes/app_theme.dart';
import 'package:social_haven/core/utils/image_helper.dart';
import 'package:social_haven/core/widgets/sport_app_bar.dart';
import 'package:social_haven/presentation/widgets/sport_avatar.dart';

class ChatDetailPage extends StatefulWidget {
  final String? chatId;
  final UserModel otherUser;

  const ChatDetailPage({super.key, this.chatId, required this.otherUser});

  @override
  State<ChatDetailPage> createState() => _ChatDetailPageState();
}

class _ChatDetailPageState extends State<ChatDetailPage> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _messageFocus = FocusNode();
  final ImagePicker _imagePicker = ImagePicker();
  bool _isEmojiPickerVisible = false;
  bool _isSending = false;
  bool _isMarkingRead = false;

  int? _currentUserId;

  @override
  void initState() {
    super.initState();
    _messageFocus.addListener(_onFocusChange);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final profileProvider = context.read<ProfileProvider>();
      final authProvider = context.read<AuthProvider>();
      final chatProvider = context.read<ChatProvider>();
      Future.microtask(() async {
        await profileProvider.loadProfile();
        if (!mounted) return;
        _currentUserId = profileProvider.profile?.id ?? authProvider.user?.id;
        if (_currentUserId == null) return;

        void subscribeIfReady() {
          if (chatProvider.currentChatId != null) {
            chatProvider.subscribeMessages(chatProvider.currentChatId!);
            chatProvider.subscribeTyping(chatProvider.currentChatId!);
          }
        }

        if (widget.chatId != null && widget.chatId!.isNotEmpty) {
          await chatProvider.loadMessages(int.parse(widget.chatId!));
          subscribeIfReady();
        } else {
          chatProvider.clearMessages();
          await chatProvider.loadChatList();
          final existingChat = chatProvider.chatList
              .where(
                (c) =>
                    (c.senderId == widget.otherUser.id ||
                    c.receiverId == widget.otherUser.id),
              )
              .firstOrNull;
          if (existingChat != null) {
            chatProvider.setCurrentChat(existingChat.id);
            await chatProvider.loadMessages(existingChat.id);
            subscribeIfReady();
          } else {
            await chatProvider.getOrCreateChat(widget.otherUser.id);
            if (chatProvider.currentChatId != null) {
              await chatProvider.loadMessages(chatProvider.currentChatId!);
              subscribeIfReady();
            }
          }
        }

        _markReceivedMessagesAsRead();
      });
    });
  }

  void _onFocusChange() {
    final chatProvider = context.read<ChatProvider>();
    chatProvider.setTyping(_messageFocus.hasFocus && _messageController.text.isNotEmpty);
  }

  Future<void> _markReceivedMessagesAsRead() async {
    if (_isMarkingRead) return;
    final chatProvider = context.read<ChatProvider>();
    if (chatProvider.currentChatId == null || _currentUserId == null) return;

    final unreadIds = <int>[];
    for (final msg in chatProvider.messages) {
      if (msg.senderId != _currentUserId && !msg.isRead) {
        unreadIds.add(msg.id);
      }
    }
    if (unreadIds.isEmpty) return;

    _isMarkingRead = true;
    try {
      final futures = unreadIds.map(
        (id) => chatProvider.markMessageRead(chatProvider.currentChatId!, id),
      );
      await Future.wait(futures);
    } finally {
      _isMarkingRead = false;
    }
  }

  @override
  void dispose() {
    _messageFocus.removeListener(_onFocusChange);
    final chatProvider = context.read<ChatProvider>();
    chatProvider.setTyping(false);
    _messageController.dispose();
    _scrollController.dispose();
    _messageFocus.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty || _isSending) return;

    setState(() => _isSending = true);
    _hideEmojiPicker();
    context.read<ChatProvider>().setTyping(false);

    final chatProvider = context.read<ChatProvider>();
    final msg = await chatProvider.sendMessage(widget.otherUser.id, text: text);

    if (msg != null) {
      _messageController.clear();
      _scrollToBottom();
    } else {
      final err = chatProvider.errorMessage;
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(err ?? 'Gagal mengirim pesan'),
            backgroundColor: Theme.of(context).colorScheme.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }

    setState(() => _isSending = false);
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 70,
      );
      if (image != null && mounted) {
        setState(() => _isSending = true);
        final bytes = await image.readAsBytes();
        if (!mounted) return;
        final chatProvider = context.read<ChatProvider>();
        await chatProvider.sendMessage(
          widget.otherUser.id,
          imageBytes: bytes,
          imageName: image.name,
        );
        setState(() => _isSending = false);
        _scrollToBottom();
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal memilih gambar'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  void _toggleEmojiPicker() {
    setState(() {
      _isEmojiPickerVisible = !_isEmojiPickerVisible;
      if (_isEmojiPickerVisible) {
        _messageFocus.unfocus();
      } else {
        _messageFocus.requestFocus();
      }
    });
  }

  void _hideEmojiPicker() {
    if (_isEmojiPickerVisible) {
      setState(() => _isEmojiPickerVisible = false);
    }
  }

  void _onEmojiSelected(Emoji emoji) {
    final text = _messageController.text;
    final selection = _messageController.selection;
    final cursorPos = selection.baseOffset;
    final newText =
        '${text.substring(0, cursorPos)}${emoji.emoji}${text.substring(cursorPos)}';
    _messageController.text = newText;
    _messageController.selection = TextSelection.collapsed(
      offset: cursorPos + emoji.emoji.length,
    );
  }

  void _showImagePreview(String imageUrl) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: GestureDetector(
          onTap: () => Navigator.of(ctx).pop(),
          child: InteractiveViewer(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: AppImage(
                url: imageUrl,
                fit: BoxFit.contain,
                errorBuilder: (_) => const Icon(
                  Icons.broken_image,
                  color: Colors.white54,
                  size: 64,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final chatProvider = context.watch<ChatProvider>();
    final otherUserTyping = chatProvider.typingStatus[widget.otherUser.id] == true;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: SportAppBar(
        titleSpacing: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Row(
          children: [
            SportAvatar(
              photo: widget.otherUser.photoUrl,
              name: widget.otherUser.name,
              radius: 18,
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.otherUser.name,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                Text(
                  otherUserTyping
                      ? 'Mengetik...'
                      : (widget.otherUser.isOnline ? 'Online' : 'Offline'),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: otherUserTyping
                        ? const Color(0xFFFFEB3B)
                        : (widget.otherUser.isOnline
                            ? const Color(0xFFA5D6A7)
                            : Colors.white.withValues(alpha: 0.7)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: _MessagesList(
              scrollController: _scrollController,
              currentUserId: _currentUserId,
              onMarkRead: _markReceivedMessagesAsRead,
              otherUser: widget.otherUser,
              onImageTap: _showImagePreview,
              onDismissKeyboard: () {
                _messageFocus.unfocus();
                _hideEmojiPicker();
              },
            ),
          ),
          if (otherUserTyping)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              alignment: Alignment.centerLeft,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${widget.otherUser.name} mengetik...',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
          _InputBar(
            messageController: _messageController,
            messageFocus: _messageFocus,
            isEmojiPickerVisible: _isEmojiPickerVisible,
            isSending: _isSending,
            onToggleEmoji: _toggleEmojiPicker,
            onSendMessage: _sendMessage,
            onPickImage: _pickImage,
            onTextChanged: (text) {
              context.read<ChatProvider>().setTyping(text.isNotEmpty);
            },
          ),
          if (_isEmojiPickerVisible)
            _buildEmojiPicker(),
        ],
      ),
    );
  }

  Widget _buildEmojiPicker() {
    return SizedBox(
      height: 300,
      child: EmojiPicker(
        onEmojiSelected: (_, emoji) => _onEmojiSelected(emoji),
        config: Config(
          height: 300,
          emojiViewConfig: EmojiViewConfig(
            columns: 7,
            emojiSizeMax: 32,
            verticalSpacing: 0,
            horizontalSpacing: 0,
            replaceEmojiOnLimitExceed: false,
            noRecents: const Text('Tidak ada'),
            backgroundColor: Theme.of(context).colorScheme.surface,
          ),
          categoryViewConfig: CategoryViewConfig(
            initCategory: Category.RECENT,
            indicatorColor: Theme.of(context).colorScheme.primary,
            iconColor: Theme.of(context).colorScheme.onSurfaceVariant,
            iconColorSelected: Theme.of(context).colorScheme.primary,
            tabIndicatorAnimDuration: kTabScrollDuration,
            categoryIcons: const CategoryIcons(),
            backgroundColor: Theme.of(context).colorScheme.surface,
          ),
        ),
      ),
    );
  }
}

class _MessagesList extends StatefulWidget {
  final ScrollController scrollController;
  final int? currentUserId;
  final VoidCallback onMarkRead;
  final UserModel otherUser;
  final void Function(String) onImageTap;
  final VoidCallback onDismissKeyboard;

  const _MessagesList({
    required this.scrollController,
    required this.currentUserId,
    required this.onMarkRead,
    required this.otherUser,
    required this.onImageTap,
    required this.onDismissKeyboard,
  });

  @override
  State<_MessagesList> createState() => _MessagesListState();
}

class _MessagesListState extends State<_MessagesList> {
  List<dynamic>? _cachedItems;
  List<MessageModel>? _lastMessages;

  List<dynamic> _buildMessageItems(List<MessageModel> messages) {
    if (_lastMessages == messages && _cachedItems != null) {
      return _cachedItems!;
    }
    _lastMessages = messages;
    if (messages.isEmpty) {
      _cachedItems = [];
      return _cachedItems!;
    }

    final items = <dynamic>[];
    String? currentKey;

    for (int i = messages.length - 1; i >= 0; i--) {
      final msg = messages[i];
      final ts = _parseTimestamp(msg.timestamp);
      final dateKey = _formatDateKey(ts);

      if (currentKey != null && dateKey != currentKey) {
        items.add(
          _DateSeparator(date: _parseTimestamp(messages[i + 1].timestamp)),
        );
      }

      currentKey = dateKey;
      items.add(msg);
    }

    if (currentKey != null) {
      items.add(
        _DateSeparator(date: _parseTimestamp(messages.first.timestamp)),
      );
    }

    _cachedItems = items;
    return items;
  }

  DateTime _parseTimestamp(String? timestamp) {
    if (timestamp == null) return DateTime.now();
    return DateTime.tryParse(timestamp) ?? DateTime.now();
  }

  String _formatDateKey(DateTime date) {
    return '${date.year}-${date.month}-${date.day}';
  }

  @override
  Widget build(BuildContext context) {
    return Selector<ChatProvider, List<MessageModel>>(
      selector: (_, cp) => cp.messages,
      builder: (context, messages, _) {
        if (messages.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.chat_bubble_outline,
                  size: 48,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                const SizedBox(height: 12),
                Text(
                  'Belum ada pesan',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Kirim pesan untuk memulai percakapan',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          );
        }

        final items = _buildMessageItems(messages);

        return GestureDetector(
          onTap: widget.onDismissKeyboard,
          child: ListView.builder(
            controller: widget.scrollController,
            reverse: true,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              if (item is _DateSeparator) {
                return _buildDateSeparator(item.date);
              }
              final message = item as MessageModel;
              final isMe = message.senderId == widget.currentUserId;

              bool isFirstInGroup = true;
              bool isLastInGroup = true;

              for (int j = index + 1; j < items.length; j++) {
                if (items[j] is MessageModel) {
                  if ((items[j] as MessageModel).senderId == message.senderId) {
                    isFirstInGroup = false;
                  }
                  break;
                }
              }

              for (int j = index - 1; j >= 0; j--) {
                if (items[j] is MessageModel) {
                  if ((items[j] as MessageModel).senderId == message.senderId) {
                    isLastInGroup = false;
                  }
                  break;
                }
              }

              return _MessageBubble(
                message: message,
                isMe: isMe,
                isFirstInGroup: isFirstInGroup,
                isLastInGroup: isLastInGroup,
                avatarUrl: isMe ? null : widget.otherUser.photoUrl,
                avatarName: isMe ? null : widget.otherUser.name,
                onImageTap: message.image != null
                    ? () => widget.onImageTap(message.image!)
                    : null,
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildDateSeparator(DateTime date) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Center(
          child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            _formatDateLabel(date),
            style: TextStyle(
              fontSize: 11,
              color: Theme.of(context).colorScheme.onPrimaryContainer,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  String _formatDateLabel(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final msgDate = DateTime(date.year, date.month, date.day);

    final diff = today.difference(msgDate).inDays;

    if (diff == 0) return 'Hari Ini';
    if (diff == 1) return 'Kemarin';
    if (diff < 7) {
      const days = [
        'Senin',
        'Selasa',
        'Rabu',
        'Kamis',
        'Jumat',
        'Sabtu',
        'Minggu',
      ];
      return days[date.weekday - 1];
    }
    return '${date.day}/${date.month}/${date.year}';
  }
}

class _InputBar extends StatelessWidget {
  final TextEditingController messageController;
  final FocusNode messageFocus;
  final bool isEmojiPickerVisible;
  final bool isSending;
  final VoidCallback onToggleEmoji;
  final VoidCallback onSendMessage;
  final Future<void> Function(ImageSource) onPickImage;
  final void Function(String)? onTextChanged;

  const _InputBar({
    required this.messageController,
    required this.messageFocus,
    required this.isEmojiPickerVisible,
    required this.isSending,
    required this.onToggleEmoji,
    required this.onSendMessage,
    required this.onPickImage,
    this.onTextChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.only(left: 8, right: 8, bottom: 8, top: 8),
          child: Row(
            children: [
              IconButton(
                icon: Icon(
                  isEmojiPickerVisible
                      ? Icons.keyboard
                      : Icons.emoji_emotions_outlined,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                onPressed: onToggleEmoji,
              ),
              PopupMenuButton<ImageSource>(
                icon: Icon(
                  Icons.attach_file_outlined,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                onSelected: onPickImage,
                itemBuilder: (_) => [
                  const PopupMenuItem(
                    value: ImageSource.gallery,
                    child: ListTile(
                      leading: Icon(Icons.photo_library),
                      title: Text('Galeri'),
                      contentPadding: EdgeInsets.zero,
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                  const PopupMenuItem(
                    value: ImageSource.camera,
                    child: ListTile(
                      leading: Icon(Icons.camera_alt),
                      title: Text('Kamera'),
                      contentPadding: EdgeInsets.zero,
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                ],
              ),
              Expanded(
                child: TextField(
                  controller: messageController,
                  focusNode: messageFocus,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => onSendMessage(),
                  onChanged: onTextChanged,
                  decoration: InputDecoration(
                    hintText: 'Ketik pesan...',
                    filled: true,
                    fillColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Consumer<ChatProvider>(
                builder: (context, cp, _) {
                  final isLoading = cp.isLoading || isSending;
                  return Container(
                    decoration: const BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      onPressed: isLoading ? null : onSendMessage,
                      icon: isLoading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.send_rounded, color: Colors.white, size: 20),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final MessageModel message;
  final bool isMe;
  final VoidCallback? onImageTap;
  final bool isFirstInGroup;
  final bool isLastInGroup;
  final String? avatarUrl;
  final String? avatarName;

  const _MessageBubble({
    required this.message,
    required this.isMe,
    this.onImageTap,
    this.isFirstInGroup = true,
    this.isLastInGroup = true,
    this.avatarUrl,
    this.avatarName,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final avatarSize = 36.0;
    final maxWidth = MediaQuery.of(context).size.width * 0.7;

    return Padding(
      padding: EdgeInsets.only(
        top: isFirstInGroup ? 8 : 4,
        bottom: isLastInGroup ? 8 : 4,
        left: 8,
        right: 8,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment:
            isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!isMe) ...[
            if (isLastInGroup)
              Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: SportAvatar(
                  photo: avatarUrl,
                  name: avatarName ?? '',
                  radius: avatarSize / 2,
                ),
              )
            else
              SizedBox(width: avatarSize + 8),
          ],
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                constraints: BoxConstraints(maxWidth: maxWidth),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  gradient: isMe ? AppTheme.primaryGradient : null,
                  color: isMe ? null : Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: _getBorderRadius(),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment:
                      isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                  children: [
                    _buildContent(theme),
                    if (isLastInGroup) _buildTimeAndStatus(theme),
                  ],
                ),
              ),
              if (!isMe)
                Positioned(
                  left: -6,
                  bottom: 8,
                  child: CustomPaint(
                    size: const Size(12, 16),
                    painter: _BubbleTailPainter(
                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                      isMe: false,
                    ),
                  ),
                ),
              if (isMe)
                Positioned(
                  right: -6,
                  bottom: 8,
                  child: CustomPaint(
                    size: const Size(12, 16),
                    painter: _BubbleTailPainter(
                      color: Theme.of(context).colorScheme.primary,
                      isMe: true,
                    ),
                  ),
                ),
            ],
          ),
          if (isMe) SizedBox(width: avatarSize + 8),
        ],
      ),
    );
  }

  BorderRadius _getBorderRadius() {
    if (isMe) {
      if (isFirstInGroup && isLastInGroup) {
        return const BorderRadius.only(
          topLeft: Radius.circular(18),
          topRight: Radius.circular(18),
          bottomLeft: Radius.circular(18),
          bottomRight: Radius.circular(4),
        );
      } else if (isFirstInGroup) {
        return const BorderRadius.only(
          topLeft: Radius.circular(18),
          topRight: Radius.circular(18),
          bottomLeft: Radius.circular(4),
          bottomRight: Radius.circular(4),
        );
      } else if (isLastInGroup) {
        return const BorderRadius.only(
          topLeft: Radius.circular(18),
          topRight: Radius.circular(4),
          bottomLeft: Radius.circular(18),
          bottomRight: Radius.circular(4),
        );
      } else {
        return const BorderRadius.only(
          topLeft: Radius.circular(4),
          topRight: Radius.circular(4),
          bottomLeft: Radius.circular(4),
          bottomRight: Radius.circular(4),
        );
      }
    } else {
      if (isFirstInGroup && isLastInGroup) {
        return const BorderRadius.only(
          topLeft: Radius.circular(18),
          topRight: Radius.circular(18),
          bottomLeft: Radius.circular(4),
          bottomRight: Radius.circular(18),
        );
      } else if (isFirstInGroup) {
        return const BorderRadius.only(
          topLeft: Radius.circular(18),
          topRight: Radius.circular(18),
          bottomLeft: Radius.circular(4),
          bottomRight: Radius.circular(4),
        );
      } else if (isLastInGroup) {
        return const BorderRadius.only(
          topLeft: Radius.circular(4),
          topRight: Radius.circular(18),
          bottomLeft: Radius.circular(4),
          bottomRight: Radius.circular(18),
        );
      } else {
        return const BorderRadius.only(
          topLeft: Radius.circular(4),
          topRight: Radius.circular(4),
          bottomLeft: Radius.circular(4),
          bottomRight: Radius.circular(4),
        );
      }
    }
  }

  Widget _buildTimeAndStatus(ThemeData theme) {
    final timeColor = isMe
        ? theme.colorScheme.onPrimary.withValues(alpha: 0.7)
        : theme.colorScheme.onSurface.withValues(alpha: 0.7);

    return Padding(
      padding: const EdgeInsets.only(left: 12, right: 8, bottom: 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            formatTime(message.timestamp),
            style: TextStyle(fontSize: 11, color: timeColor),
          ),
          if (isMe) ...[
            const SizedBox(width: 4),
            Icon(
              message.isRead ? Icons.done_all : Icons.done_all,
              size: 14,
              color: message.isRead
                  ? const Color(0xFF34B7F1)
                  : theme.colorScheme.onPrimary.withValues(alpha: 0.5),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildContent(ThemeData theme) {
    final children = <Widget>[];

    if (message.image != null && message.image!.isNotEmpty) {
      children.add(
        GestureDetector(
          onTap: onImageTap,
          child: ClipRRect(
            borderRadius: const BorderRadius.all(Radius.circular(18)),
            child: AppImage(
              url: message.image!,
              fit: BoxFit.cover,
              width: 200,
              height: 200,
              placeholder: Container(
                width: 200,
                height: 200,
                color: theme.colorScheme.surfaceContainerHighest,
                child: const Center(child: CircularProgressIndicator()),
              ),
              errorBuilder: (_) => Container(
                width: 200,
                height: 200,
                color: theme.colorScheme.surfaceContainerHighest,
                child: const Center(child: Icon(Icons.broken_image)),
              ),
            ),
          ),
        ),
      );
    }

    if (message.text != null && message.text!.isNotEmpty) {
      children.add(
        Padding(
          padding: EdgeInsets.fromLTRB(12, children.isEmpty ? 10 : 4, 12, 4),
          child: Text(
            message.text!,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: isMe
                  ? theme.colorScheme.onPrimary
                  : theme.colorScheme.onSurface,
            ),
          ),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    );
  }
}

class _BubbleTailPainter extends CustomPainter {
  final Color color;
  final bool isMe;

  _BubbleTailPainter({required this.color, required this.isMe});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = Path();
    if (isMe) {
      path.moveTo(size.width, size.height / 2);
      path.lineTo(0, 0);
      path.lineTo(0, size.height);
    } else {
      path.moveTo(0, size.height / 2);
      path.lineTo(size.width, 0);
      path.lineTo(size.width, size.height);
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _DateSeparator {
  final DateTime date;
  _DateSeparator({required this.date});
}

String formatTime(String? timestamp) {
  if (timestamp == null) return '';
  try {
    final date = DateTime.parse(timestamp);
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  } catch (_) {
    return timestamp;
  }
}
