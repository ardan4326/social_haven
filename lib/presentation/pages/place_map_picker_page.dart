import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';

class PlaceMapPickerPage extends StatefulWidget {
  final double? initialLat;
  final double? initialLng;

  const PlaceMapPickerPage({super.key, this.initialLat, this.initialLng});

  @override
  State<PlaceMapPickerPage> createState() => _PlaceMapPickerPageState();
}

class _PlaceMapPickerPageState extends State<PlaceMapPickerPage> {
  GoogleMapController? _mapController;
  LatLng? _selectedPosition;
  LatLng? _currentPosition;

  @override
  void initState() {
    super.initState();
    if (widget.initialLat != null && widget.initialLng != null) {
      _selectedPosition = LatLng(widget.initialLat!, widget.initialLng!);
    }
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );
      if (mounted) {
        setState(() {
          _currentPosition = LatLng(position.latitude, position.longitude);
          _selectedPosition ??= _currentPosition;
        });
        if (_mapController != null) {
          _mapController!.animateCamera(
            CameraUpdate.newLatLngZoom(_selectedPosition!, 15),
          );
        }
      }
    } catch (_) {
      setState(() {
        _selectedPosition ??= const LatLng(-6.2088, 106.8456);
      });
    }
  }

  void _onMapTap(LatLng position) {
    setState(() => _selectedPosition = position);
  }

  void _confirm() {
    if (_selectedPosition != null) {
      Navigator.pop(context, {
        'latitude': _selectedPosition!.latitude,
        'longitude': _selectedPosition!.longitude,
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pilih Lokasi'),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: _selectedPosition != null ? _confirm : null,
            child: const Text('Konfirmasi'),
          ),
        ],
      ),
      body: Stack(
        children: [
          if (_selectedPosition != null)
            GoogleMap(
              mapType: MapType.normal,
              initialCameraPosition: CameraPosition(
                target: _selectedPosition!,
                zoom: 15,
              ),
              onMapCreated: (controller) => _mapController = controller,
              onTap: _onMapTap,
              markers: {
                if (_selectedPosition != null)
                  Marker(
                    markerId: const MarkerId('selected'),
                    position: _selectedPosition!,
                    draggable: true,
                    onDragEnd: (pos) => setState(() => _selectedPosition = pos),
                  ),
              },
              myLocationEnabled: true,
              myLocationButtonEnabled: true,
            ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 24,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 20,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_selectedPosition != null) ...[
                    Row(
                      children: [
                        Icon(Icons.location_on, color: theme.colorScheme.primary, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${_selectedPosition!.latitude.toStringAsFixed(6)}, ${_selectedPosition!.longitude.toStringAsFixed(6)}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontFamily: 'monospace',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _confirm,
                      icon: const Icon(Icons.check),
                      label: const Text('Konfirmasi Lokasi'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_selectedPosition == null)
            const Center(
              child: CircularProgressIndicator(),
            ),
        ],
      ),
    );
  }
}
