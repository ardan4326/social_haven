import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';

import 'package:social_haven/presentation/providers/home_provider.dart';
import 'package:social_haven/presentation/providers/place_provider.dart';
import 'package:social_haven/presentation/providers/friend_provider.dart';
import 'package:social_haven/presentation/widgets/event_card.dart';
import 'package:social_haven/presentation/widgets/place_card.dart';
import 'package:social_haven/presentation/widgets/loading_widget.dart';
import 'package:social_haven/core/widgets/custom_widgets.dart';
import 'package:social_haven/core/constants/api_constants.dart';
import 'package:social_haven/core/helpers.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final homeProvider = context.read<HomeProvider>();
    final friendProvider = context.read<FriendProvider>();
    final placeProvider = context.read<PlaceProvider>();

    await homeProvider.loadHomeData();

    if (!mounted) return;
    friendProvider.loadFriends();

    Position? position;
    try {
      position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.low),
      );
    } catch (_) {}

    if (position != null && mounted) {
      await homeProvider.updateMyLocation(
        latitude: position.latitude,
        longitude: position.longitude,
      );
      if (!mounted) return;
      await placeProvider.loadPlaces(
        lat: position.latitude,
        lng: position.longitude,
      );
      if (!mounted) return;
      await homeProvider.loadNearbyUsers(
        lat: position.latitude,
        lng: position.longitude,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final homeProvider = context.watch<HomeProvider>();
    final friendProvider = context.watch<FriendProvider>();
    final placeProvider = context.watch<PlaceProvider>();

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          final homeProv = context.read<HomeProvider>();
          final placeProv = context.read<PlaceProvider>();
          await homeProv.refresh();
          Position? position;
          try {
            position = await Geolocator.getCurrentPosition(
              locationSettings: const LocationSettings(accuracy: LocationAccuracy.low),
            );
          } catch (_) {}
          if (position != null) {
            if (!mounted) return;
            await homeProv.updateMyLocation(
              latitude: position.latitude,
              longitude: position.longitude,
            );
            if (!mounted) return;
            await placeProv.loadPlaces(
              lat: position.latitude,
              lng: position.longitude,
            );
            if (!mounted) return;
            await homeProv.loadNearbyUsers(
              lat: position.latitude,
              lng: position.longitude,
            );
          }
        },
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 80,
              floating: true,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                title: Text(
                  'SportMate',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onPrimary,
                  ),
                ),
                background: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [colorScheme.primary, colorScheme.primary.withValues(alpha: 0.8)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: CustomPaint(
                    painter: DotPatternPainter(colorScheme.onPrimary.withValues(alpha: 0.1)),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Text(
                  'Temukan partner olahraga terbaik untukmu!',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
            // Hero / Banner
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: LinearGradient(
                      colors: [colorScheme.primary, colorScheme.primary.withValues(alpha: 0.8)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: colorScheme.primary.withValues(alpha: 0.2),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: CustomPaint(
                          painter: DotPatternPainter(colorScheme.onPrimary.withValues(alpha: 0.05)),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Temukan Partner!',
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      color: colorScheme.onPrimary,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Jaga kesehatan bersama.',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: colorScheme.onPrimary.withValues(alpha: 0.8),
                                      fontSize: 11,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      ElevatedButton(
                                        onPressed: () => Navigator.pushNamed(context, '/user-search'),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: colorScheme.onPrimary,
                                          foregroundColor: colorScheme.primary,
                                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                          minimumSize: Size.zero,
                                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                        ),
                                        child: const Text('Cari', style: TextStyle(fontSize: 12)),
                                      ),
                                      const SizedBox(width: 8),
                                      OutlinedButton(
                                        onPressed: () => Navigator.pushNamed(context, '/event-create'),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: colorScheme.onPrimary,
                                          side: BorderSide(color: colorScheme.onPrimary.withValues(alpha: 0.6)),
                                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                          minimumSize: Size.zero,
                                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                        ),
                                        child: const Text('Buat Event', style: TextStyle(fontSize: 12)),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(left: 8),
                              child: Icon(Icons.sports_soccer, size: 40, color: colorScheme.onPrimary.withValues(alpha: 0.5)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
                child: _buildStatisticsSection(homeProvider, friendProvider, theme),
              ),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
                child: _SectionHeader(title: 'Event Terbaru', onSeeAll: () {
                  Navigator.pushNamed(context, '/events');
                }),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _buildEventsSection(homeProvider, theme),
              ),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
                child: _SectionHeader(title: 'Teman & Partner', onSeeAll: () {
                  Navigator.pushNamed(context, '/friends');
                }),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _buildPeopleSection(homeProvider, friendProvider, theme),
              ),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
                child: _SectionHeader(title: 'User Terdekat'),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _buildNearbyUsersSection(homeProvider, theme),
              ),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
                child: _SectionHeader(title: 'Tempat Olahraga Terdekat'),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _buildPlacesSection(placeProvider, theme),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
    );
  }

  Widget _buildEventsSection(HomeProvider provider, ThemeData theme) {
    if (provider.isLoading && provider.events.isEmpty) {
      return SizedBox(
        height: 380,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: 3,
          itemBuilder: (_, _) => const Padding(
            padding: EdgeInsets.only(right: 12),
            child: SportShimmerLoading(
              width: 280,
              height: 380,
            ),
          ),
        ),
      );
    }

    if (provider.events.isEmpty) {
      return const SizedBox(height: 100);
    }

    return SizedBox(
      height: 380,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: provider.events.length > 5 ? 5 : provider.events.length,
        itemBuilder: (context, index) {
          final event = provider.events[index];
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

  Widget _buildPeopleSection(HomeProvider homeProvider, FriendProvider friendProvider, ThemeData theme) {
    // build unified list of people: partner posters + friends
    final List<_PeopleItem> people = [];

    for (final post in homeProvider.partnerPosts) {
      if (!people.any((p) => p.id == post.userId)) {
        people.add(_PeopleItem(
          id: post.userId,
          name: post.userName ?? 'Tidak dikenal',
          photo: post.userPhoto,
          sportType: post.sportType,
          city: post.userCity,
          favoriteSport: post.userFavoriteSport,
        ));
      }
    }

    for (final friend in friendProvider.friends) {
      if (!people.any((p) => p.id == friend.id)) {
        people.add(_PeopleItem(
          id: friend.id,
          name: friend.name,
          photo: friend.photo,
          city: friend.city,
          favoriteSport: friend.favoriteSport,
        ));
      }
    }

    if ((homeProvider.isLoading || friendProvider.isLoading) && people.isEmpty) {
      return SizedBox(
        height: 80,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: 5,
          itemBuilder: (_, _) => const Padding(
            padding: EdgeInsets.only(right: 12),
            child: SportShimmerLoading(
              width: 60,
              height: 60,
              borderRadius: 30,
            ),
          ),
        ),
      );
    }

    if (people.isEmpty) {
      return EmptyStateWidget(
        icon: Icons.people_outline_rounded,
        title: 'Belum ada teman atau partner',
        subtitle: 'Ayo cari teman olahraga baru!',
      );
    }

    return SizedBox(
      height: 120,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: people.length,
        itemBuilder: (context, index) {
          final person = people[index];
          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: () {
                Navigator.pushNamed(
                  context,
                  '/user-profile',
                  arguments: person.id,
                );
              },
              child: _CompactPeopleCard(person: person),
            ),
          );
        },
      ),
    );
  }

  Widget _buildNearbyUsersSection(HomeProvider provider, ThemeData theme) {
    if (provider.nearbyUsers.isEmpty) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      height: 120,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: provider.nearbyUsers.length,
        itemBuilder: (context, index) {
          final user = provider.nearbyUsers[index];
          final subtitle = [
            if (user.distance != null) '${user.distance!.toStringAsFixed(1)} km',
            if (user.favoriteSport != null) user.favoriteSport,
          ].join(' · ');

          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: () {
                Navigator.pushNamed(
                  context,
                  '/user-profile',
                  arguments: user.id,
                );
              },
              child: Container(
                width: 220,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    SportAvatar(
                      photo: user.photoUrl,
                      name: user.name,
                      radius: 28,
                      showBorder: true,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            user.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 4),
                          if (subtitle.isNotEmpty)
                            Text(
                              subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPlacesSection(PlaceProvider provider, ThemeData theme) {
    if (provider.isLoading && provider.places.isEmpty) {
      return const Column(
        children: [
          SportShimmerLoading(width: double.infinity, height: 100),
          SizedBox(height: 8),
          SportShimmerLoading(width: double.infinity, height: 100),
        ],
      );
    }

    if (provider.places.isEmpty) {
      return EmptyStateWidget(
        icon: Icons.map_outlined,
        title: 'Tidak ada tempat',
        subtitle: 'Belum ada tempat olahraga terdekat',
      );
    }

    return Column(
      children: provider.places.take(3).map((place) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: SportPlaceCard(
            place: place,
            onViewMap: () {
              if (place.latitude != null && place.longitude != null) {
                Helpers.openGoogleMaps(
                  place.latitude!,
                  place.longitude!,
                  place.name,
                );
              }
            },
          ),
        );
      }).toList(),
    );
  }
}

Widget _buildStatisticsSection(HomeProvider provider, FriendProvider friendProvider, ThemeData theme) {
  final totalEvents = provider.events.length;
  final totalPartners = provider.partnerPosts.length;
  final totalFriends = friendProvider.friends.length;
  final todayEvents = provider.events.where((e) => e.eventDate == DateTime.now().toIso8601String().split('T').first).length;

  return Column(
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _StatCard(icon: Icons.event, label: 'Total Event', value: totalEvents.toString()),
          const SizedBox(width: 8),
          _StatCard(icon: Icons.person, label: 'Total Partner', value: totalPartners.toString()),
          const SizedBox(width: 8),
          _StatCard(icon: Icons.people, label: 'Teman', value: totalFriends.toString()),
          const SizedBox(width: 8),
          _StatCard(icon: Icons.calendar_today, label: 'Event Hari Ini', value: todayEvents.toString()),
        ],
      ),
      const SizedBox(height: 12),
    ],
  );
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _StatCard({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, color: theme.colorScheme.primary, size: 20),
            const SizedBox(height: 4),
            Text(value, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold)),
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontSize: 9,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _CompactPeopleCard extends StatelessWidget {
  final _PeopleItem person;

  const _CompactPeopleCard({required this.person});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final subtitle = [
      if (person.city != null) person.city,
      if (person.favoriteSport != null) person.favoriteSport,
    ].join(' · ');

    return Container(
      width: 220,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          SportAvatar(
            photo: person.photoUrl,
            name: person.name,
            radius: 28,
            showBorder: true,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  person.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                if (subtitle.isNotEmpty)
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PeopleItem {
  final int id;
  final String name;
  final String? photo;
  final String? sportType;
  final String? city;
  final String? favoriteSport;

  _PeopleItem({
    required this.id,
    required this.name,
    this.photo,
    this.sportType,
    this.city,
    this.favoriteSport,
  });

  String? get photoUrl {
    if (photo == null) return null;
    if (photo!.startsWith('http://') || photo!.startsWith('https://')) return photo;
    return '${ApiConstants.baseUrl}${ApiConstants.uploads}$photo';
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onSeeAll;

  const _SectionHeader({required this.title, this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        if (onSeeAll != null)
          TextButton(
            onPressed: onSeeAll,
            child: const Text('Lihat Semua'),
          ),
      ],
    );
  }
}


