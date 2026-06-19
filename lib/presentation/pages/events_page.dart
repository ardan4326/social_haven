import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:social_haven/core/utils/helpers.dart' show Helpers;
import 'package:social_haven/core/widgets/custom_widgets.dart';

import 'package:social_haven/data/models/event_model.dart';
import 'package:social_haven/presentation/providers/event_provider.dart';

class EventsPage extends StatefulWidget {
  const EventsPage({super.key});

  @override
  State<EventsPage> createState() => _EventsPageState();
}

class _EventsPageState extends State<EventsPage> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<EventProvider>().loadEvents(refresh: true);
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
    final provider = context.read<EventProvider>();
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 300) {
      if (!provider.isLoading && provider.hasMore) {
        provider.loadMore();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final eventProvider = context.watch<EventProvider>();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: colorScheme.primary,
        elevation: 0,
        flexibleSpace: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Row(
                  children: [
                    const Text(
                      'Event Olahraga',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.notifications_none_rounded, color: Colors.white),
                      onPressed: () {},
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(70),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: CustomTextField(
                    controller: _searchController,
                    label: 'Cari event olahraga...',
                    prefixIcon: Icons.search,
                    onChanged: (value) {
                      context.read<EventProvider>().loadEvents(
                            search: value,
                            refresh: true,
                          );
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: IconButton(
                    icon: Icon(Icons.tune, color: colorScheme.primary),
                    onPressed: () {
                      // TODO: Show filter bottom sheet if needed
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
        toolbarHeight: 70,
      ),
      body: _buildBody(eventProvider, colorScheme),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, '/event-create'),
        backgroundColor: colorScheme.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildBody(EventProvider eventProvider, ColorScheme colorScheme) {
    return RefreshIndicator(
      onRefresh: () => context.read<EventProvider>().loadEvents(refresh: true),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (eventProvider.events.isNotEmpty) {
            return ListView.builder(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
              itemCount: eventProvider.events.length + (eventProvider.hasMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index >= eventProvider.events.length) {
                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                return _EventCard(
                  event: eventProvider.events[index],
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      '/event-detail',
                      arguments: eventProvider.events[index].id,
                    );
                  },
                );
              },
            );
          }

          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              SizedBox(
                height: constraints.maxHeight,
                child: Center(
                  child: eventProvider.isLoading
                      ? const CircularProgressIndicator()
                      : eventProvider.errorMessage != null
                          ? EmptyStateWidget(
                              title: 'Gagal Memuat Event',
                              subtitle: eventProvider.errorMessage!,
                              icon: Icons.cloud_off,
                              actionLabel: 'Coba Lagi',
                              onAction: () => context.read<EventProvider>().loadEvents(refresh: true),
                            )
                          : EmptyStateWidget(
                              title: 'Belum Ada Event',
                              subtitle: 'Belum ada event olahraga saat ini.\nBuat event baru sekarang!',
                              icon: Icons.event_busy,
                              actionLabel: 'Buat Event',
                              onAction: () => Navigator.pushNamed(context, '/event-create'),
                            ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _EventCard extends StatelessWidget {
  final EventModel event;
  final VoidCallback onTap;

  const _EventCard({
    required this.event,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: Colors.grey.withValues(alpha: 0.1)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image Section
              Stack(
                children: [
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      color: colorScheme.surfaceContainerHighest,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: event.imageUrl != null
                          ? Image.network(
                              event.imageUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => _imagePlaceholder(colorScheme),
                            )
                          : _imagePlaceholder(colorScheme),
                    ),
                  ),
                  if (event.sportType != null)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: _getSportColor(event.sportType!),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          event.sportType![0].toUpperCase() + event.sportType!.substring(1),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 16),
              // Details Section
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            event.title,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Icon(Icons.bookmark_border, size: 20, color: Colors.grey[400]),
                      ],
                    ),
                    const SizedBox(height: 8),
                    _IconInfo(
                      icon: Icons.location_on_rounded,
                      text: event.location ?? 'Lokasi tidak tersedia',
                    ),
                    const SizedBox(height: 6),
                    _IconInfo(
                      icon: Icons.calendar_today_rounded,
                      text: Helpers.formatDate(event.eventDate ?? ''),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        _IconInfo(
                          icon: Icons.access_time_filled_rounded,
                          text: event.eventTime ?? '',
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.people_alt_rounded, size: 14, color: Colors.grey[400]),
                        const SizedBox(width: 6),
                        Text(
                          '${event.participantCount ?? 0}/${event.maxParticipants ?? 0} peserta',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(Icons.monetization_on_outlined, size: 14, color: Colors.grey[400]),
                        const SizedBox(width: 6),
                        Text(
                          Helpers.formatCurrency(event.bookingPrice),
                          style: TextStyle(
                            fontSize: 12,
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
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

  Color _getSportColor(String type) {
    switch (type.toLowerCase()) {
      case 'futsal':
        return Colors.blue[800]!;
      case 'jogging':
        return Colors.green[600]!;
      case 'badminton':
        return Colors.purple[600]!;
      default:
        return Colors.blue;
    }
  }

  Widget _imagePlaceholder(ColorScheme colorScheme) {
    return Center(
      child: Icon(
        Icons.sports_rounded,
        size: 32,
        color: colorScheme.primary.withValues(alpha: 0.3),
      ),
    );
  }
}

class _IconInfo extends StatelessWidget {
  final IconData icon;
  final String text;

  const _IconInfo({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: Colors.grey[400]),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
