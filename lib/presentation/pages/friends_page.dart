import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:social_haven/presentation/providers/friend_provider.dart';
import 'package:social_haven/data/models/user_model.dart';
import 'package:social_haven/data/models/friend_request_model.dart';
import 'package:social_haven/core/widgets/custom_widgets.dart';
import 'package:social_haven/core/helpers.dart';
import 'package:social_haven/presentation/pages/chat_detail_page.dart';

class FriendsPage extends StatefulWidget {
  const FriendsPage({super.key});

  @override
  State<FriendsPage> createState() => _FriendsPageState();
}

class _FriendsPageState extends State<FriendsPage>
    with TickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) {
        _clearSearch();
      }
    });
    _tabController.addListener(_onTabChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final fp = context.read<FriendProvider>();
      fp.loadFriends();
      fp.loadFriendRequests();
    });
    _startPolling();
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    _searchController.dispose();
    _searchFocus.dispose();
    _pollTimer?.cancel();
    super.dispose();
  }

  void _onTabChanged() {
    setState(() {});
    if (_tabController.index == 1) {
      context.read<FriendProvider>().loadFriendRequests();
    }
  }

  Timer? _pollTimer;

  void _startPolling() {
    _pollTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      if (mounted) {
        context.read<FriendProvider>().loadFriendRequests();
        context.read<FriendProvider>().loadFriends();
      }
    });
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() => _isSearching = false);
    _searchFocus.unfocus();
  }

  void _onSearchChanged(String query) {
    setState(() => _isSearching = query.trim().isNotEmpty);
    if (query.trim().isNotEmpty) {
      context.read<FriendProvider>().searchUsers(query.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.sports_soccer, size: 20),
            const SizedBox(width: 8),
            Text(
              'SportMate',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none),
            onPressed: () {},
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Column(
            children: [
              // Search bar moved to top
              _buildSearchBar(),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Consumer<FriendProvider>(
                  builder: (context, fp, _) {
                    final reqCount = fp.incomingRequests.length;
                    final activeIndex = _tabController.index;
                    return Row(
                      children: [
                        Expanded(
                          child: activeIndex == 0
                              ? FilledButton(
                                  onPressed: () => _tabController.animateTo(0),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: Theme.of(context).colorScheme.primary,
                                    padding: const EdgeInsets.symmetric(vertical: 12),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                  ),
                                  child: const Text('Daftar Teman'),
                                )
                              : FilledButton.tonal(
                                  onPressed: () => _tabController.animateTo(0),
                                  style: FilledButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(vertical: 12),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                  ),
                                  child: const Text('Daftar Teman'),
                                ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: activeIndex == 1
                              ? FilledButton(
                                  onPressed: () => _tabController.animateTo(1),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: Theme.of(context).colorScheme.primary,
                                    padding: const EdgeInsets.symmetric(vertical: 12),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Text('Permintaan'),
                                      const SizedBox(width: 8),
                                      if (reqCount > 0)
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: Colors.red,
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: Text(
                                            reqCount > 99 ? '99+' : reqCount.toString(),
                                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                          ),
                                        ),
                                    ],
                                  ),
                                )
                              : FilledButton.tonal(
                                  onPressed: () => _tabController.animateTo(1),
                                  style: FilledButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(vertical: 12),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Text('Permintaan'),
                                      const SizedBox(width: 8),
                                      if (reqCount > 0)
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: Colors.red,
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: Text(
                                            reqCount > 99 ? '99+' : reqCount.toString(),
                                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [_buildFriendsTab(), _buildRequestsTab()],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFriendsTab() {
    return _isSearching ? _buildSearchResults() : _buildFriendsList();
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: TextField(
        controller: _searchController,
        focusNode: _searchFocus,
        onChanged: _onSearchChanged,
        decoration: InputDecoration(
          hintText: 'Cari pengguna...',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: _clearSearch,
                )
              : null,
          filled: true,
          fillColor: Theme.of(context).colorScheme.surfaceContainerHighest,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }

  Widget _buildSearchResults() {
    return Consumer<FriendProvider>(
      builder: (context, fp, _) {
        if (fp.isLoading && fp.searchResults.isEmpty) {
          return const Expanded(
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (fp.searchResults.isEmpty) {
          return const Expanded(
            child: EmptyStateWidget(
              icon: Icons.person_search,
              title: 'Pengguna tidak ditemukan',
            ),
          );
        }
        return Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.only(top: 4),
            itemCount: fp.searchResults.length,
            itemBuilder: (context, index) {
              final user = fp.searchResults[index];
              return _SearchResultItem(
                user: user,
                onAdd: () {
                  fp.sendFriendRequest(user.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Permintaan pertemanan terkirim ke ${user.name}',
                      ),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildFriendsList() {
    return Consumer<FriendProvider>(
      builder: (context, fp, _) {
        if (fp.isLoading && fp.friends.isEmpty) {
          return const Expanded(
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (fp.friends.isEmpty) {
          return const Expanded(
            child: EmptyStateWidget(
              icon: Icons.people_outline,
              title: 'Belum punya teman',
              subtitle: 'Cari dan tambah teman untuk mulai bermain bersama',
            ),
          );
        }
        return Expanded(
          child: RefreshIndicator(
            onRefresh: () => fp.loadFriends(),
            child: ListView.builder(
              padding: const EdgeInsets.only(top: 4),
              itemCount: fp.friends.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Teman Aktif',
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                        ),
                        Text(
                          '${fp.friends.length} Total',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  );
                }

                final friend = fp.friends[index - 1];
                return _FriendItem(
                  friend: friend,
                  onChat: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ChatDetailPage(
                          otherUser: friend,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildRequestsTab() {
    return Consumer<FriendProvider>(
      builder: (context, fp, _) {
        if (fp.isLoading &&
            fp.incomingRequests.isEmpty &&
            fp.outgoingRequests.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (fp.errorMessage != null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline, size: 56),
                  const SizedBox(height: 16),
                  Text(
                    fp.errorMessage!,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => fp.loadFriendRequests(),
                    child: const Text('Coba lagi'),
                  ),
                ],
              ),
            ),
          );
        }

        final hasIncoming = fp.incomingRequests.isNotEmpty;
        final hasOutgoing = fp.outgoingRequests.isNotEmpty;

        if (!hasIncoming && !hasOutgoing) {
          return const EmptyStateWidget(
            icon: Icons.person_add_alt_1,
            title: 'Tidak ada permintaan pertemanan',
          );
        }

        return RefreshIndicator(
          onRefresh: () => fp.loadFriendRequests(),
          child: ListView(
            padding: const EdgeInsets.symmetric(vertical: 8),
            children: [
              if (hasIncoming) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: Text(
                    'Masuk',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                ...fp.incomingRequests.map(
                  (req) => _IncomingRequestItem(
                    request: req,
                    onAccept: () => fp.acceptFriendRequest(req.id),
                    onReject: () => fp.rejectFriendRequest(req.id),
                  ),
                ),
              ],
              if (hasOutgoing) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                  child: Text(
                    'Dikirim',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                ...fp.outgoingRequests.map(
                  (req) => _OutgoingRequestItem(request: req),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _FriendItem extends StatelessWidget {
  final UserModel friend;
  final VoidCallback onChat;

  const _FriendItem({required this.friend, required this.onChat});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onChat,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Stack(
              children: [
                SportAvatar(photo: friend.photoUrl, name: friend.name, radius: 24),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: friend.isOnline ? Colors.green : Colors.grey.shade400,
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
                  Text(
                    friend.name,
                    style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _buildFriendSubtitle(friend),
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: Icon(Icons.chat_bubble_outline, color: theme.colorScheme.primary, size: 20),
                onPressed: onChat,
                tooltip: 'Chat',
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _buildFriendSubtitle(UserModel user) {
    final sport = user.favoriteSport;
    final last = user.lastSeen;
    if (sport != null && sport.isNotEmpty && last != null && last.isNotEmpty) {
      return 'Bermain $sport · ${Helpers.getTimeAgo(last)}';
    }
    if (sport != null && sport.isNotEmpty) {
      return 'Bermain $sport';
    }
    if (last != null && last.isNotEmpty) {
      return Helpers.getTimeAgo(last);
    }
    return user.status ?? 'Offline';
  }
}

class _SearchResultItem extends StatelessWidget {
  final UserModel user;
  final VoidCallback onAdd;

  const _SearchResultItem({required this.user, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      leading: SportAvatar(photo: user.photoUrl, name: user.name, radius: 22),
      title: Text(
        user.name,
        style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        '@${user.username}${user.city != null && user.city!.isNotEmpty ? " · ${user.city}" : ""}',
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      trailing: SizedBox(
        height: 32,
        child: FilledButton.tonal(
          onPressed: onAdd,
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            visualDensity: VisualDensity.compact,
          ),
          child: const Text('Tambah'),
        ),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
    );
  }
}

class _IncomingRequestItem extends StatelessWidget {
  final FriendRequestModel request;
  final VoidCallback onAccept;
  final VoidCallback onReject;

  const _IncomingRequestItem({
    required this.request,
    required this.onAccept,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      leading: SportAvatar(
        photo: request.sender?.photoUrl,
        name: request.sender?.name ?? '',
        radius: 22,
      ),
      title: Text(
        request.sender?.name ?? '',
        style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        Helpers.getTimeAgo(request.createdAt!),
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FilledButton(
            onPressed: onAccept,
            style: FilledButton.styleFrom(
              backgroundColor: Colors.green.shade600,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              visualDensity: VisualDensity.compact,
              textStyle: const TextStyle(fontSize: 12),
            ),
            child: const Text('Terima'),
          ),
          const SizedBox(width: 8),
          OutlinedButton(
            onPressed: onReject,
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.red.shade600,
              side: BorderSide(color: Colors.red.shade600),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              visualDensity: VisualDensity.compact,
              textStyle: const TextStyle(fontSize: 12),
            ),
            child: const Text('Tolak'),
          ),
        ],
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
    );
  }
}

class _OutgoingRequestItem extends StatelessWidget {
  final FriendRequestModel request;

  const _OutgoingRequestItem({required this.request});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      leading: SportAvatar(
        photo: request.receiver?.photoUrl,
        name: request.receiver?.name ?? '',
        radius: 22,
      ),
      title: Text(
        request.receiver?.name ?? '',
        style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        Helpers.getTimeAgo(request.createdAt!),
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      trailing: Chip(
        label: const Text('Menunggu'),
        labelStyle: TextStyle(
          fontSize: 12,
          color: theme.colorScheme.onSurfaceVariant,
        ),
        visualDensity: VisualDensity.compact,
        padding: EdgeInsets.zero,
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        side: BorderSide.none,
        backgroundColor: theme.colorScheme.surfaceContainerHighest,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
    );
  }
}
