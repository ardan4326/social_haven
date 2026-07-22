import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:social_haven/core/themes/app_theme.dart';
import 'package:social_haven/core/widgets/sport_app_bar.dart';
import 'package:social_haven/core/widgets/sport_pattern_header.dart';
import 'package:social_haven/core/widgets/sport_pattern_painter.dart';
import 'package:social_haven/presentation/providers/friend_provider.dart';
import 'package:social_haven/presentation/providers/auth_provider.dart';
import 'package:social_haven/data/models/user_model.dart';
import 'package:social_haven/data/models/friend_request_model.dart';
import 'package:social_haven/presentation/widgets/sport_avatar.dart';
import 'package:social_haven/presentation/widgets/empty_state_widget.dart';
import 'package:social_haven/core/helpers.dart';
import 'package:social_haven/presentation/pages/chat_detail_page.dart';

class FriendsPage extends StatefulWidget {
  final bool showChat;
  final bool showBackButton;

  const FriendsPage({super.key, this.showChat = true, this.showBackButton = false});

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
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: SportAppBar(
        title: const Text('Teman'),
        automaticallyImplyLeading: widget.showBackButton,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
            child: TabBar(
              controller: _tabController,
              indicator: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(12),
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              labelColor: Colors.white,
              unselectedLabelColor: Theme.of(context).colorScheme.onSurfaceVariant,
              labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
              dividerColor: Colors.transparent,
              tabs: const [
                Tab(text: 'Teman'),
                Tab(text: 'Permintaan'),
              ],
            ),
          ),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: TabBarView(
            controller: _tabController,
            children: [_buildFriendsTab(), _buildRequestsTab()],
          ),
        ),
      ),
    );
  }

  Widget _buildFriendsTab() {
    return Column(
      children: [
        _buildSearchBar(),
        if (_isSearching) _buildSearchResults() else _buildFriendsList(),
      ],
    );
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
          prefixIcon: const Icon(Icons.search, size: 20),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, size: 18),
                  onPressed: _clearSearch,
                )
              : null,
          filled: true,
          fillColor: Theme.of(context).colorScheme.surfaceContainerHighest,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFF1565C0), width: 1.5),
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

        if (fp.errorMessage != null && fp.searchResults.isEmpty) {
          return Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, size: 56, color: Color(0xFF1976D2)),
                    const SizedBox(height: 16),
                    Text(
                      fp.errorMessage!,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ],
                ),
              ),
            ),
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
            padding: const EdgeInsets.only(top: 4, bottom: 16),
            itemCount: fp.searchResults.length,
            itemBuilder: (context, index) {
              final user = fp.searchResults[index];
              return _SearchResultItem(
                user: user,
                onAdd: () async {
                  await fp.sendFriendRequest(user.id, user: user);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Permintaan terkirim ke ${user.name}'),
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  }
                },
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildFriendsList() {
    final theme = Theme.of(context);
    return Consumer<FriendProvider>(
      builder: (context, fp, _) {
        if (fp.isLoading && fp.friends.isEmpty) {
          return const Expanded(
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (fp.errorMessage != null) {
          return Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, size: 56, color: Color(0xFF1976D2)),
                    const SizedBox(height: 16),
                    Text(
                      fp.errorMessage!,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => fp.loadFriends(),
                      style: FilledButton.styleFrom(backgroundColor: const Color(0xFF1976D2)),
                      child: const Text('Coba lagi'),
                    ),
                  ],
                ),
              ),
            ),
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
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              itemCount: fp.friends.length,
              itemBuilder: (context, index) {
                final friend = fp.friends[index];
                return _FriendItem(
                  key: ValueKey(friend.id),
                  friend: friend,
                  showChat: widget.showChat,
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
          final unauthorized = fp.isUnauthorized;
          return Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline, size: 56, color: Color(0xFF1976D2)),
                  const SizedBox(height: 16),
                  Text(fp.errorMessage!, textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: unauthorized
                        ? () {
                            context.read<AuthProvider>().logout();
                            Navigator.pushReplacementNamed(context, '/login');
                          }
                        : () => fp.loadFriendRequests(),
                    style: FilledButton.styleFrom(backgroundColor: const Color(0xFF1976D2)),
                    child: Text(unauthorized ? 'Masuk' : 'Coba lagi'),
                  ),
                ],
              ),
            ),
          );
        }

        final hasIncoming = fp.incomingRequests.isNotEmpty;
        final hasOutgoing = fp.outgoingRequests.isNotEmpty;

        if (!hasIncoming && !hasOutgoing) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.person_add_alt_1, size: 64, color: Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.4)),
                const SizedBox(height: 16),
                Text('Tidak ada permintaan pertemanan', style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () => fp.loadFriendRequests(),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            children: [
              if (hasIncoming) ...[
                Padding(
                  padding: const EdgeInsets.only(left: 4, top: 8, bottom: 8),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1976D2).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Masuk (${fp.incomingRequests.length})',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF1976D2)),
                        ),
                      ),
                    ],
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
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.only(left: 4, top: 8, bottom: 8),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.orange.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Dikirim (${fp.outgoingRequests.length})',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.orange),
                        ),
                      ),
                    ],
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

// ─── Friend Item ────────────────────────────────────────────────

class _FriendItem extends StatelessWidget {
  final UserModel friend;
  final bool showChat;

  const _FriendItem({required this.friend, this.showChat = true, super.key});

  void _confirmUnfriend(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Hapus Teman'),
        content: Text('Apakah Anda yakin ingin menghapus ${friend.name} dari daftar teman?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<FriendProvider>().unfriend(friend.id);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sport = friend.favoriteSport;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: sportColor(sport).withValues(alpha: 0.12),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          SportPatternHeader(
            sportType: sport,
            height: 44,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(left: 14),
                child: Row(
                  children: [
                    Icon(
                      _sportIcon(sport),
                      size: 16,
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      sport ?? 'Olahraga',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.95),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Material(
            color: Colors.transparent,
            borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
            child: InkWell(
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
              onTap: showChat
                  ? () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ChatDetailPage(otherUser: friend),
                        ),
                      );
                    }
                  : () {
                      Navigator.pushNamed(
                        context,
                        '/user-profile',
                        arguments: friend.id,
                      );
                    },
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 8, 12),
                child: Row(
                  children: [
                    Stack(
                      children: [
                        SportAvatar(photo: friend.photoUrl, name: friend.name, radius: 24),
                        Positioned(
                          right: 2,
                          bottom: 2,
                          child: Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: friend.isOnline ? const Color(0xFF4CAF50) : Colors.grey.shade400,
                              shape: BoxShape.circle,
                              border: Border.all(color: theme.colorScheme.surface, width: 2),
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
                            style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600, fontSize: 15),
                          ),
                          const SizedBox(height: 3),
                          Row(
                            children: [
                              if (friend.city != null && friend.city!.isNotEmpty) ...[
                                Icon(Icons.location_on_outlined, size: 13, color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.6)),
                                const SizedBox(width: 2),
                                Flexible(
                                  child: Text(
                                    friend.city!,
                                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant, fontSize: 12),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (showChat)
                          SizedBox(
                            width: 36,
                            height: 36,
                            child: IconButton(
                              padding: EdgeInsets.zero,
                              icon: Icon(Icons.chat_bubble_outlined, size: 20, color: sportColor(sport)),
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => ChatDetailPage(otherUser: friend),
                                  ),
                                );
                              },
                              tooltip: 'Chat',
                            ),
                          ),
                        SizedBox(
                          width: 36,
                          height: 36,
                          child: IconButton(
                            padding: EdgeInsets.zero,
                            icon: const Icon(Icons.person_remove_outlined, size: 20, color: Colors.red),
                            onPressed: () => _confirmUnfriend(context),
                            tooltip: 'Hapus Teman',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _sportIcon(String? sport) {
    switch (sport?.toLowerCase()) {
      case 'futsal':
        return Icons.sports_soccer_rounded;
      case 'badminton':
        return Icons.sports_tennis_rounded;
      case 'jogging':
        return Icons.directions_run_rounded;
      default:
        return Icons.sports_rounded;
    }
  }
}

// ─── Search Result Item ─────────────────────────────────────────

class _SearchResultItem extends StatelessWidget {
  final UserModel user;
  final VoidCallback onAdd;

  const _SearchResultItem({required this.user, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        leading: SportAvatar(photo: user.photoUrl, name: user.name, radius: 22),
        title: Text(
          user.name,
          style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        subtitle: Text(
          '@${user.username}${user.city != null && user.city!.isNotEmpty ? " · ${user.city}" : ""}',
          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant, fontSize: 12),
        ),
        trailing: Container(
          height: 32,
          decoration: BoxDecoration(
            color: const Color(0xFF1976D2).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: onAdd,
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.person_add_outlined, size: 16, color: Color(0xFF1976D2)),
                    SizedBox(width: 4),
                    Text('Tambah', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF1976D2))),
                  ],
                ),
              ),
            ),
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}

// ─── Incoming Request Item ──────────────────────────────────────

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
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Row(
          children: [
            SportAvatar(photo: request.sender?.photoUrl, name: request.sender?.name ?? '', radius: 24),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    request.sender?.name ?? '',
                    style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    Helpers.getTimeAgo(request.createdAt!),
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant, fontSize: 12),
                  ),
                ],
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 34,
                  decoration: BoxDecoration(
                    color: const Color(0xFF4CAF50),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: onAccept,
                      child: const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.check, size: 16, color: Colors.white),
                            SizedBox(width: 4),
                            Text('Terima', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  height: 34,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.red.shade300),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: onReject,
                      child: const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.close, size: 16, color: Colors.red),
                            SizedBox(width: 4),
                            Text('Tolak', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.red)),
                          ],
                        ),
                      ),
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

// ─── Outgoing Request Item ──────────────────────────────────────

class _OutgoingRequestItem extends StatelessWidget {
  final FriendRequestModel request;

  const _OutgoingRequestItem({required this.request});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Row(
          children: [
            SportAvatar(photo: request.receiver?.photoUrl, name: request.receiver?.name ?? '', radius: 24),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    request.receiver?.name ?? '',
                    style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    Helpers.getTimeAgo(request.createdAt!),
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant, fontSize: 12),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.orange.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.hourglass_bottom, size: 14, color: Colors.orange),
                  SizedBox(width: 4),
                  Text('Menunggu', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.orange)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}