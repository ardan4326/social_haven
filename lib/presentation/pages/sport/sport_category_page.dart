import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:social_haven/presentation/providers/home_provider.dart';
import 'package:social_haven/presentation/providers/friend_provider.dart';
import 'package:social_haven/presentation/widgets/event_card.dart';
import 'package:social_haven/presentation/widgets/partner_card.dart';
import 'package:social_haven/presentation/widgets/loading_widget.dart';
import 'package:social_haven/core/widgets/custom_widgets.dart';
import 'package:social_haven/core/widgets/sport_app_bar.dart';

class SportCategoryPage extends StatefulWidget {
  final String sportType;
  final String title;

  const SportCategoryPage({
    super.key,
    required this.sportType,
    required this.title,
  });

  @override
  State<SportCategoryPage> createState() => _SportCategoryPageState();
}

class _SportCategoryPageState extends State<SportCategoryPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = context.watch<HomeProvider>();

    final events = provider.events
        .where(
          (e) =>
              (e.sportType ?? '').toLowerCase() ==
              widget.sportType.toLowerCase(),
        )
        .toList();
    final partners = provider.partnerPosts
        .where(
          (p) =>
              (p.sportType ?? '').toLowerCase() ==
              widget.sportType.toLowerCase(),
        )
        .toList();

    return Scaffold(
      appBar: SportAppBar(title: Text(widget.title)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Search bar
            CustomTextField(
              controller: _searchController,
              label: 'Cari olahraga, event, atau partner...',
              prefixIcon: Icons.search,
              onSubmitted: (v) {
                if (v.trim().isEmpty) return;
                Navigator.pushNamed(context, '/user-search');
              },
            ),
            const SizedBox(height: 16),

            // Hero / Banner
            Container(
              height: 160,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: LinearGradient(
                  colors: [
                    theme.colorScheme.primary,
                    theme.colorScheme.primaryContainer,
                  ],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Temukan Partner Olahraga Terbaik Untukmu!',
                            style: theme.textTheme.headlineSmall?.copyWith(
                              color: theme.colorScheme.onPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Bangun komunitas, cari teman tanding, dan jaga kesehatan bersama.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onPrimary.withValues(alpha: 0.9),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () {
                                    Navigator.pushNamed(
                                      context,
                                      '/user-search',
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor:
                                        theme.colorScheme.onPrimary,
                                    foregroundColor: theme.colorScheme.primary,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 12),
                                    child: Text('Mulai Cari'),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              OutlinedButton(
                                onPressed: () => Navigator.pushNamed(
                                  context,
                                  '/event-create',
                                ),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: theme.colorScheme.onPrimary,
                                  side: BorderSide(
                                    color: theme.colorScheme.onPrimary
                                        .withValues(alpha: 0.6),
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Padding(
                                  padding: EdgeInsets.symmetric(
                                    vertical: 12,
                                    horizontal: 12,
                                  ),
                                  child: Text('Buat Event'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // Placeholder image / icon on right
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surface.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.sports_soccer,
                        size: 56,
                        color: theme.colorScheme.onPrimary.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.title,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            const Text(
              'Event Terbaru',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _buildEventsSection(provider, events),

            const SizedBox(height: 24),
            const Text(
              'Partner Olahraga',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _buildPartnersSection(provider, partners, context),

            const SizedBox(height: 24),
          ],
        ),
      ),
      ),
    );
  }

  Widget _buildEventsSection(HomeProvider provider, List events) {
    if (provider.isLoading && events.isEmpty) {
      return SizedBox(
        height: 200,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: 3,
          itemBuilder: (_, _) => const Padding(
            padding: EdgeInsets.only(right: 12),
            child: SportShimmerLoading(width: 280, height: 200),
          ),
        ),
      );
    }

    if (events.isEmpty) {
      return const SizedBox(
        height: 80,
        child: Center(child: Text('Belum ada event untuk kategori ini')),
      );
    }

    return SizedBox(
      height: 220,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: events.length,
        itemBuilder: (context, index) {
          final event = events[index];
          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: SizedBox(
              width: 280,
              child: SportEventCard(
                event: event,
                onDetail: () {
                  Navigator.pushNamed(
                    context,
                    '/event-detail',
                    arguments: event.id,
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPartnersSection(
    HomeProvider provider,
    List partners,
    BuildContext context,
  ) {
    if (provider.isLoading && partners.isEmpty) {
      return SizedBox(
        height: 160,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: 3,
          itemBuilder: (_, _) => const Padding(
            padding: EdgeInsets.only(right: 12),
            child: SportShimmerLoading(width: 240, height: 160),
          ),
        ),
      );
    }

    if (partners.isEmpty) {
      return const SizedBox(
        height: 80,
        child: Center(child: Text('Belum ada partner untuk kategori ini')),
      );
    }

    return SizedBox(
      height: 160,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: partners.length,
        itemBuilder: (context, index) {
          final post = partners[index];
          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: SizedBox(
              width: 240,
              child: PartnerUserCard(
                post: post,
                onViewProfile: () {
                  Navigator.pushNamed(
                    context,
                    '/user-profile',
                    arguments: post.userId,
                  );
                },
                onAddFriend: () async {
                  final friendProvider = context.read<FriendProvider>();
                  await friendProvider.sendFriendRequest(post.userId);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Permintaan pertemanan terkirim'),
                      ),
                    );
                  }
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
