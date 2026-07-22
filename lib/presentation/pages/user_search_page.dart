import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:social_haven/core/widgets/sport_app_bar.dart';
import 'package:social_haven/presentation/providers/friend_provider.dart';
import 'package:social_haven/data/models/user_model.dart';
import 'package:social_haven/presentation/widgets/sport_avatar.dart';
import 'package:social_haven/presentation/widgets/empty_state_widget.dart';

class UserSearchPage extends StatefulWidget {
  const UserSearchPage({super.key});

  @override
  State<UserSearchPage> createState() => _UserSearchPageState();
}

class _UserSearchPageState extends State<UserSearchPage> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  Timer? _debounce;
  bool _hasSearched = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _searchFocus.requestFocus();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    _debounce?.cancel();
    if (query.trim().isEmpty) {
      setState(() => _hasSearched = false);
      return;
    }

    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (mounted) {
        setState(() => _hasSearched = true);
        context.read<FriendProvider>().searchUsers(query.trim());
      }
    });
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() => _hasSearched = false);
    context.read<FriendProvider>().clearSearchResults();
    _searchFocus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const SportAppBar(title: Text('Cari Pengguna')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              focusNode: _searchFocus,
              onChanged: _onSearchChanged,
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'Cari berdasarkan nama atau username...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: _clearSearch,
                      )
                    : null,
                filled: true,
                fillColor: const Color(0xFFF0F2F5),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFF1565C0), width: 1.5),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          Expanded(child: _buildResults()),
        ],
      ),
    );
  }

  Widget _buildResults() {
    if (!_hasSearched) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.person_search,
              size: 64,
              color: Theme.of(
                context,
              ).colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'Cari pengguna untuk ditambahkan',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    return Consumer<FriendProvider>(
      builder: (context, fp, _) {
        if (fp.isLoading) {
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
                    onPressed: () {
                      final query = _searchController.text.trim();
                      if (query.isNotEmpty) {
                        context.read<FriendProvider>().searchUsers(query);
                      }
                    },
                    child: const Text('Coba lagi'),
                  ),
                ],
              ),
            ),
          );
        }

        if (fp.searchResults.isEmpty) {
          return const EmptyStateWidget(
            icon: Icons.search_off,
            title: 'Pengguna tidak ditemukan',
            subtitle: 'Coba gunakan kata kunci lain',
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.only(top: 4, bottom: 16),
          itemCount: fp.searchResults.length,
          itemBuilder: (context, index) {
            final user = fp.searchResults[index];
            return _UserSearchResultItem(
              user: user,
              onAdd: () async {
                await fp.sendFriendRequest(user.id, user: user);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Permintaan pertemanan terkirim ke ${user.name}',
                      ),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              },
            );
          },
        );
      },
    );
  }
}

class _UserSearchResultItem extends StatefulWidget {
  final UserModel user;
  final VoidCallback onAdd;

  const _UserSearchResultItem({required this.user, required this.onAdd});

  @override
  State<_UserSearchResultItem> createState() => _UserSearchResultItemState();
}

class _UserSearchResultItemState extends State<_UserSearchResultItem> {
  late String? _requestStatus;

  @override
  void initState() {
    super.initState();
    _requestStatus = widget.user.friendRequestStatus;
  }

  @override
  void didUpdateWidget(covariant _UserSearchResultItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.user.id != widget.user.id) {
      _requestStatus = widget.user.friendRequestStatus;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListTile(
      leading: SportAvatar(
        photo: widget.user.photoUrl,
        name: widget.user.name,
        radius: 24,
      ),
      title: Text(
        widget.user.name,
        style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '@${widget.user.username}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          if (widget.user.city != null && widget.user.city!.isNotEmpty)
            Row(
              children: [
                Icon(
                  Icons.location_on_outlined,
                  size: 14,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 2),
                Text(
                  widget.user.city!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
        ],
      ),
      trailing: _buildTrailing(theme),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      onTap: () {
        Navigator.pushNamed(
          context,
          '/user-profile',
          arguments: widget.user.id,
        );
      },
    );
  }

  Widget? _buildTrailing(ThemeData theme) {
    if (_requestStatus == 'pending') {
      return Chip(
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
      );
    }

    if (_requestStatus == 'accepted' || _requestStatus == 'friends') {
      return Chip(
        label: const Text('Teman'),
        labelStyle: TextStyle(fontSize: 12, color: Colors.green.shade700),
        visualDensity: VisualDensity.compact,
        padding: EdgeInsets.zero,
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        side: BorderSide.none,
        backgroundColor: Colors.green.shade50,
      );
    }

    return SizedBox(
      height: 32,
      child: FilledButton.tonal(
        onPressed: () {
          setState(() => _requestStatus = 'pending');
          widget.onAdd();
        },
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          visualDensity: VisualDensity.compact,
        ),
        child: const Text('Tambah'),
      ),
    );
  }
}
