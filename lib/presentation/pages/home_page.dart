import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:social_haven/data/models/event_model.dart';
import 'package:social_haven/presentation/providers/home_provider.dart';
import 'package:social_haven/presentation/providers/notification_provider.dart';
import 'package:social_haven/presentation/providers/place_provider.dart';
import 'package:social_haven/presentation/providers/friend_provider.dart';
import 'package:social_haven/presentation/providers/auth_provider.dart';
import 'package:social_haven/core/themes/app_theme.dart';
import 'package:social_haven/core/utils/image_helper.dart';
import 'package:social_haven/presentation/widgets/event_card.dart';
import 'package:social_haven/presentation/widgets/place_card.dart';
import 'package:social_haven/presentation/widgets/loading_widget.dart';
import 'package:social_haven/core/widgets/custom_widgets.dart';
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

    final authProv = context.read<AuthProvider>();
    final userId = authProv.user?.id;
    if (userId != null) {
      final notifProv = context.read<NotificationProvider>();
      notifProv.listenToNotifications(userId);
    }

    Position? position;
    try {
      position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
        ),
      );
    } catch (_) {}

    if (position != null && mounted) {
      await placeProvider.loadPlaces(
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

    return LayoutBuilder(
      builder: (context, constraints) {
        final contentWidth = constraints.maxWidth > 900
            ? 900.0
            : constraints.maxWidth;
        return Center(
          child: SizedBox(
            width: contentWidth,
            child: RefreshIndicator(
              onRefresh: () async {
                final homeProv = context.read<HomeProvider>();
                final placeProv = context.read<PlaceProvider>();
                await homeProv.refresh();
                Position? position;
                try {
                  position = await Geolocator.getCurrentPosition(
                    locationSettings: const LocationSettings(
                      accuracy: LocationAccuracy.low,
                    ),
                  );
                } catch (_) {}
                if (position != null) {
                  if (!mounted) return;
                  await placeProv.loadPlaces(
                    lat: position.latitude,
                    lng: position.longitude,
                  );
                }
              },
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  16,
                  12,
                  16,
                  16 +
                      MediaQuery.of(context).padding.bottom +
                      kBottomNavigationBarHeight +
                      64,
                ),
                children: [
                  // Header row (icon + app name)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: const BoxDecoration(
                            gradient: AppTheme.primaryGradient,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.sports_soccer,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Cari',
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: colorScheme.onSurface,
                                fontSize: 20,
                              ),
                            ),
                            Text(
                              'Sobat',
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: colorScheme.primary,
                                fontSize: 20,
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        Consumer<NotificationProvider>(
                          builder: (context, notifier, child) {
                            final count = notifier.unreadCount;
                            return Stack(
                              alignment: Alignment.center,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.notifications_none),
                                  onPressed: () => Navigator.pushNamed(
                                    context,
                                    '/notifications',
                                  ),
                                ),
                                if (count > 0)
                                  Positioned(
                                    right: 6,
                                    top: 8,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: colorScheme.primary,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      constraints: const BoxConstraints(
                                        minWidth: 20,
                                        minHeight: 16,
                                      ),
                                      child: Text(
                                        count > 9 ? '9+' : '$count',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  ),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Temukan partner olahraga terbaik untukmu!',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Responsive Hero / Banner
                  LayoutBuilder(
                    builder: (context, b) {
                      final w = b.maxWidth;
                      if (w < 520) {
                        // Small (narrow) hero: simpler stacked layout to avoid overflow
                        return ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Stack(
                            children: [
                              Positioned.fill(
                                child: AppImage(
                                  url: 'https://images.openai.com/static-rsc-4/blmJHTO0MeA1nLSYZGfH3pLugcp9W-xtXC0-RcrjhObQ1xMeMSqltW4v3cove5SuU0n0DfTbVwtnUfoKqGoWuQnbMNS-lh9OUv_G4CZEcMTTIEq2XWx8bpd53xyYP4oVgaKYqIdr_YXz95GA1lelw9PFxCvLwBXXBQdoscuRx4tQmryPQayfK-5UjrxpF6Fb?purpose=fullsize',
                                  fit: BoxFit.cover,
                                  placeholder: Container(color: colorScheme.primary),
                                  errorBuilder: (_) => Container(color: colorScheme.primary),
                                ),
                              ),
                              Positioned.fill(
                                child: Container(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        colorScheme.primary.withValues(alpha: 0.88),
                                        colorScheme.primaryContainer
                                            .withValues(alpha: 0.72),
                                      ],
                                      begin: Alignment.centerLeft,
                                      end: Alignment.centerRight,
                                    ),
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Temukan Partner Olahraga Terbaik Untukmu!',
                                      style: theme.textTheme.titleMedium
                                          ?.copyWith(
                                            color: colorScheme.onPrimary,
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      'Bangun komunitas, cari teman tanding, dan jaga kesehatan bersama CariSobat.',
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: colorScheme.onPrimary
                                                .withValues(alpha: 0.95),
                                          ),
                                    ),
                                    const SizedBox(height: 12),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: ElevatedButton(
                                            onPressed: () =>
                                                Navigator.pushNamed(
                                                  context,
                                                  '/user-search',
                                                ),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor:
                                                  colorScheme.surface,
                                              foregroundColor:
                                                  colorScheme.primary,
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    vertical: 12,
                                                  ),
                                              elevation: 0,
                                            ),
                                            child: const Text('Mulai Cari'),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: OutlinedButton(
                                            onPressed: () =>
                                                Navigator.pushNamed(
                                                  context,
                                                  '/event-create',
                                                ),
                                            style: OutlinedButton.styleFrom(
                                              foregroundColor: Colors.white,
                                              side: BorderSide(
                                                color: Colors.white.withValues(alpha: 0.7),
                                              ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    vertical: 12,
                                                  ),
                                            ),
                                            child: const Text('Buat Event'),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: Container(
                                        height: 92,
                                        width: double.infinity,
                                        color: Colors.black26,
                                        child: Center(
                                          child: Icon(
                                            Icons.sports_soccer,
                                            size: 48,
                                            color: Colors.white.withValues(alpha: 0.95),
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

                      // Large hero: image background with blue overlay
                      return ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: SizedBox(
                          height: 200,
                          child: Stack(
                            children: [
                              Positioned.fill(
                                child: AppImage(
                                  url: 'https://images.openai.com/static-rsc-4/blmJHTO0MeA1nLSYZGfH3pLugcp9W-xtXC0-RcrjhObQ1xMeMSqltW4v3cove5SuU0n0DfTbVwtnUfoKqGoWuQnbMNS-lh9OUv_G4CZEcMTTIEq2XWx8bpd53xyYP4oVgaKYqIdr_YXz95GA1lelw9PFxCvLwBXXBQdoscuRx4tQmryPQayfK-5UjrxpF6Fb?purpose=fullsize',
                                  fit: BoxFit.cover,
                                  placeholder: Container(color: colorScheme.primary),
                                  errorBuilder: (_) => Container(color: colorScheme.primary),
                                ),
                              ),
                              Positioned.fill(
                                child: Container(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        colorScheme.primary.withValues(alpha: 0.88),
                                        colorScheme.primaryContainer
                                            .withValues(alpha: 0.72),
                                      ],
                                      begin: Alignment.centerLeft,
                                      end: Alignment.centerRight,
                                    ),
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(12),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Expanded(
                                      flex: 3,
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            'Temukan Partner Olahraga Terbaik Untukmu!',
                                            style: theme.textTheme.titleLarge
                                                ?.copyWith(
                                                  color: colorScheme.onPrimary,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 18,
                                                ),
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            'Bangun komunitas, cari teman tanding, dan jaga kesehatan bersama CariSobat.',
                                            style: theme.textTheme.bodyMedium
                                                ?.copyWith(
                                                  color: colorScheme.onPrimary
                                                      .withValues(alpha: 0.95),
                                                  fontSize: 13,
                                                ),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 12),
                                          Row(
                                            children: [
                                              ElevatedButton(
                                                onPressed: () =>
                                                    Navigator.pushNamed(
                                                      context,
                                                      '/user-search',
                                                    ),
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: Colors.white,
                                                  foregroundColor:
                                                      colorScheme.primary,
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          12,
                                                        ),
                                                  ),
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 16,
                                                        vertical: 10,
                                                      ),
                                                  elevation: 0,
                                                ),
                                                child: const Text(
                                                  'Mulai Cari',
                                                  style: TextStyle(
                                                    fontSize: 13,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              OutlinedButton(
                                                onPressed: () =>
                                                    Navigator.pushNamed(
                                                      context,
                                                      '/event-create',
                                                    ),
                                                style: OutlinedButton.styleFrom(
                                                  foregroundColor: Colors.white,
                                                  side: BorderSide(
                                                    color: Colors.white
                                                        .withValues(alpha: 0.7),
                                                  ),
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          12,
                                                        ),
                                                  ),
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 16,
                                                        vertical: 10,
                                                      ),
                                                ),
                                                child: const Text(
                                                  'Buat Event',
                                                  style: TextStyle(
                                                    fontSize: 13,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      flex: 2,
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(12),
                                        child: Container(
                                          height: double.infinity,
                                          color: Colors.black26,
                                          child: Center(
                                            child: Icon(
                                              Icons.sports_soccer,
                                              size: 64,
                                              color: Colors.white.withValues(alpha: 0.95),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 20),

                  // Kategori Olahraga
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Kategori Olahraga',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // gradient category cards
                  LayoutBuilder(
                    builder: (context, b) {
                      int countForSport(String sport) {
                        return homeProvider.events
                            .where(
                              (e) =>
                                  (e.sportType ?? '').toLowerCase() ==
                                  sport.toLowerCase(),
                            )
                            .length;
                      }

                      final categories = [
                        ('Futsal', Icons.sports_soccer, countForSport('Futsal'),
                            const [Color(0xFF2196F3), Color(0xFF00BCD4)]),
                        ('Badminton', Icons.sports_tennis, countForSport('Badminton'),
                            const [Color(0xFF9C27B0), Color(0xFFE040FB)]),
                        ('Jogging', Icons.directions_run, countForSport('Jogging'),
                            const [Color(0xFF4CAF50), Color(0xFF009688)]),
                      ];

                      return Row(
                        children: categories.map((c) {
                          return Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                left: c.$1 == 'Futsal' ? 0 : 6,
                                right: c.$1 == 'Jogging' ? 0 : 6,
                              ),
                              child: _SportCategoryCard(
                                label: c.$1,
                                icon: c.$2,
                                eventCount: c.$3,
                                gradientColors: c.$4,
                                onTap: () => Navigator.pushNamed(
                                  context,
                                  '/events-filtered',
                                  arguments: c.$1,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),

                  const SizedBox(height: 24),

                  _buildFilteredEventsSection(
                    provider: homeProvider,
                    theme: theme,
                    sportType: 'Futsal',
                    title: 'Event Futsal',
                  ),
                  const SizedBox(height: 20),

                  _buildFilteredEventsSection(
                    provider: homeProvider,
                    theme: theme,
                    sportType: 'Badminton',
                    title: 'Event Badminton',
                  ),
                  const SizedBox(height: 20),

                  _buildFilteredEventsSection(
                    provider: homeProvider,
                    theme: theme,
                    sportType: 'Jogging',
                    title: 'Event Jogging',
                  ),

                  const SizedBox(height: 24),
                  _SectionHeader(
                    title: 'Teman & Partner',
                    onSeeAll: () {
                      Navigator.pushNamed(context, '/friends', arguments: false);
                    },
                  ),
                  const SizedBox(height: 12),
                  _buildPeopleSection(homeProvider, friendProvider, theme),

                  const SizedBox(height: 12),
                  // statistics moved below partner to match screenshot
                  _buildStatisticsSection(homeProvider, theme, onlineCount: friendProvider.friends.where((f) => f.isOnline).length),

                  const SizedBox(height: 24),
                  _SectionHeader(
                    title: 'Tempat Olahraga Terdekat',
                    onSeeAll: () {
                      Navigator.pushNamed(context, '/places');
                    },
                  ),
                  const SizedBox(height: 12),
                  _buildPlacesSection(placeProvider, theme),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildFilteredEventsSection({
    required HomeProvider provider,
    required ThemeData theme,
    required String sportType,
    required String title,
  }) {
    final filtered = provider.events
        .where(
          (e) =>
              (e.sportType ?? '').toLowerCase() ==
              sportType.toLowerCase(),
        )
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(title: title),
        const SizedBox(height: 10),
        _buildEventList(provider, filtered, theme, sportType),
      ],
    );
  }

  Widget _buildEventList(
    HomeProvider provider,
    List<EventModel> events,
    ThemeData theme,
    String sportType,
  ) {
    final screenH = MediaQuery.of(context).size.height;
    final listHeight = (screenH * 0.30).clamp(220.0, 300.0);

    if (provider.isLoading && provider.events.isEmpty) {
      return SizedBox(
        height: listHeight,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: 3,
          itemBuilder: (_, __) => Padding(
            padding: const EdgeInsets.only(right: 12),
            child: SportShimmerLoading(width: 280, height: listHeight),
          ),
        ),
      );
    }

    if (events.isEmpty) {
      return SizedBox(
        height: 80,
        child: Center(
          child: Text(
            'Belum ada event $sportType',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      );
    }

    return SizedBox(
      height: listHeight,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: events.length > 5 ? 5 : events.length,
        itemBuilder: (context, index) {
          final event = events[index];
          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: SizedBox(
              width: 280,
              height: listHeight,
              child: SportEventCard(
                event: event,
                gradientColors: _sportGradient(sportType),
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

  List<Color>? _sportGradient(String sport) {
    const map = {
      'Futsal': [Color(0xFF2196F3), Color(0xFF00BCD4)],
      'Badminton': [Color(0xFF9C27B0), Color(0xFFE040FB)],
      'Jogging': [Color(0xFF4CAF50), Color(0xFF009688)],
    };
    return map[sport];
  }

  Widget _buildPeopleSection(
    HomeProvider homeProvider,
    FriendProvider friendProvider,
    ThemeData theme,
  ) {
    final List<_PeopleItem> people = [];

    for (final post in homeProvider.partnerPosts) {
      if (!people.any((p) => p.id == post.userId)) {
        people.add(
          _PeopleItem(
            id: post.userId,
            name: post.userName ?? 'Tidak dikenal',
            photo: post.userPhoto,
            sportType: post.sportType,
            city: post.userCity,
            favoriteSport: post.userFavoriteSport,
          ),
        );
      }
    }

    for (final friend in friendProvider.friends) {
      if (!people.any((p) => p.id == friend.id)) {
        people.add(
          _PeopleItem(
            id: friend.id,
            name: friend.name,
            photo: friend.photo,
            city: friend.city,
            favoriteSport: friend.favoriteSport,
            isOnline: friend.isOnline,
          ),
        );
      }
    }

    if ((homeProvider.isLoading || friendProvider.isLoading) &&
        people.isEmpty) {
      return SizedBox(
        height: 80,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: 5,
          itemBuilder: (_, _) => const Padding(
            padding: EdgeInsets.only(right: 12),
            child: SportShimmerLoading(width: 60, height: 60, borderRadius: 30),
          ),
        ),
      );
    }

    if (people.isEmpty) {
      return const EmptyStateWidget(
        icon: Icons.people_outline_rounded,
        title: 'Belum ada teman atau partner',
        subtitle: 'Ayo cari teman olahraga baru!',
      );
    }

    return SizedBox(
      height: 140,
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
      return Column(
        children: [
          EmptyStateWidget(
            icon: Icons.map_outlined,
            title: 'Tidak ada tempat',
            subtitle: 'Belum ada tempat olahraga terdekat',
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => Navigator.pushNamed(context, '/place-create'),
            icon: const Icon(Icons.add),
            label: const Text('Tambah Tempat'),
          ),
        ],
      );
    }

    return Column(
      children: provider.places.take(3).map((place) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: SportPlaceCard(
            place: place,
            onDetail: () {
              Navigator.pushNamed(
                context,
                '/place-detail',
                arguments: place.id,
              );
            },
            onViewMap: () async {
              if (place.mapLink != null && place.mapLink!.trim().isNotEmpty) {
                final uri = Uri.tryParse(place.mapLink!.trim());
                if (uri != null && await canLaunchUrl(uri)) {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                  return;
                }
              }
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

Widget _buildStatisticsSection(HomeProvider provider, ThemeData theme, {int onlineCount = 0}) {
  final totalEvents = provider.events.length;
  final totalPartners = provider.partnerPosts.length;
  final todayEvents = provider.events
      .where(
        (e) => e.eventDate == DateTime.now().toIso8601String().split('T').first,
      )
      .length;

  return LayoutBuilder(
    builder: (context, constraints) {
      final max = constraints.maxWidth;
      final cardWidth = (max >= 600) ? (max - 36) / 4 : (max - 36) / 2;
      return Column(
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _StatCard(
                icon: Icons.event,
                label: 'Total Event',
                value: totalEvents.toString(),
                width: cardWidth,
                accentColor: const Color(0xFF1565C0),
              ),
              _StatCard(
                icon: Icons.person,
                label: 'Total Partner',
                value: totalPartners.toString(),
                width: cardWidth,
                accentColor: const Color(0xFF9C27B0),
              ),
              _StatCard(
                icon: Icons.calendar_today,
                label: 'Event Hari Ini',
                value: todayEvents.toString(),
                width: cardWidth,
                accentColor: const Color(0xFF4CAF50),
              ),
              _StatCard(
                icon: Icons.circle,
                label: 'Online Sekarang',
                value: onlineCount.toString(),
                width: cardWidth,
                accentColor: const Color(0xFF00BCD4),
              ),
            ],
          ),
          const SizedBox(height: 12),
        ],
      );
    },
  );
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final double width;
  final Color accentColor;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.width,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: width,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border(
            left: BorderSide(color: accentColor.withValues(alpha: 0.4), width: 3),
          ),
          boxShadow: [
            BoxShadow(
              color: accentColor.withValues(alpha: 0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 20, color: accentColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    value,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    label,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontSize: 12,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SportCategoryCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final int eventCount;
  final List<Color> gradientColors;
  final VoidCallback? onTap;

  const _SportCategoryCard({
    required this.label,
    required this.icon,
    this.eventCount = 0,
    required this.gradientColors,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          height: 130,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              colors: gradientColors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: gradientColors.first.withValues(alpha: 0.3),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                right: -10,
                bottom: -10,
                child: Icon(
                  icon,
                  size: 70,
                  color: Colors.white.withValues(alpha: 0.15),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(icon, color: Colors.white, size: 20),
                        const Spacer(),
                        if (eventCount > 0)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.25),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              eventCount > 99 ? '99+' : '$eventCount',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const Spacer(),
                    Text(
                      label,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      eventCount > 0
                          ? '$eventCount event tersedia'
                          : 'Belum ada event',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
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
      width: 120,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(
            children: [
              SportAvatar(
                imageUrl: person.photoUrl,
                name: person.name,
                radius: 28,
                showBorder: true,
              ),
              if (person.isOnline == true)
                Positioned(
                  right: 2,
                  bottom: 2,
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: theme.colorScheme.surface,
                        width: 2,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            person.name,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          if (subtitle.isNotEmpty)
            Text(
              subtitle,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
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
  final bool? isOnline;

  _PeopleItem({
    required this.id,
    required this.name,
    this.photo,
    this.sportType,
    this.city,
    this.favoriteSport,
    this.isOnline,
  });

  String? get photoUrl => photo;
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
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        if (onSeeAll != null)
          TextButton(onPressed: onSeeAll, child: const Text('Lihat Semua')),
      ],
    );
  }
}
