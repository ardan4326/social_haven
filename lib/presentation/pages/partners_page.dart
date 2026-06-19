import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:social_haven/core/utils/helpers.dart';
import 'package:social_haven/core/widgets/custom_widgets.dart';
import 'package:social_haven/core/widgets/loading_widget.dart';
import 'package:social_haven/data/models/partner_post_model.dart';
import 'package:social_haven/presentation/providers/friend_provider.dart';
import 'package:social_haven/presentation/providers/partner_provider.dart';

class PartnersPage extends StatefulWidget {
  const PartnersPage({super.key});

  @override
  State<PartnersPage> createState() => _PartnersPageState();
}

class _PartnersPageState extends State<PartnersPage> {
  final ScrollController _scrollController = ScrollController();
  String _selectedSport = 'Semua';
  final List<String> _sportFilters = ['Semua', 'Futsal', 'Jogging', 'Badminton'];

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PartnerProvider>().loadPosts(refresh: true);
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      final provider = context.read<PartnerProvider>();
      if (!provider.isLoading && provider.hasMore) {
        provider.loadMore(
          sportType: _selectedSport == 'Semua' ? null : _selectedSport.toLowerCase(),
        );
      }
    }
  }

  String? _getSportFilter() {
    if (_selectedSport == 'Semua') return null;
    return _selectedSport.toLowerCase();
  }

  Future<void> _sendFriendRequest(int userId) async {
    try {
      await context.read<FriendProvider>().sendFriendRequest(userId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Permintaan pertemanan terkirim!')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  void _openChat(PartnerPostModel post) {
    Navigator.pushNamed(context, '/chat', arguments: post.userId);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final partnerProvider = context.watch<PartnerProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cari Partner'),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, '/partner-create'),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _sportFilters.map((sport) {
                  final isSelected = _selectedSport == sport;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: CustomChip(
                      label: sport,
                      selected: isSelected,
                      onTap: () {
                        setState(() => _selectedSport = sport);
                        partnerProvider.loadPosts(
                          sportType: _getSportFilter(),
                          refresh: true,
                        );
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          Expanded(
            child: _buildContent(theme, partnerProvider),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(ThemeData theme, PartnerProvider provider) {
    if (provider.isLoading && provider.posts.isEmpty) {
      return const ShimmerList();
    }

    if (provider.posts.isEmpty) {
      return EmptyStateWidget(
        title: 'Belum Ada Postingan',
        subtitle: 'Belum ada yang mencari partner olahraga.\nBuat postingan sekarang!',
        icon: Icons.groups_outlined,
        actionLabel: 'Buat Posting',
        onAction: () => Navigator.pushNamed(context, '/partner-create'),
      );
    }

    return RefreshIndicator(
      onRefresh: () => provider.loadPosts(
        sportType: _getSportFilter(),
        refresh: true,
      ),
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: provider.posts.length + (provider.hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == provider.posts.length) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(),
              ),
            );
          }
          final post = provider.posts[index];
          return _PartnerPostCard(
            post: post,
            onChat: () => _openChat(post),
            onAddFriend: () => _sendFriendRequest(post.userId),
          );
        },
      ),
    );
  }
}

class _PartnerPostCard extends StatelessWidget {
  final PartnerPostModel post;
  final VoidCallback onChat;
  final VoidCallback onAddFriend;

  const _PartnerPostCard({
    required this.post,
    required this.onChat,
    required this.onAddFriend,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SportAvatar(
                  photo: post.userPhotoUrl,
                  name: post.userName ?? 'User',
                  radius: 22,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.userName ?? 'User',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (post.userCity != null)
                        Text(
                          post.userCity!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
                if (post.sportType != null)
                  CustomChip(
                    label: post.sportType!,
                    selected: true,
                  ),
              ],
            ),
            const SizedBox(height: 16),
            if (post.location != null)
              _InfoRow(
                icon: Icons.location_on_outlined,
                text: post.location!,
              ),
            if (post.postDate != null)
              _InfoRow(
                icon: Icons.calendar_today_outlined,
                text: Helpers.formatDate(post.postDate!),
              ),
            if (post.postTime != null)
              _InfoRow(
                icon: Icons.access_time_outlined,
                text: Helpers.formatTime(post.postTime!),
              ),
            if (post.description != null && post.description!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                post.description!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: CustomButton(
                    text: 'Hubungi',
                    onPressed: onChat,
                    icon: Icons.chat_outlined,
                    expanded: true,
                    height: 40,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CustomButton(
                    text: 'Tambah Teman',
                    onPressed: onAddFriend,
                    icon: Icons.person_add_outlined,
                    expanded: true,
                    height: 40,
                    backgroundColor: colorScheme.secondary,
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

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          Icon(icon, size: 16, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
