import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import 'package:social_haven/core/themes/app_theme.dart';
import 'package:social_haven/core/utils/helpers.dart';
import 'package:social_haven/core/widgets/custom_widgets.dart';
import 'package:social_haven/core/widgets/loading_widget.dart';
import 'package:social_haven/core/widgets/sport_app_bar.dart';
import 'package:social_haven/data/models/partner_post_model.dart';
import 'package:social_haven/presentation/providers/friend_provider.dart';
import 'package:social_haven/data/models/user_model.dart';
import 'package:social_haven/presentation/providers/partner_provider.dart';

class PartnersPage extends StatefulWidget {
  const PartnersPage({super.key});

  @override
  State<PartnersPage> createState() => _PartnersPageState();
}

class _PartnersPageState extends State<PartnersPage> {
  final ScrollController _scrollController = ScrollController();
  String _selectedSport = 'Semua';
  final List<String> _sportFilters = [
    'Semua',
    'Futsal',
    'Jogging',
    'Badminton',
  ];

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
          sportType: _selectedSport == 'Semua'
              ? null
              : _selectedSport.toLowerCase(),
        );
      }
    }
  }

  String? _getSportFilter() {
    if (_selectedSport == 'Semua') return null;
    return _selectedSport.toLowerCase();
  }

  Future<void> _sendFriendRequest(PartnerPostModel post) async {
    try {
      final user = UserModel(
        id: post.userId,
        uid: '',
        name: post.userName ?? 'User',
        username: '',
        email: '',
        whatsapp: null,
        gender: null,
        city: post.userCity,
        photo: post.userPhoto,
        favoriteSport: post.userFavoriteSport,
        status: null,
        friendRequestStatus: null,
        lastSeen: null,
        createdAt: null,
        friendCount: 0,
        eventCount: 0,
      );

      await context.read<FriendProvider>().sendFriendRequest(post.userId, user: user);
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
    final partnerProvider = context.watch<PartnerProvider>();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: const SportAppBar(title: Text('Cari Partner')),
      floatingActionButton: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.primaryGradient,
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
        child: FloatingActionButton(
          onPressed: () => Navigator.pushNamed(context, '/partner-create'),
          backgroundColor: Colors.transparent,
          elevation: 4,
          child: const Icon(Icons.add),
        ),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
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
          Expanded(child: _buildContent(partnerProvider)),
        ],
      ),
    );
  }

  Widget _buildContent(PartnerProvider provider) {
    if (provider.isLoading && provider.posts.isEmpty) {
      return const ShimmerList();
    }

    if (provider.posts.isEmpty) {
      return EmptyStateWidget(
        title: 'Belum Ada Postingan',
        subtitle:
            'Belum ada yang mencari partner olahraga.\nBuat postingan sekarang!',
        icon: Icons.groups_outlined,
        actionLabel: 'Buat Posting',
        onAction: () => Navigator.pushNamed(context, '/partner-create'),
      );
    }

    return RefreshIndicator(
      onRefresh: () =>
          provider.loadPosts(sportType: _getSportFilter(), refresh: true),
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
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
            onAddFriend: () => _sendFriendRequest(post),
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

  Color _sportColor(String? sport) {
    switch (sport?.toLowerCase()) {
      case 'futsal':
        return const Color(0xFF2196F3);
      case 'badminton':
        return const Color(0xFF9C27B0);
      case 'jogging':
        return const Color(0xFF4CAF50);
      default:
        return const Color(0xFF1565C0);
    }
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = _sportColor(post.sportType);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Row(
              children: [
                SportAvatar(
                  imageUrl: post.userPhoto,
                  name: post.userName ?? 'User',
                  radius: 22,
                  showBorder: true,
                  borderColor: color.withValues(alpha: 0.3),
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
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(_sportIcon(post.sportType), size: 14, color: color),
                      const SizedBox(width: 4),
                      Text(
                        post.sportType ?? '',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  onTap: () {
                    final text = StringBuffer();
                    text.writeln('🤝 Cari Sobat - Partner Post');
                    text.writeln('${post.userName ?? "User"} mencari partner ${post.sportType ?? ""}');
                    if (post.location != null) text.writeln('Lokasi: ${post.location}');
                    if (post.postDate != null) text.writeln('Tanggal: ${Helpers.formatDate(post.postDate!)}');
                    if (post.postTime != null) text.writeln('Jam: ${Helpers.formatTime(post.postTime!)}');
                    text.writeln('');
                    text.writeln('Yuk gabung di CariSobat!');
                    Share.share(text.toString(), subject: 'Partner Post - ${post.sportType}');
                  },
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.share_outlined, size: 16, color: Theme.of(context).colorScheme.onSurfaceVariant),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (post.location != null || post.postDate != null || post.postTime != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F7FA),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    if (post.location != null)
                      _InfoRow(
                        icon: Icons.location_on_outlined,
                        text: post.location!,
                        color: color,
                      ),
                    if (post.postDate != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: _InfoRow(
                          icon: Icons.calendar_today_outlined,
                          text: Helpers.formatDate(post.postDate!),
                          color: color,
                        ),
                      ),
                    if (post.postTime != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: _InfoRow(
                          icon: Icons.access_time_outlined,
                          text: Helpers.formatTime(post.postTime!),
                          color: color,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          if (post.description != null && post.description!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                post.description!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 40,
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: ElevatedButton(
                      onPressed: onChat,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: EdgeInsets.zero,
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.chat_outlined, size: 18),
                          SizedBox(width: 6),
                          Text('Hubungi', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SizedBox(
                    height: 40,
                    child: ElevatedButton(
                      onPressed: onAddFriend,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).colorScheme.surface,
                        foregroundColor: color,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                          side: BorderSide(color: color.withValues(alpha: 0.3)),
                        ),
                        padding: EdgeInsets.zero,
                        elevation: 0,
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.person_add_outlined, size: 18),
                          SizedBox(width: 6),
                          Text('Tambah Teman', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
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

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;

  const _InfoRow({required this.icon, required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}
