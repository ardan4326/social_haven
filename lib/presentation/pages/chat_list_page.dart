import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:social_haven/presentation/providers/chat_provider.dart';
import 'package:social_haven/data/models/chat_model.dart';
import 'package:social_haven/core/widgets/custom_widgets.dart';
import 'package:social_haven/core/helpers.dart';
import 'package:social_haven/presentation/pages/chat_detail_page.dart';

class ChatListPage extends StatefulWidget {
  const ChatListPage({super.key});

  @override
  State<ChatListPage> createState() => _ChatListPageState();
}

class _ChatListPageState extends State<ChatListPage> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ChatProvider>().loadChatList();
    });
    _searchController.addListener(() {
      final v = _searchController.text.trim();
      if (v != _query) {
        setState(() => _query = v);
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.sports_soccer, size: 26),
            const SizedBox(width: 8),
            Text(
              'SportMate',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ],
        ),
        centerTitle: false,
      ),
      floatingActionButton: SizedBox(
        width: 64,
        height: 64,
        child: FloatingActionButton(
          onPressed: () => Navigator.pushNamed(context, '/chat-bot'),
          backgroundColor: Theme.of(context).colorScheme.primary,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Stack(
            alignment: Alignment.center,
            children: [
              const Icon(Icons.chat_bubble_outline, size: 26),
              Positioned(
                right: 6,
                bottom: 6,
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.onPrimary,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.add, size: 16, color: Theme.of(context).colorScheme.primary),
                ),
              ),
            ],
          ),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    prefixIcon: const Icon(Icons.search),
                    hintText: 'Cari teman bertanding...',
                    fillColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                    filled: true,
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () => _searchController.clear(),
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Consumer<ChatProvider>(
                  builder: (context, chatProvider, _) {
                    if (chatProvider.isLoading && chatProvider.chatList.isEmpty) {
                      return const _ChatListShimmer();
                    }

                    if (chatProvider.chatList.isEmpty) {
                      return const EmptyStateWidget(
                        icon: Icons.chat_bubble_outline,
                        title: 'Belum ada chat',
                        subtitle:
                            'Mulai percakapan dengan teman untuk berolahraga bersama',
                      );
                    }

                    final List chatSource = chatProvider.chatList;
                    final filtered = _query.isEmpty
                        ? chatSource
                        : chatSource.where((c) {
                            final name = (c.otherUserName ?? '').toString().toLowerCase();
                            final last = (c.lastMessage ?? '').toString().toLowerCase();
                            final q = _query.toLowerCase();
                            return name.contains(q) || last.contains(q);
                          }).toList();

                    return RefreshIndicator(
                      onRefresh: () => chatProvider.loadChatList(),
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final chat = filtered[index];
                          return _ChatListItem(
                            chat: chat,
                            onTap: () {
                              if (chat.otherUser == null) return;
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => ChatDetailPage(
                                    chatId: chat.id.toString(),
                                    otherUser: chat.otherUser!,
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChatListItem extends StatelessWidget {
  final ChatModel chat;
  final VoidCallback onTap;

  const _ChatListItem({required this.chat, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasUnread = chat.unreadCount > 0;
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
            color: hasUnread
              ? theme.colorScheme.primary.withValues(alpha: 0.06)
              : Colors.transparent,
          border: hasUnread
              ? Border(left: BorderSide(width: 6, color: theme.colorScheme.primary))
              : null,
        ),
        child: Row(
          children: [
            Stack(
              children: [
                SportAvatar(
                  photo: chat.otherUser?.photoUrl,
                  name: chat.otherUser?.name ?? '',
                  radius: 26,
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: chat.otherUserIsOnline ? Colors.green : Colors.grey.shade400,
                      shape: BoxShape.circle,
                      border: Border.all(color: Theme.of(context).scaffoldBackgroundColor, width: 2),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          chat.otherUser?.name ?? '',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontWeight: hasUnread ? FontWeight.bold : FontWeight.w600,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    chat.lastMessage ?? 'Mulai percakapan...',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: hasUnread ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant,
                      fontWeight: hasUnread ? FontWeight.w600 : FontWeight.normal,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  chat.lastTime != null ? Helpers.getTimeAgo(chat.lastTime!) : '',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: hasUnread ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant,
                    fontWeight: hasUnread ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
                const SizedBox(height: 8),
                if (hasUnread)
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      chat.unreadCount > 99 ? '99+' : chat.unreadCount.toString(),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatListShimmer extends StatelessWidget {
  const _ChatListShimmer();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final baseColor = theme.colorScheme.surfaceContainerHighest;
    final highlightColor = theme.colorScheme.surfaceContainerHigh;

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 4),
      itemCount: 8,
      itemBuilder: (context, index) {
        return _buildShimmerItem(baseColor, highlightColor);
      },
    );
  }

  Widget _buildShimmerItem(Color base, Color highlight) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: base,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 140,
                  height: 14,
                  decoration: BoxDecoration(
                    color: base,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  height: 12,
                  decoration: BoxDecoration(
                    color: base,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
