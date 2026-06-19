import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';

import 'package:social_haven/core/utils/helpers.dart';
import 'package:social_haven/core/widgets/custom_widgets.dart';
import 'package:social_haven/data/models/sport_place_model.dart';
import 'package:social_haven/presentation/providers/place_provider.dart';

class PlaceMapPage extends StatefulWidget {
  final String? initialSportType;

  const PlaceMapPage({super.key, this.initialSportType});

  @override
  State<PlaceMapPage> createState() => _PlaceMapPageState();
}

class _PlaceMapPageState extends State<PlaceMapPage> {
  GoogleMapController? _mapController;
  LatLng? _currentPosition;
  final Set<Marker> _markers = {};
  String _selectedSport = 'Semua';
  final List<String> _sportFilters = ['Semua', 'Futsal', 'Jogging', 'Badminton'];

  @override
  void initState() {
    super.initState();
    if (widget.initialSportType != null) {
      _selectedSport = widget.initialSportType!;
    }
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );
      if (mounted) {
        setState(() => _currentPosition = LatLng(position.latitude, position.longitude));
        _loadPlaceMarkers();
      }
    } catch (_) {
      _loadPlaceMarkers();
    }
  }

  Future<void> _loadPlaceMarkers() async {
    final provider = context.read<PlaceProvider>();
    await provider.loadPlaces(
      sportType: _selectedSport == 'Semua' ? null : _selectedSport,
      lat: _currentPosition?.latitude,
      lng: _currentPosition?.longitude,
    );

    _buildMarkers(provider.places);

    if (_mapController != null && _currentPosition != null) {
      _mapController!.animateCamera(CameraUpdate.newLatLngZoom(_currentPosition!, 13));
    }
  }

  void _buildMarkers(List<SportPlaceModel> places) {
    _markers.clear();
    for (final place in places) {
      if (place.latitude == null || place.longitude == null) continue;

      _markers.add(
        Marker(
          markerId: MarkerId(place.id.toString()),
          position: LatLng(place.latitude!, place.longitude!),
          icon: _getSportMarkerIcon(place.sportType),
          infoWindow: InfoWindow(
            title: place.name,
            snippet: place.address ?? '',
          ),
          onTap: () => _showPlaceDetail(place),
        ),
      );
    }
  }

  BitmapDescriptor _getSportMarkerIcon(String? sportType) {
    switch (sportType?.toLowerCase()) {
      case 'futsal':
        return BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue);
      case 'jogging':
        return BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen);
      case 'badminton':
        return BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange);
      default:
        return BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed);
    }
  }

  Color _getSportColor(String? sportType) {
    switch (sportType?.toLowerCase()) {
      case 'futsal':
        return Colors.blue;
      case 'jogging':
        return Colors.green;
      case 'badminton':
        return Colors.orange;
      default:
        return Colors.red;
    }
  }

  void _showPlaceDetail(SportPlaceModel place) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        final theme = Theme.of(ctx);
        final colorScheme = theme.colorScheme;
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: _getSportColor(place.sportType),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    place.sportType ?? 'Olahraga',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                place.name,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (place.address != null) ...[
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.location_on_outlined, size: 18, color: colorScheme.onSurfaceVariant),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        place.address!,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              if (place.bookingPrice != null && place.bookingPrice! > 0) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.monetization_on_outlined, size: 18, color: colorScheme.primary),
                    const SizedBox(width: 6),
                    Text(
                      Helpers.formatCurrency(place.bookingPrice),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        Helpers.openGoogleMaps(
                          place.latitude!,
                          place.longitude!,
                          place.name,
                        );
                      },
                      icon: const Icon(Icons.map_outlined, size: 18),
                      label: const Text('Buka Google Maps'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Peta Tempat Olahraga'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location),
            onPressed: _getCurrentLocation,
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
                        _loadPlaceMarkers();
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          Expanded(
            child: _currentPosition == null
                ? const Center(child: CircularProgressIndicator())
                : GoogleMap(
                    mapType: MapType.normal,
                    initialCameraPosition: CameraPosition(
                      target: _currentPosition!,
                      zoom: 13,
                    ),
                    markers: _markers,
                    myLocationEnabled: true,
                    myLocationButtonEnabled: false,
                    onMapCreated: (controller) {
                      _mapController = controller;
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
