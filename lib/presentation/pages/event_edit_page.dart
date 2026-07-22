import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import 'package:social_haven/core/utils/validators.dart';
import 'package:social_haven/core/widgets/custom_widgets.dart';
import 'package:social_haven/core/widgets/sport_app_bar.dart';
import 'package:social_haven/presentation/providers/event_provider.dart';

class EventEditPage extends StatefulWidget {
  final int eventId;
  final Map<String, dynamic> initialData;

  const EventEditPage({
    super.key,
    required this.eventId,
    required this.initialData,
  });

  @override
  State<EventEditPage> createState() => _EventEditPageState();
}

class _EventEditPageState extends State<EventEditPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _locationController = TextEditingController();
  final _maxParticipantsController = TextEditingController();
  final _priceController = TextEditingController();
  final _descriptionController = TextEditingController();

  late String _selectedSport;
  late DateTime _selectedDate;
  late TimeOfDay _selectedTime;
  Uint8List? _imageBytes;
  String? _imageName;
  bool _isSubmitting = false;
  double? _latitude;
  double? _longitude;

  final List<String> _sportOptions = ['Futsal', 'Jogging', 'Badminton'];

  @override
  void initState() {
    super.initState();
    _titleController.text = widget.initialData['title'] ?? '';
    _locationController.text = widget.initialData['location'] ?? '';
    _maxParticipantsController.text =
        widget.initialData['maxParticipants']?.toString() ?? '10';
    _priceController.text =
        widget.initialData['bookingPrice']?.toString() ?? '0';
    _descriptionController.text = widget.initialData['description'] ?? '';
    _selectedSport = widget.initialData['sportType'] ?? 'Futsal';
    _latitude = widget.initialData['latitude'];
    _longitude = widget.initialData['longitude'];

    final dateStr = widget.initialData['eventDate'];
    if (dateStr != null) {
      _selectedDate = DateTime.tryParse(dateStr) ?? DateTime.now();
    } else {
      _selectedDate = DateTime.now();
    }

    final timeStr = widget.initialData['eventTime'];
    if (timeStr != null) {
      final parts = timeStr.split(':');
      if (parts.length == 2) {
        _selectedTime = TimeOfDay(
          hour: int.tryParse(parts[0]) ?? 0,
          minute: int.tryParse(parts[1]) ?? 0,
        );
      } else {
        _selectedTime = TimeOfDay.now();
      }
    } else {
      _selectedTime = TimeOfDay.now();
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _maxParticipantsController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    try {
      final picked = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 70,
      );
      if (picked != null) {
        final bytes = await picked.readAsBytes();
        setState(() {
          _imageBytes = bytes;
          _imageName = picked.name;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memilih gambar: $e')),
        );
      }
    }
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) {
      setState(() => _selectedDate = date);
    }
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (time != null) {
      setState(() => _selectedTime = time);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final eventProvider = context.read<EventProvider>();

    setState(() => _isSubmitting = true);

    try {
      await eventProvider.updateEvent(
        eventId: widget.eventId,
        title: _titleController.text.trim(),
        sportType: _selectedSport,
        location: _locationController.text.trim(),
        date: DateFormat('yyyy-MM-dd').format(_selectedDate),
        time:
            '${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')}',
        imageBytes: _imageBytes,
        imageName: _imageName,
        latitude: _latitude,
        longitude: _longitude,
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        maxParticipants:
            int.tryParse(_maxParticipantsController.text.trim()) ?? 10,
        bookingPrice: double.tryParse(_priceController.text.trim()) ?? 0,
      );

      if (!mounted) return;
      Navigator.pop(context, true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Event berhasil diperbarui!'),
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
      appBar: const SportAppBar(title: Text('Edit Event')),
      body: LoadingOverlay(
        isLoading: _isSubmitting,
        message: 'Menyimpan perubahan...',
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
                    child: _imageBytes != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.memory(_imageBytes!, fit: BoxFit.cover),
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
                                'Ganti Foto Event',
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
                  controller: _titleController,
                  label: 'Nama Event',
                  prefixIcon: Icons.event_outlined,
                  validator: (v) =>
                      Validators.validateRequired(v, 'Nama Event'),
                ),
                const SizedBox(height: 16),
                FlutterDropdownButtonFormField(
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
                  controller: _locationController,
                  label: 'Lokasi',
                  prefixIcon: Icons.location_on_outlined,
                  validator: (v) => Validators.validateRequired(v, 'Lokasi'),
                ),
                const SizedBox(height: 16),
                InkWell(
                  onTap: _pickDate,
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Tanggal',
                      prefixIcon: Icon(Icons.calendar_today_outlined),
                    ),
                    child: Text(
                      DateFormat('dd MMMM yyyy', 'id').format(_selectedDate),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                InkWell(
                  onTap: _pickTime,
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Jam',
                      prefixIcon: Icon(Icons.access_time_outlined),
                    ),
                    child: Text(_selectedTime.format(context)),
                  ),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _maxParticipantsController,
                  label: 'Maksimal Peserta',
                  prefixIcon: Icons.people_outlined,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _priceController,
                  label: 'Harga (opsional)',
                  prefixIcon: Icons.monetization_on_outlined,
                  keyboardType: TextInputType.number,
                  hintText: 'Rp 0',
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
                  text: 'Simpan Perubahan',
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

class FlutterDropdownButtonFormField<T> extends StatelessWidget {
  final T? initialValue;
  final InputDecoration decoration;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;

  const FlutterDropdownButtonFormField({
    super.key,
    this.initialValue,
    required this.decoration,
    required this.items,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      value: initialValue,
      decoration: decoration,
      items: items,
      onChanged: onChanged,
    );
  }
}
