import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:social_haven/core/utils/helpers.dart';
import 'package:social_haven/core/widgets/custom_widgets.dart';
import 'package:social_haven/core/widgets/loading_widget.dart';
import 'package:social_haven/data/models/sport_place_model.dart';
import 'package:social_haven/presentation/providers/place_provider.dart';

class PlacesPage extends StatefulWidget {
  const PlacesPage({super.key});

  @override
  State<PlacesPage> createState() => _PlacesPageState();
}

class _PlacesPageState extends State<PlacesPage> {
  final _searchController = TextEditingController();
  String _selectedSport = 'Semua';
  final List<String> _sportFilters = ['Semua', 'Futsal', 'Jogging', 'Badminton'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadPlaces();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadPlaces() async {
    await context.read<PlaceProvider>().loadPlaces(
      sportType: _selectedSport == 'Semua' ? null : _selectedSport,
      search: _searchController.text.trim().isEmpty
          ? null
          : _searchController.text.trim(),
    );
  }

  Future<void> _openMap(SportPlaceModel place) async {
    if (place.latitude != null && place.longitude != null) {
      final url =
          'https://www.google.com/maps/search/?api=1&query=${place.latitude},${place.longitude}';
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } else if (place.address != null) {
      final url =
          'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(place.address!)}';
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    }
  }

  void _openPlaceMap() {
    Navigator.pushNamed(context, '/place-map');
  }

  @override
  Widget build(BuildContext context) {
    final placeProvider = context.watch<PlaceProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tempat Olahraga'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.map_outlined),
            tooltip: 'Lihat Peta',
            onPressed: _openPlaceMap,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () =>
            Navigator.pushNamed(context, '/place-create'),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Cari tempat olahraga...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _loadPlaces();
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onSubmitted: (_) => _loadPlaces(),
              onChanged: (v) {
                setState(() {});
                if (v.isEmpty) _loadPlaces();
              },
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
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
                        _loadPlaces();
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          Expanded(
            child: placeProvider.isLoading && placeProvider.places.isEmpty
                ? const ShimmerList()
                : placeProvider.places.isEmpty
                    ? EmptyStateWidget(
                        title: 'Tidak Ada Tempat',
                        subtitle: 'Belum ada tempat olahraga di sekitar.\nTambahkan tempat baru!',
                        icon: Icons.place_outlined,
                        actionLabel: 'Tambah Tempat',
                        onAction: () =>
                            Navigator.pushNamed(context, '/place-create'),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadPlaces,
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          itemCount: placeProvider.places.length,
                          itemBuilder: (context, index) {
                            final place = placeProvider.places[index];
                            return _PlaceCard(
                              place: place,
                              onMapTap: () => _openMap(place),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}

class _PlaceCard extends StatelessWidget {
  final SportPlaceModel place;
  final VoidCallback onMapTap;

  const _PlaceCard({
    required this.place,
    required this.onMapTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              Container(
                height: 140,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest,
                ),
                child: place.imageUrl != null
                    ? Image.network(
                        place.imageUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => _placeholder(colorScheme),
                      )
                    : _placeholder(colorScheme),
              ),
              if (place.sportType != null)
                Positioned(
                  top: 8,
                  left: 8,
                  child: CustomChip(
                    label: place.sportType!,
                    selected: true,
                  ),
                ),
              if (place.bookingPrice != null && place.bookingPrice! > 0)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: colorScheme.primary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      Helpers.formatCurrency(place.bookingPrice),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  place.name,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                if (place.address != null)
                  Row(
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 14,
                        color: colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          place.address!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    if (place.rating != null)
                      Row(
                        children: [
                          Icon(
                            Icons.star_rounded,
                            size: 18,
                            color: Colors.amber,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            place.rating!.toStringAsFixed(1),
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 16),
                        ],
                      ),
                    const Spacer(),
                    CustomButton(
                      text: 'Lihat di Maps',
                      onPressed: onMapTap,
                      expanded: false,
                      icon: Icons.map_outlined,
                      height: 32,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _placeholder(ColorScheme colorScheme) {
    return Center(
      child: Icon(
        Icons.sports_rounded,
        size: 48,
        color: colorScheme.primary.withValues(alpha: 0.5),
      ),
    );
  }
}
