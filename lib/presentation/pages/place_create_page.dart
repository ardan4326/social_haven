import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import 'package:social_haven/core/utils/validators.dart';
import 'package:social_haven/core/widgets/custom_widgets.dart';
import 'package:social_haven/presentation/providers/place_provider.dart';

class PlaceCreatePage extends StatefulWidget {
  const PlaceCreatePage({super.key});

  @override
  State<PlaceCreatePage> createState() => _PlaceCreatePageState();
}

class _PlaceCreatePageState extends State<PlaceCreatePage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _priceController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _latitudeController = TextEditingController();
  final _longitudeController = TextEditingController();

  String _selectedSport = 'Futsal';
  XFile? _imageFile;
  bool _isSubmitting = false;

  final List<String> _sportOptions = ['Futsal', 'Jogging', 'Badminton'];

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() => _imageFile = picked);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final lat = double.tryParse(_latitudeController.text.trim());
    final lng = double.tryParse(_longitudeController.text.trim());

    if (lat == null || lng == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Lintang dan Bujur harus diisi dengan angka'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    final placeProvider = context.read<PlaceProvider>();

    try {
      await placeProvider.createPlace(
        name: _nameController.text.trim(),
        sportType: _selectedSport,
        address: _addressController.text.trim(),
        latitude: lat,
        longitude: lng,
        image: _imageFile,
        bookingPrice:
            double.tryParse(_priceController.text.trim()),
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
      );

      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Tempat berhasil ditambahkan!'),
          backgroundColor: Theme.of(context).colorScheme.primary,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Tempat'),
        centerTitle: true,
      ),
      body: LoadingOverlay(
        isLoading: _isSubmitting,
        message: 'Menyimpan...',
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: _pickImage,
                  child: Container(
                    height: 180,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: colorScheme.outlineVariant),
                    ),
                    child: _imageFile != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: FutureBuilder<List<int>>(
                              future: _imageFile!.readAsBytes(),
                              builder: (context, snap) {
                                if (snap.hasData) {
                                  return Image.memory(
                                    snap.data as Uint8List,
                                    fit: BoxFit.cover,
                                  );
                                }
                                return const SizedBox();
                              },
                            ),
                          )
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.add_photo_alternate_outlined,
                                size: 48,
                                color: colorScheme.onSurfaceVariant,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Tambahkan Foto Tempat',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
                const SizedBox(height: 24),
                CustomTextField(
                  controller: _nameController,
                  label: 'Nama Tempat',
                  prefixIcon: Icons.place_outlined,
                  validator: (v) =>
                      Validators.validateRequired(v, 'Nama Tempat'),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _selectedSport,
                  decoration: const InputDecoration(
                    labelText: 'Jenis Olahraga',
                    prefixIcon: Icon(Icons.sports_outlined),
                  ),
                  items: _sportOptions.map((sport) {
                    return DropdownMenuItem(value: sport, child: Text(sport));
                  }).toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _selectedSport = v);
                  },
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _addressController,
                  label: 'Alamat',
                  prefixIcon: Icons.location_on_outlined,
                  maxLines: 2,
                  validator: (v) => Validators.validateRequired(v, 'Alamat'),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _latitudeController,
                  label: 'Lintang (Latitude)',
                  prefixIcon: Icons.explore_outlined,
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                ),
                const SizedBox(height: 12),
                CustomTextField(
                  controller: _longitudeController,
                  label: 'Bujur (Longitude)',
                  prefixIcon: Icons.explore_outlined,
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final result = await Navigator.pushNamed(
                        context,
                        '/place-map-picker',
                        arguments: {
                          'latitude': double.tryParse(_latitudeController.text.trim()),
                          'longitude': double.tryParse(_longitudeController.text.trim()),
                        },
                      );
                      if (result != null && result is Map<String, dynamic>) {
                        _latitudeController.text = result['latitude'].toString();
                        _longitudeController.text = result['longitude'].toString();
                      }
                    },
                    icon: const Icon(Icons.map_outlined),
                    label: const Text('Pilih dari Peta'),
                  ),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _priceController,
                  label: 'Harga Booking (opsional)',
                  prefixIcon: Icons.monetization_on_outlined,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Deskripsi',
                    prefixIcon: Padding(
                      padding: EdgeInsets.only(bottom: 64),
                      child: Icon(Icons.description_outlined),
                    ),
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 32),
                CustomButton(
                  text: 'Simpan',
                  isLoading: _isSubmitting,
                  onPressed: _submit,
                  icon: Icons.check,
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
