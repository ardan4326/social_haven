import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:social_haven/presentation/providers/event_provider.dart';
import 'package:social_haven/presentation/providers/partner_provider.dart';
import 'package:social_haven/presentation/widgets/event_card.dart';
import 'package:social_haven/presentation/widgets/partner_card.dart';
import 'package:social_haven/presentation/widgets/loading_widget.dart';
import 'package:social_haven/core/widgets/custom_widgets.dart';

class SportCategoryPage extends StatefulWidget {
  final String sportType;
  final String title;

  const SportCategoryPage({super.key, required this.sportType, required this.title});

  @override
  State<SportCategoryPage> createState() => _SportCategoryPageState();
}

class _SportCategoryPageState extends State<SportCategoryPage> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshData();
    });
  }

  Future<void> _refreshData() async {
    await Future.wait([
      context.read<EventProvider>().loadEvents(sportType: widget.sportType.toLowerCase(), refresh: true),
      context.read<PartnerProvider>().loadPosts(sportType: widget.sportType.toLowerCase(), refresh: true),
    ]);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final eventProvider = context.watch<EventProvider>();
    final partnerProvider = context.watch<PartnerProvider>();
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: Colors.white,
      body: RefreshIndicator(
        onRefresh: _refreshData,
        child: CustomScrollView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverAppBar(
              expandedHeight: 200,
              floating: false,
              pinned: true,
              backgroundColor: colorScheme.primary,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: BoxDecoration(
                    color: colorScheme.primary,
                  ),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: CustomPaint(
                          painter: DotPatternPainter(Colors.white.withValues(alpha: 0.15)),
                        ),
                      ),
                      SafeArea(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const SizedBox(height: 40),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 24),
                              child: Text(
                                widget.title,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 24),
                              child: Text(
                                'Temukan teman tanding dan event ${widget.title}',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.8),
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(80),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                  ),
                  child: CustomTextField(
                    controller: _searchController,
                    label: 'Cari di ${widget.title}...',
                    prefixIcon: Icons.search,
                    onChanged: (value) {
                      context.read<EventProvider>().loadEvents(
                            sportType: widget.sportType.toLowerCase(),
                            search: value,
                            refresh: true,
                          );
                    },
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Event ${widget.title} Terbaru',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pushNamed(context, '/events'),
                          child: const Text('Lihat Semua'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildEventsSection(eventProvider),
                    const SizedBox(height: 32),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Partner ${widget.title}',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pushNamed(context, '/user-search'),
                          child: const Text('Cari'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildPartnersSection(partnerProvider),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEventsSection(EventProvider provider) {
    if (provider.isLoading) {
      return const SportShimmerLoading(height: 200);
    }

    if (provider.events.isEmpty) {
      return _EmptyMini(message: 'Belum ada event ${widget.title}');
    }

    return SizedBox(
      height: 280,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: provider.events.length,
        itemBuilder: (context, index) {
          final event = provider.events[index];
          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: SizedBox(
              width: 260,
              child: SportEventCard(
                event: event,
                onDetail: () => Navigator.pushNamed(context, '/event-detail', arguments: event.id),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPartnersSection(PartnerProvider provider) {
    if (provider.isLoading) {
      return const SportShimmerLoading(height: 150);
    }

    if (provider.posts.isEmpty) {
      return _EmptyMini(message: 'Belum ada partner ${widget.title}');
    }

    return SizedBox(
      height: 160,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: provider.posts.length,
        itemBuilder: (context, index) {
          final post = provider.posts[index];
          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: SizedBox(
              width: 280,
              child: PartnerUserCard(
                post: post,
                onViewProfile: () => Navigator.pushNamed(context, '/user-profile', arguments: post.userId),
                onAddFriend: () {
                  // Implement add friend logic or navigate to profile
                  Navigator.pushNamed(context, '/user-profile', arguments: post.userId);
                },
              ),
            ),
          );
        },
      ),
    );
  }
}

class _EmptyMini extends StatelessWidget {
  final String message;
  const _EmptyMini({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(child: Text(message, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant))),
    );
  }
}


