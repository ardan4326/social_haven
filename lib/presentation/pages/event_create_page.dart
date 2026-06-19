import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import 'package:social_haven/core/utils/validators.dart';
import 'package:social_haven/core/widgets/custom_widgets.dart';
import 'package:social_haven/presentation/providers/event_provider.dart';
import 'package:social_haven/presentation/providers/home_provider.dart';
import 'package:social_haven/data/models/event_model.dart';

class EventCreatePage extends StatefulWidget {
  final EventModel? initialEvent;
  const EventCreatePage({super.key, this.initialEvent});

  @override
  State<EventCreatePage> createState() => _EventCreatePageState();
}

class _EventCreatePageState extends State<EventCreatePage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _locationController = TextEditingController();
  final _maxParticipantsController = TextEditingController();
  final _priceController = TextEditingController();
  final _descriptionController = TextEditingController();

  String _selectedSport = 'Futsal';
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();
  XFile? _imageFile;
  bool _isSubmitting = false;
  double? _latitude;
  double? _longitude;

  final List<String> _sportOptions = ['Futsal', 'Jogging', 'Badminton'];

  @override
  void initState() {
    super.initState();
    final e = widget.initialEvent;
    if (e != null) {
      _titleController.text = e.title;
      _locationController.text = e.location ?? '';
      _maxParticipantsController.text = (e.maxParticipants ?? 10).toString();
      _priceController.text = (e.bookingPrice ?? 0).toString();
      _descriptionController.text = e.description ?? '';
      _selectedSport = e.sportType ?? _selectedSport;
      if (e.eventDate != null) {
        try {
          _selectedDate = DateTime.parse(e.eventDate!);
        } catch (_) {}
      }
      if (e.eventTime != null) {
        try {
          final parts = e.eventTime!.split(':');
          _selectedTime = TimeOfDay(
            hour: int.parse(parts[0]),
            minute: int.parse(parts[1]),
          );
        } catch (_) {}
      }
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
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() => _imageFile = picked);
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
      if (widget.initialEvent == null) {
        final createdEvent = await eventProvider.createEvent(
          title: _titleController.text.trim(),
          sportType: _selectedSport,
          location: _locationController.text.trim(),
          date: DateFormat('yyyy-MM-dd').format(_selectedDate),
          time:
              '${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')}',
          image: _imageFile,
          latitude: _latitude,
          longitude: _longitude,
          description: _descriptionController.text.trim().isEmpty
              ? null
              : _descriptionController.text.trim(),
          maxParticipants:
              int.tryParse(_maxParticipantsController.text.trim()) ?? 10,
          bookingPrice: double.tryParse(_priceController.text.trim()) ?? 0,
        );

        if (mounted) {
          // Refresh event provider to get the latest list from server
          // and ensure the local list is in sync.
          await eventProvider.loadEvents(refresh: true);
          if (mounted) {
            context.read<HomeProvider>().refresh();
          }
        }
      } else {
        await eventProvider.updateEvent(
          eventId: widget.initialEvent!.id,
          title: _titleController.text.trim(),
          sportType: _selectedSport,
          location: _locationController.text.trim(),
          date: DateFormat('yyyy-MM-dd').format(_selectedDate),
          time:
              '${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')}',
          image: _imageFile,
          latitude: _latitude,
          longitude: _longitude,
          description: _descriptionController.text.trim().isEmpty
              ? null
              : _descriptionController.text.trim(),
          maxParticipants:
              int.tryParse(_maxParticipantsController.text.trim()) ?? 10,
          bookingPrice: double.tryParse(_priceController.text.trim())?.toInt() ?? 0,
        );
        if (mounted) context.read<HomeProvider>().refresh();
      }

      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.initialEvent == null
              ? 'Event berhasil dibuat!'
              : 'Perubahan event disimpan!'),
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
        title: Text(widget.initialEvent == null ? 'Buat Event' : 'Edit Event'),
        centerTitle: true,
      ),
      body: LoadingOverlay(
        isLoading: _isSubmitting,
        message: widget.initialEvent == null ? 'Membuat event...' : 'Menyimpan perubahan...',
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
                      border: Border.all(
                        color: colorScheme.outlineVariant,
                      ),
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
                                'Tambahkan Foto Event',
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
                  validator: (v) => Validators.validateRequired(v, 'Nama Event'),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _selectedSport,
                  decoration: const InputDecoration(
                    labelText: 'Jenis Olahraga',
                    prefixIcon: Icon(Icons.sports_outlined),
                  ),
                  items: _sportOptions.map((sport) {
                    return DropdownMenuItem(
                      value: sport,
                      child: Text(sport),
                    );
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
                    child: Text(
                      _selectedTime.format(context),
                    ),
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
                  text: widget.initialEvent == null ? 'Buat Event' : 'Simpan Perubahan',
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
