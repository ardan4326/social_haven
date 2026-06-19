import 'package:flutter/material.dart';
import 'dart:typed_data';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import 'package:social_haven/core/utils/validators.dart';
import 'package:social_haven/core/widgets/custom_widgets.dart';
import 'package:social_haven/presentation/providers/auth_provider.dart';
import 'package:social_haven/presentation/providers/profile_provider.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _whatsappController = TextEditingController();
  final _cityController = TextEditingController();

  String _selectedGender = 'Laki-laki';
  String _selectedFavoriteSport = 'Futsal';
  XFile? _photoFile;
  bool _isSubmitting = false;

  final List<String> _genderOptions = ['Laki-laki', 'Perempuan'];
  final List<String> _sportOptions = [
    'Futsal',
    'Jogging',
    'Badminton',
    'Basket',
    'Voli',
    'Renang',
    'Sepeda',
    'Yoga',
    'Gym',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final profile = context.read<ProfileProvider>();
      final auth = context.read<AuthProvider>();
      final user = profile.profile ?? auth.user;
      if (user != null) {
        _nameController.text = user.name;
        _usernameController.text = user.username;
        _whatsappController.text = user.whatsapp ?? '';
        _cityController.text = user.city ?? '';
        if (user.gender != null && _genderOptions.contains(user.gender)) {
          _selectedGender = user.gender!;
        }
        if (user.favoriteSport != null &&
            _sportOptions.contains(user.favoriteSport)) {
          _selectedFavoriteSport = user.favoriteSport!;
        }
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _whatsappController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() => _photoFile = picked);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    final profile = context.read<ProfileProvider>();

    try {
      await profile.updateProfile(
        name: _nameController.text.trim(),
        username: _usernameController.text.trim(),
        whatsapp: _whatsappController.text.trim().isEmpty
            ? null
            : _whatsappController.text.trim(),
        gender: _selectedGender,
        city: _cityController.text.trim().isEmpty
            ? null
            : _cityController.text.trim(),
        favoriteSport: _selectedFavoriteSport,
        photoFile: _photoFile,
      );

      if (!mounted) return;

      // Update data di AuthProvider agar perubahan terlihat secara global
      if (profile.profile != null) {
        context.read<AuthProvider>().setUser(profile.profile!);
      }

      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profil berhasil diperbarui!')),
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
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profil'),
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
              children: [
                GestureDetector(
                  onTap: _pickPhoto,
                  child: Stack(
                    children: [
                      SportAvatar(
                        photo: _photoFile != null ? null : user?.photoUrl,
                        name: user?.name ?? 'User',
                        radius: 48,
                        showBorder: true,
                      ),
                      if (_photoFile != null)
                        Positioned.fill(
                          child: Align(
                            alignment: Alignment.center,
                            child: CircleAvatar(
                              radius: 48,
                              backgroundColor: Colors.transparent,
                              child: FutureBuilder<List<int>>(
                                future: _photoFile!.readAsBytes(),
                                builder: (context, snap) {
                                  if (snap.hasData) {
                                    return CircleAvatar(
                                      radius: 48,
                                      backgroundImage: MemoryImage(snap.data as Uint8List),
                                    );
                                  }
                                  return const SizedBox();
                                },
                              ),
                            ),
                          ),
                        ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: colorScheme.primary,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.camera_alt_outlined,
                            size: 18,
                            color: colorScheme.onPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                CustomTextField(
                  controller: _nameController,
                  label: 'Nama',
                  prefixIcon: Icons.person_outlined,
                  validator: Validators.validateName,
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _usernameController,
                  label: 'Username',
                  prefixIcon: Icons.alternate_email_outlined,
                  validator: Validators.validateUsername,
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _whatsappController,
                  label: 'WhatsApp',
                  prefixIcon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _selectedGender,
                  decoration: const InputDecoration(
                    labelText: 'Jenis Kelamin',
                    prefixIcon: Icon(Icons.people_outlined),
                  ),
                  items: _genderOptions.map((g) {
                    return DropdownMenuItem(value: g, child: Text(g));
                  }).toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _selectedGender = v);
                  },
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _cityController,
                  label: 'Kota',
                  prefixIcon: Icons.location_city_outlined,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _selectedFavoriteSport,
                  decoration: const InputDecoration(
                    labelText: 'Olahraga Favorit',
                    prefixIcon: Icon(Icons.sports_outlined),
                  ),
                  items: _sportOptions.map((s) {
                    return DropdownMenuItem(value: s, child: Text(s));
                  }).toList(),
                  onChanged: (v) {
                    if (v != null) {
                      setState(() => _selectedFavoriteSport = v);
                    }
                  },
                ),
                const SizedBox(height: 32),
                CustomButton(
                  text: 'Simpan',
                  isLoading: _isSubmitting,
                  onPressed: _save,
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
