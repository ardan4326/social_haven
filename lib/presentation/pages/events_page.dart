import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:social_haven/core/themes/app_theme.dart';
import 'package:social_haven/core/utils/helpers.dart';
import 'package:social_haven/core/utils/image_helper.dart';
import 'package:social_haven/core/widgets/custom_widgets.dart';
import 'package:social_haven/core/widgets/loading_widget.dart';
import 'package:social_haven/core/widgets/sport_app_bar.dart';
import 'package:social_haven/core/widgets/sport_pattern_painter.dart';
import 'package:social_haven/data/models/event_model.dart';
import 'package:social_haven/presentation/providers/auth_provider.dart';
import 'package:social_haven/presentation/providers/event_provider.dart';

class EventsPage extends StatefulWidget {
  final String? initialSport;
  final bool showBackButton;

  const EventsPage({super.key, this.initialSport, this.showBackButton = false});

  @override
  State<EventsPage> createState() => _EventsPageState();
}

class _EventsPageState extends State<EventsPage> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  late String _selectedSport;
  String _searchQuery = '';
  final List<String> _sportFilters = [
    'Semua',
    'Futsal',
    'Jogging',
    'Badminton',
  ];

  @override
  void initState() {
    super.initState();
    _selectedSport = widget.initialSport ?? 'Semua';
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final userId = context.read<AuthProvider>().user?.id;
      final init = widget.initialSport;
      context.read<EventProvider>().loadEvents(
        sportType: init != null && init != 'Semua' ? init : null,
        refresh: true,
        userId: userId,
      );
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      final provider = context.read<EventProvider>();
      if (!provider.isLoading && provider.hasMore) {
        final userId = context.read<AuthProvider>().user?.id;
        provider.loadMore(
          sportType: _getSportFilterValue(),
          userId: userId,
        );
      }
    }
  }

  String? _getSportFilterValue() {
    if (_selectedSport == 'Semua') return null;
    return _selectedSport;
  }

  static List<Color>? _sportGradient(String sport) {
    const map = {
      'Futsal': [Color(0xFF2196F3), Color(0xFF00BCD4)],
      'Badminton': [Color(0xFF9C27B0), Color(0xFFE040FB)],
      'Jogging': [Color(0xFF4CAF50), Color(0xFF009688)],
    };
    return map[sport];
  }

  @override
  Widget build(BuildContext context) {
    final eventProvider = context.watch<EventProvider>();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: SportAppBar(
        title: const Text('Event Olahraga'),
        automaticallyImplyLeading: widget.showBackButton,
      ),
      floatingActionButton: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.primaryGradient,
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
        child: FloatingActionButton(
          onPressed: () => Navigator.pushNamed(context, '/event-create'),
          backgroundColor: Colors.transparent,
          elevation: 4,
          child: const Icon(Icons.add),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) {
                    setState(() => _searchQuery = value.toLowerCase());
                  },
                  decoration: InputDecoration(
                    hintText: 'Cari event...',
                    prefixIcon: const Icon(Icons.search, size: 20),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 20),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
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
                            final userId =
                                context.read<AuthProvider>().user?.id;
                            eventProvider.loadEvents(
                              sportType: _getSportFilterValue(),
                              refresh: true,
                              userId: userId,
                            );
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              Expanded(child: _buildContent(eventProvider)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent(EventProvider provider) {
    if (provider.isLoading && provider.events.isEmpty) {
      return const ShimmerGrid();
    }

    if (provider.events.isEmpty) {
      return EmptyStateWidget(
        title: 'Belum Ada Event',
        subtitle:
            'Belum ada event olahraga saat ini.\nBuat event baru sekarang!',
        icon: Icons.event_busy,
        actionLabel: 'Buat Event',
        onAction: () => Navigator.pushNamed(context, '/event-create'),
      );
    }

    final displayEvents = provider.events.where((e) {
      final sel = _selectedSport;
      if (sel != 'Semua' && (e.sportType ?? '').toLowerCase() != sel.toLowerCase()) {
        return false;
      }
      if (_searchQuery.isNotEmpty) {
        final title = (e.title ?? '').toLowerCase();
        final location = (e.location ?? '').toLowerCase();
        return title.contains(_searchQuery) || location.contains(_searchQuery);
      }
      return true;
    }).toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 600;
        final crossAxisCount = isWide ? 2 : 1;

        if (isWide) {
          return RefreshIndicator(
            onRefresh: () {
              final userId = context.read<AuthProvider>().user?.id;
              return provider.loadEvents(
                sportType: _getSportFilterValue(),
                refresh: true,
                userId: userId,
              );
            },
            child: GridView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.75,
              ),
              itemCount: displayEvents.length + (provider.hasMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == displayEvents.length) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: CircularProgressIndicator(),
                    ),
                  );
                }
                final event = displayEvents[index];
                final gradient = _sportGradient(event.sportType ?? '');
                return _EventCard(
                  event: event,
                  gradientColors: gradient,
                  pendingCount: provider.pendingCounts[event.id] ?? 0,
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      '/event-detail',
                      arguments: event.id,
                    );
                  },
                );
              },
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () {
            final userId = context.read<AuthProvider>().user?.id;
            return provider.loadEvents(
              sportType: _getSportFilterValue(),
              refresh: true,
              userId: userId,
            );
          },
          child: ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
            itemCount: displayEvents.length + (provider.hasMore ? 1 : 0),
            itemBuilder: (context, index) {
              if (index == displayEvents.length) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: CircularProgressIndicator(),
                  ),
                );
              }
              final event = displayEvents[index];
              final gradient = _sportGradient(event.sportType ?? '');
              return _EventCard(
                event: event,
                gradientColors: gradient,
                pendingCount: provider.pendingCounts[event.id] ?? 0,
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    '/event-detail',
                    arguments: event.id,
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}

class _EventCard extends StatelessWidget {
  final EventModel event;
  final int pendingCount;
  final VoidCallback onTap;
  final List<Color>? gradientColors;

  const _EventCard({
    required this.event,
    this.pendingCount = 0,
    required this.onTap,
    this.gradientColors,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final accent = gradientColors?.first ?? colorScheme.primary;
    final isFull = event.maxParticipants != null &&
        event.participantCount != null &&
        event.participantCount! >= event.maxParticipants!;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Container(
                  height: 160,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest,
                  ),
                  child: event.imageUrl != null
                      ? AppImage(
                          url: event.imageUrl!,
                          fit: BoxFit.cover,
                          placeholder: _imagePlaceholder(colorScheme),
                          errorBuilder: (_) => _imagePlaceholder(colorScheme),
                        )
                      : _imagePlaceholder(colorScheme),
                ),
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.5),
                        ],
                      ),
                    ),
                  ),
                ),
                if (event.sportType != null)
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.15),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.sports_rounded,
                            size: 14,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            event.sportType!,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (event.bookingPrice != null && event.bookingPrice! > 0)
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.surface,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: colorScheme.shadow.withValues(alpha: 0.1),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Text(
                        Helpers.formatCurrency(event.bookingPrice),
                        style: TextStyle(
                          color: colorScheme.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                if (pendingCount > 0)
                  Positioned(
                    top: 12,
                    right: event.bookingPrice != null && event.bookingPrice! > 0
                        ? 68
                        : 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.tertiary,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: colorScheme.shadow.withValues(alpha: 0.2),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.person_add_alt_1,
                            size: 12,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '$pendingCount',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                Positioned(
                  bottom: 12,
                  left: 12,
                  right: 12,
                  child: Text(
                    event.title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                          color: Colors.black.withValues(alpha: 0.5),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (event.location != null)
                    _InfoRow(
                      icon: Icons.location_on_outlined,
                      text: event.location!,
                      color: accent,
                    ),
                  if (event.eventDate != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: _InfoRow(
                        icon: Icons.calendar_today_outlined,
                        text: Helpers.formatDate(event.eventDate!),
                        color: accent,
                      ),
                    ),
                  if (event.eventTime != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: _InfoRow(
                        icon: Icons.access_time_outlined,
                        text: Helpers.formatTime(event.eventTime!),
                        color: accent,
                      ),
                    ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(
                        Icons.people_outline,
                        size: 16,
                        color: colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${event.participantCount ?? 0}/${event.maxParticipants ?? '-'}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      if (event.maxParticipants != null) ...[
                        const SizedBox(width: 8),
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: (event.participantCount ?? 0) /
                                  event.maxParticipants!,
                              backgroundColor:
                                  colorScheme.surfaceContainerHighest,
                              color: isFull ? colorScheme.error : accent,
                              minHeight: 4,
                            ),
                          ),
                        ),
                      ],
                      if (event.creatorName != null) ...[
                        const SizedBox(width: 8),
                        Icon(
                          Icons.person_outline,
                          size: 14,
                          color: colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          event.creatorName!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _imagePlaceholder(ColorScheme colorScheme) {
    final c1 = gradientColors?.first ?? colorScheme.primary;
    final c2 = gradientColors?.last ?? colorScheme.secondary;
    final patternType = gradientColors != null
        ? sportPatternType(_sportNameFromColors(gradientColors!))
        : SportPatternType.general;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [c1.withValues(alpha: 0.6), c2.withValues(alpha: 0.4)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: CustomPaint(
        painter: SportPatternPainter(type: patternType, opacity: 0.12),
        size: Size.infinite,
        child: Center(
          child: Icon(
            Icons.sports_rounded,
            size: 48,
            color: Colors.white.withValues(alpha: 0.4),
          ),
        ),
      ),
    );
  }

  String _sportNameFromColors(List<Color> colors) {
    if (colors.first == const Color(0xFF2196F3)) return 'Futsal';
    if (colors.first == const Color(0xFF9C27B0)) return 'Badminton';
    if (colors.first == const Color(0xFF4CAF50)) return 'Jogging';
    return '';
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
        Icon(icon, size: 15, color: color),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
