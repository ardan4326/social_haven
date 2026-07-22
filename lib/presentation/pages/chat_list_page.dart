import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:social_haven/core/themes/app_theme.dart';
import 'package:social_haven/core/widgets/sport_app_bar.dart';
import 'package:social_haven/core/widgets/sport_pattern_painter.dart';
import 'package:social_haven/presentation/providers/chat_provider.dart';
import 'package:social_haven/data/models/chat_model.dart';
import 'package:social_haven/presentation/widgets/sport_avatar.dart';
import 'package:social_haven/presentation/widgets/empty_state_widget.dart';
import 'package:social_haven/core/helpers.dart';
import 'package:social_haven/presentation/pages/chat_detail_page.dart';
import 'package:social_haven/presentation/pages/community_page.dart';

class ChatListPage extends StatefulWidget {
  const ChatListPage({super.key});

  @override
  State<ChatListPage> createState() => _ChatListPageState();
}

class _ChatListPageState extends State<ChatListPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ChatProvider>().loadChatList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: SportAppBar(
        title: const Text('Chat'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.public),
            tooltip: 'Komunitas',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CommunityPage()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.group_outlined),
            tooltip: 'Grup Chat',
            onPressed: () => Navigator.pushNamed(context, '/group-chats'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, '/chat-bot'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        elevation: 4,
        child: const Icon(Icons.auto_awesome_rounded),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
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

              final unreadCount = chatProvider.totalUnreadCount;
              final unreadChats = chatProvider.chatList
                  .where((c) => c.unreadCount > 0)
                  .length;

              return Column(
                children: [
                  if (unreadCount > 0)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primaryContainer,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.mark_chat_unread,
                            size: 18,
                            color: Theme.of(context).colorScheme.onPrimaryContainer,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              '$unreadChats percakapan baru · $unreadCount pesan belum dibaca',
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.onPrimaryContainer,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: () => chatProvider.loadChatList(),
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        itemCount: chatProvider.chatList.length,
                        itemBuilder: (context, index) {
                          final chat = chatProvider.chatList[index];
                          return _ChatListItem(
                            chat: chat,
                            onTap: () async {
                              if (chat.otherUser == null) return;
                              await Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => ChatDetailPage(
                                    chatId: chat.id.toString(),
                                    otherUser: chat.otherUser!,
                                  ),
                                ),
                              );
                              if (context.mounted) {
                                context.read<ChatProvider>().refreshChatList();
                              }
                            },
                          );
                        },
                      ),
                    ),
                  ),
                ],
              );
            },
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
    final hasUnread = chat.unreadCount > 0;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: hasUnread
                ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.1)
                : Colors.black.withValues(alpha: 0.04),
            blurRadius: hasUnread ? 12 : 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          SizedBox(
            width: 5,
            child: ClipRRect(
              borderRadius: const BorderRadius.horizontal(left: Radius.circular(14)),
              child: Container(
                width: 5,
                decoration: BoxDecoration(
                  gradient: hasUnread
                      ? AppTheme.primaryGradient
                      : LinearGradient(
                          colors: [
                            Colors.grey.shade300,
                            Colors.grey.shade200,
                          ],
                        ),
                ),
                child: CustomPaint(
                  painter: SportPatternPainter(
                    type: hasUnread ? SportPatternType.general : SportPatternType.general,
                    opacity: hasUnread ? 0.15 : 0.05,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: ListTile(
              onTap: onTap,
              contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              leading: Stack(
                children: [
                  SportAvatar(
                    photo: chat.otherUser?.photoUrl,
                    name: chat.otherUser?.name ?? '',
                    radius: 24,
                  ),
                  if (chat.otherUser?.status == 'online')
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          color: const Color(0xFF4CAF50),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Theme.of(context).colorScheme.surface,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              title: Text(
                chat.otherUser?.name ?? '',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: hasUnread ? FontWeight.w700 : FontWeight.w500,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text(
                chat.lastMessage ?? 'Mulai percakapan...',
                style: TextStyle(
                  fontSize: 13,
                  color: hasUnread
                      ? Theme.of(context).colorScheme.onSurface
                      : Theme.of(context).colorScheme.onSurfaceVariant,
                  fontWeight: hasUnread ? FontWeight.w600 : FontWeight.normal,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    chat.lastTime != null ? Helpers.getTimeAgo(chat.lastTime!) : '',
                    style: TextStyle(
                      fontSize: 11,
                      color: hasUnread
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(context).colorScheme.onSurfaceVariant,
                      fontWeight: hasUnread ? FontWeight.w700 : FontWeight.normal,
                    ),
                  ),
                  const SizedBox(height: 6),
                  if (hasUnread)
                    Container(
                      constraints: const BoxConstraints(minWidth: 22, minHeight: 22),
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      decoration: const BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        chat.unreadCount > 99 ? '99+' : chat.unreadCount.toString(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChatListShimmer extends StatelessWidget {
  const _ChatListShimmer();

  @override
  Widget build(BuildContext context) {
    final baseColor = Theme.of(context).colorScheme.surfaceContainerHighest;
    final highlightColor = Theme.of(context).colorScheme.surfaceContainerHigh;

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 4),
      itemCount: 8,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Row(
            children: [
              CircleAvatar(radius: 26, backgroundColor: baseColor),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 140,
                      height: 14,
                      decoration: BoxDecoration(
                        color: baseColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      height: 12,
                      decoration: BoxDecoration(
                        color: highlightColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
