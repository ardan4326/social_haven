import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:social_haven/presentation/providers/chat_provider.dart';
import 'package:social_haven/presentation/providers/profile_provider.dart';
import 'package:social_haven/data/models/user_model.dart';
import 'package:social_haven/data/models/message_model.dart';
import 'package:social_haven/core/widgets/custom_widgets.dart';

class ChatDetailPage extends StatefulWidget {
  final String? chatId;
  final UserModel otherUser;

  const ChatDetailPage({
    super.key,
    this.chatId,
    required this.otherUser,
  });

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

  int? _currentUserId;
  Timer? _pollTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final profileProvider = context.read<ProfileProvider>();
      final chatProvider = context.read<ChatProvider>();
      await profileProvider.loadProfile();
      _currentUserId = profileProvider.profile?.id;
      if (widget.chatId != null && widget.chatId!.isNotEmpty) {
        chatProvider.loadMessages(int.parse(widget.chatId!));
      } else {
        await chatProvider.loadChatList();
        final existingChat = chatProvider.chatList.where(
          (c) => c.otherUserId == widget.otherUser.id,
        ).firstOrNull;
        if (existingChat != null) {
          chatProvider.setCurrentChat(existingChat.id);
          chatProvider.loadMessages(existingChat.id);
        }
      }
    });
    _startPolling();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _messageFocus.dispose();
    _pollTimer?.cancel();
    super.dispose();
  }

  void _startPolling() {
    _pollTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted) return;
      final chatProvider = context.read<ChatProvider>();
      final chatId = chatProvider.currentChatId;
      if (chatId != null) {
        chatProvider.loadMessages(chatId);
      }
    });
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

    final chatProvider = context.read<ChatProvider>();
    final msg = await chatProvider.sendMessage(
      widget.otherUser.id,
      text: text,
    );

    if (msg == null) {
      if (mounted) {
        setState(() => _isSending = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(chatProvider.errorMessage ?? 'Gagal mengirim pesan'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      return;
    }

    _messageController.clear();
    if (chatProvider.currentChatId != null) {
      await chatProvider.loadMessages(chatProvider.currentChatId!);
    }

    setState(() => _isSending = false);
    _scrollToBottom();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );
      if (image != null && mounted) {
        setState(() => _isSending = true);
        final file = File(image.path);
        final chatProvider = context.read<ChatProvider>();
        final msg = await chatProvider.sendMessage(
          widget.otherUser.id,
          image: file,
        );
        if (msg == null) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(chatProvider.errorMessage ?? 'Gagal mengirim gambar'),
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
          setState(() => _isSending = false);
          return;
        }
        if (chatProvider.currentChatId != null) {
          await chatProvider.loadMessages(chatProvider.currentChatId!);
        }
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
    final newText = '${text.substring(0, cursorPos)}${emoji.emoji}${text.substring(cursorPos)}';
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
              child: Image.network(
                imageUrl,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => const Icon(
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

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        titleSpacing: 0,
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
                  ),
                ),
                Text(
                  widget.otherUser.isOnline ? 'Online' : 'Offline',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: widget.otherUser.isOnline
                        ? Colors.green.shade300
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Column(
            children: [
              Expanded(child: _buildMessagesList()),
              _buildInputBar(),
              if (_isEmojiPickerVisible) _buildEmojiPicker(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMessagesList() {
    return Consumer<ChatProvider>(
      builder: (context, cp, _) {
        if (cp.isLoading && cp.messages.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (cp.messages.isEmpty) {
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

        // Group messages by date and build with separators
        final items = _buildMessageItems(cp.messages);

        return GestureDetector(
          onTap: () {
            _messageFocus.unfocus();
            _hideEmojiPicker();
          },
          child: ListView.builder(
            controller: _scrollController,
            reverse: true,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              if (item is _DateSeparator) {
                return _buildDateSeparator(item.date);
              }
              final message = item as MessageModel;
              final isMe = message.senderId == _currentUserId;
              return _MessageBubble(
                message: message,
                isMe: isMe,
                onImageTap: message.image != null
                    ? () => _showImagePreview(message.image!)
                    : null,
              );
            },
          ),
        );
      },
    );
  }

  List<dynamic> _buildMessageItems(List<MessageModel> messages) {
    // Messages are already sorted newest-first from provider
    // We iterate from end to start (oldest to newest) to insert separators
    final items = <dynamic>[];
    String? lastDate;

    for (int i = messages.length - 1; i >= 0; i--) {
      final msg = messages[i];
      final ts = _parseTimestamp(msg.timestamp);
      final dateStr = _formatDateKey(ts);

      if (dateStr != lastDate) {
        items.add(_DateSeparator(date: ts));
        lastDate = dateStr;
      }
      items.add(msg);
    }

    return items;
  }

  DateTime _parseTimestamp(String? timestamp) {
    if (timestamp == null) return DateTime.now();
    return DateTime.tryParse(timestamp) ?? DateTime.now();
  }

  String _formatDateKey(DateTime date) {
    return '${date.year}-${date.month}-${date.day}';
  }

  String _formatDateLabel(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final msgDate = DateTime(date.year, date.month, date.day);

    final diff = today.difference(msgDate).inDays;

    if (diff == 0) return 'Hari Ini';
    if (diff == 1) return 'Kemarin';
    if (diff < 7) {
      const days = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
      return days[date.weekday - 1];
    }
    return '${date.day}/${date.month}/${date.year}';
  }

  Widget _buildDateSeparator(DateTime date) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            _formatDateLabel(date),
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
          ),
        ),
      ),
    );
  }

  Widget _buildInputBar() {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          top: BorderSide(
            color: theme.colorScheme.outlineVariant,
            width: 0.5,
          ),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(
            left: 8,
            right: 8,
            bottom: 8,
            top: 8,
          ),
          child: Row(
            children: [
              // Emoji button
              IconButton(
                icon: Icon(
                  _isEmojiPickerVisible
                      ? Icons.keyboard
                      : Icons.emoji_emotions_outlined,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                onPressed: _toggleEmojiPicker,
              ),
              // Attachment button
              PopupMenuButton<ImageSource>(
                icon: Icon(
                  Icons.attach_file_outlined,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                onSelected: _pickImage,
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
              // Text field
              Expanded(
                child: TextField(
                  controller: _messageController,
                  focusNode: _messageFocus,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _sendMessage(),
                  decoration: InputDecoration(
                    hintText: 'Ketik pesan...',
                    filled: true,
                    fillColor: theme.colorScheme.surfaceContainerHighest,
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
              // Send button
              Consumer<ChatProvider>(
                builder: (context, cp, _) {
                  final isLoading = cp.isLoading || _isSending;
                  return IconButton.filled(
                    onPressed: isLoading ? null : _sendMessage,
                    icon: isLoading
                        ? SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: theme.colorScheme.onPrimary,
                            ),
                          )
                        : const Icon(Icons.send_rounded),
                    style: IconButton.styleFrom(
                      backgroundColor: theme.colorScheme.primary,
                      foregroundColor: theme.colorScheme.onPrimary,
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

class _MessageBubble extends StatelessWidget {
  final MessageModel message;
  final bool isMe;
  final VoidCallback? onImageTap;

  const _MessageBubble({
    required this.message,
    required this.isMe,
    this.onImageTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Column(
        crossAxisAlignment:
            isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Container(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.75,
            ),
            decoration: BoxDecoration(
              color: isMe
                  ? theme.colorScheme.primary
                  : theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(18),
                topRight: const Radius.circular(18),
                bottomLeft: Radius.circular(isMe ? 18 : 4),
                bottomRight: Radius.circular(isMe ? 4 : 18),
              ),
            ),
            child: _buildContent(theme),
          ),
          const SizedBox(height: 2),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              formatTime(message.timestamp),
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontSize: 10,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(ThemeData theme) {
    final children = <Widget>[];

    // Image message
    if (message.image != null && message.image!.isNotEmpty) {
      children.add(
        GestureDetector(
          onTap: onImageTap,
          child: ClipRRect(
            borderRadius: const BorderRadius.all(Radius.circular(18)),
              child: Image.network(
              message.image!,
              fit: BoxFit.cover,
              width: 200,
              height: 200,
              errorBuilder: (_, _, _) => Container(
                width: 200,
                height: 200,
                color: theme.colorScheme.surfaceContainerHighest,
                child: const Center(child: Icon(Icons.broken_image)),
              ),
              loadingBuilder: (_, child, progress) {
                if (progress == null) return child;
                return Container(
                  width: 200,
                  height: 200,
                  color: theme.colorScheme.surfaceContainerHighest,
                  child: const Center(child: CircularProgressIndicator()),
                );
              },
            ),
          ),
        ),
      );
    }

    // Text message
    if (message.text != null && message.text!.isNotEmpty) {
      children.add(
        Padding(
          padding: EdgeInsets.fromLTRB(
            12,
            children.isEmpty ? 10 : 4,
            12,
            10,
          ),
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
