import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:social_haven/core/themes/app_theme.dart';
import 'package:social_haven/core/widgets/sport_app_bar.dart';
import 'package:social_haven/presentation/providers/place_provider.dart';
import 'package:social_haven/data/models/sport_place_model.dart';
import 'package:social_haven/domain/repositories/place_repository.dart';
import 'package:social_haven/core/utils/image_helper.dart';
import 'package:social_haven/core/utils/helpers.dart';

class PlaceDetailPage extends StatefulWidget {
  final int placeId;

  const PlaceDetailPage({super.key, required this.placeId});

  @override
  State<PlaceDetailPage> createState() => _PlaceDetailPageState();
}

class _PlaceDetailPageState extends State<PlaceDetailPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final pp = context.read<PlaceProvider>();
      pp.loadPlaceById(widget.placeId);
      pp.loadPlaceRatings(widget.placeId);
    });
  }

  Future<void> _openMap(SportPlaceModel place) async {
    if (place.mapLink != null && place.mapLink!.isNotEmpty) {
      final uri = Uri.tryParse(place.mapLink!);
      if (uri != null && await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        return;
      }
    }
    if (place.latitude != null && place.longitude != null) {
      await Helpers.openGoogleMaps(
          place.latitude!, place.longitude!, place.name);
    } else if (place.address != null) {
      final uri = Uri.parse(
        'https://www.google.com/maps/search/${Uri.encodeComponent(place.address!)}',
      );
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    }
  }

  Future<void> _confirmDelete(int placeId) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Hapus Tempat'),
        content:
            const Text('Apakah Anda yakin ingin menghapus tempat ini?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Batal')),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      try {
        await context.read<PlaceProvider>().deletePlace(placeId);
        if (mounted) Navigator.pop(context);
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text(e.toString()), backgroundColor: Colors.red),
          );
        }
      }
    }
  }

  void _showRatingDialog(PlaceProvider pp) {
    double rating = 5;
    final reviewCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16)),
          title: const Text('Beri Rating'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (i) {
                  final star = i + 1;
                  return IconButton(
                    icon: Icon(
                      star <= rating ? Icons.star : Icons.star_border,
                      color: Colors.amber,
                      size: 36,
                    ),
                    onPressed: () =>
                        setDialogState(() => rating = star.toDouble()),
                  );
                }),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: reviewCtrl,
                decoration: const InputDecoration(
                  hintText: 'Tulis ulasan (opsional)',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(c),
                child: const Text('Batal')),
            FilledButton(
              onPressed: () {
                Navigator.pop(c);
                pp.ratePlace(
                    widget.placeId,
                    rating,
                    reviewCtrl.text.trim().isEmpty
                        ? null
                        : reviewCtrl.text.trim());
              },
              style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF1976D2)),
              child: const Text('Kirim'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final pp = context.watch<PlaceProvider>();
    final place = pp.selectedPlace;

    return Scaffold(
      appBar: SportAppBar(
        title: Text(place?.name ?? 'Detail Tempat'),
        actions: [
          if (place != null)
            PopupMenuButton<String>(
              onSelected: (v) {
                if (v == 'delete') _confirmDelete(place.id);
              },
              itemBuilder: (_) => [
                const PopupMenuItem(
                    value: 'delete',
                    child: Text('Hapus',
                        style: TextStyle(color: Colors.red))),
              ],
            ),
        ],
      ),
      body: place == null
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (place.imageUrl != null)
                    ClipRRect(
                      child: SizedBox(
                        width: double.infinity,
                        height: 200,
                        child:
                            AppImage(url: place.imageUrl!, fit: BoxFit.cover),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(place.name,
                            style: theme.textTheme.headlineSmall
                                ?.copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            if (place.sportType != null)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF1976D2)
                                      .withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(place.sportType!,
                                    style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF1976D2))),
                              ),
                            const SizedBox(width: 8),
                            if (place.bookingPrice != null)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.green.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text('Rp${place.bookingPrice!}',
                                    style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.green)),
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        if (place.address != null)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(Icons.location_on_outlined,
                                  size: 18,
                                  color: colorScheme.onSurfaceVariant),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(place.address!,
                                    style: theme.textTheme.bodyMedium
                                        ?.copyWith(
                                            color: colorScheme
                                                .onSurfaceVariant)),
                              ),
                            ],
                          ),
                        if (place.latitude != null &&
                            place.longitude != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            '${place.latitude!.toStringAsFixed(6)}, ${place.longitude!.toStringAsFixed(6)}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Rating section
                  _buildRatingSection(pp, theme, colorScheme),
                  const SizedBox(height: 16),
                  // Map button
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: AppTheme.primaryGradient,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: OutlinedButton.icon(
                          onPressed: () => _openMap(place),
                          icon: const Icon(Icons.map_outlined, color: Colors.white),
                          label: const Text('Buka di Google Maps', style: TextStyle(color: Colors.white)),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: BorderSide.none,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14)),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
    );
  }

  Widget _buildRatingSection(
      PlaceProvider pp, ThemeData theme, ColorScheme colorScheme) {
    final avgRating = pp.averageRating;
    final count = pp.ratingsCount;
    final ratings = pp.ratings;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Rating & Ulasan',
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const Spacer(),
              FilledButton.tonalIcon(
                onPressed: () => _showRatingDialog(pp),
                icon: const Icon(Icons.star_outline, size: 18),
                label: const Text('Beri Rating'),
                style: FilledButton.styleFrom(
                  backgroundColor:
                      const Color(0xFF1976D2).withValues(alpha: 0.1),
                  foregroundColor: const Color(0xFF1976D2),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Text(avgRating.toStringAsFixed(1),
                  style: theme.textTheme.displaySmall
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: List.generate(5, (i) {
                      final star = i + 1;
                      return Icon(
                        star <= avgRating.round()
                            ? Icons.star
                            : Icons.star_border,
                        size: 18,
                        color: Colors.amber,
                      );
                    }),
                  ),
                  Text('$count ulasan',
                      style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant)),
                ],
              ),
            ],
          ),
          if (ratings.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Divider(),
            ...ratings.map((r) => _RatingItem(
                rating: r, theme: theme, colorScheme: colorScheme)),
          ],
        ],
      ),
    );
  }
}

class _RatingItem extends StatelessWidget {
  final PlaceRatingEntity rating;
  final ThemeData theme;
  final ColorScheme colorScheme;

  const _RatingItem(
      {required this.rating,
      required this.theme,
      required this.colorScheme});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: Helpers.generateColor(rating.userName),
            child: Text(
              Helpers.getInitials(rating.userName),
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(rating.userName,
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Row(
                  children: List.generate(5, (i) {
                    final star = i + 1;
                    return Icon(
                      star <= rating.rating.round()
                          ? Icons.star
                          : Icons.star_border,
                      size: 14,
                      color: Colors.amber,
                    );
                  }),
                ),
                if (rating.review != null &&
                    rating.review!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(rating.review!,
                      style: theme.textTheme.bodySmall),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
