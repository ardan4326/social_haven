import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:social_haven/core/themes/app_theme.dart';
import 'package:social_haven/core/utils/validators.dart';
import 'package:social_haven/core/widgets/custom_widgets.dart';
import 'package:social_haven/core/widgets/sport_pattern_painter.dart';
import 'package:social_haven/presentation/providers/auth_provider.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _waController = TextEditingController();
  final _kotaController = TextEditingController();
  final _passwordController = TextEditingController();
  final _konfirmasiPasswordController = TextEditingController();

  String? _jenisKelamin;
  Uint8List? _photoBytes;
  String? _photoFileName;
  bool _obscurePassword = true;
  bool _obscureKonfirmasi = true;

  final List<String> _genderOptions = ['Laki-laki', 'Perempuan'];

  @override
  void dispose() {
    _namaController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _waController.dispose();
    _kotaController.dispose();
    _passwordController.dispose();
    _konfirmasiPasswordController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto(ImageSource source) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: source,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 85,
    );
    if (picked != null) {
      final bytes = await picked.readAsBytes();
      setState(() {
        _photoBytes = bytes;
        _photoFileName = picked.name;
      });
    }
  }

  void _showPhotoPicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  'Foto Profil',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined),
                title: const Text('Kamera'),
                onTap: () {
                  Navigator.pop(context);
                  _pickPhoto(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_outlined),
                title: const Text('Galeri'),
                onTap: () {
                  Navigator.pop(context);
                  _pickPhoto(ImageSource.gallery);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    await auth.register(
      name: _namaController.text.trim(),
      username: _usernameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
      confirmPassword: _konfirmasiPasswordController.text,
      whatsapp: _waController.text.trim(),
      gender: _jenisKelamin!,
      city: _kotaController.text.trim(),
      photoBytes: _photoBytes,
      photoFileName: _photoFileName,
    );

    if (!mounted) return;

    if (auth.isLoggedIn) {
      await auth.logout();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Registrasi berhasil. Silakan login.'),
          backgroundColor: Theme.of(context).colorScheme.primary,
        ),
      );
      Navigator.pushReplacementNamed(context, '/login');
    } else if (auth.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(auth.errorMessage!),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Gradient background
          Container(
            decoration: const BoxDecoration(
              gradient: AppTheme.primaryGradientVertical,
            ),
          ),
          // Sport pattern overlay
          CustomPaint(
            painter: SportPatternPainter(
              type: SportPatternType.general,
              opacity: 0.08,
            ),
            size: Size.infinite,
          ),
          // Content
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                children: [
                  // Header
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pushReplacementNamed(context, '/login'),
                        icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
                      ),
                      const Spacer(),
                      Text(
                        'Daftar Akun',
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      const SizedBox(width: 48),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Form Card
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 24,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        // Sport pattern header strip
                        ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(24),
                          ),
                          child: SizedBox(
                            height: 40,
                            width: double.infinity,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                Container(
                                  decoration: const BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Color(0xFF0D47A1),
                                        Color(0xFF1565C0),
                                        Color(0xFF42A5F5),
                                      ],
                                    ),
                                  ),
                                ),
                                CustomPaint(
                                  painter: SportPatternPainter(
                                    type: SportPatternType.general,
                                    opacity: 0.12,
                                  ),
                                  size: Size.infinite,
                                ),
                                const Center(
                                  child: Icon(
                                    Icons.sports_soccer_rounded,
                                    size: 22,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        // Form content
                        Padding(
                          padding: const EdgeInsets.all(24),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // Photo picker
                                Center(
                                  child: GestureDetector(
                                    onTap: _showPhotoPicker,
                                    child: Stack(
                                      children: [
                                        CircleAvatar(
                                          radius: 48,
                                          backgroundColor: const Color(0xFFF0F2F5),
                                          child: _photoBytes != null
                                              ? ClipOval(
                                                  child: Image.memory(
                                                    _photoBytes!,
                                                    width: 96,
                                                    height: 96,
                                                    fit: BoxFit.cover,
                                                  ),
                                                )
                                              : const Icon(
                                                  Icons.person,
                                                  size: 44,
                                                  color: Color(0xFF9E9E9E),
                                                ),
                                        ),
                                        Positioned(
                                          bottom: 0,
                                          right: 0,
                                          child: Container(
                                            height: 30,
                                            width: 30,
                                            decoration: const BoxDecoration(
                                              color: Color(0xFF1565C0),
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Icon(
                                              Icons.camera_alt_outlined,
                                              size: 16,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 20),
                                CustomTextField(
                                  controller: _namaController,
                                  label: 'Nama Lengkap',
                                  prefixIcon: Icons.person_outlined,
                                  validator: Validators.validateName,
                                ),
                                const SizedBox(height: 14),
                                CustomTextField(
                                  controller: _usernameController,
                                  label: 'Username',
                                  prefixIcon: Icons.alternate_email_outlined,
                                  validator: Validators.validateUsername,
                                ),
                                const SizedBox(height: 14),
                                CustomTextField(
                                  controller: _emailController,
                                  label: 'Alamat Email',
                                  prefixIcon: Icons.email_outlined,
                                  keyboardType: TextInputType.emailAddress,
                                  validator: Validators.validateEmail,
                                ),
                                const SizedBox(height: 14),
                                CustomTextField(
                                  controller: _waController,
                                  label: 'Nomor WhatsApp',
                                  prefixIcon: Icons.phone_outlined,
                                  prefixText: '+62 ',
                                  keyboardType: TextInputType.phone,
                                  validator: Validators.validatePhone,
                                ),
                                const SizedBox(height: 14),
                                DropdownButtonFormField<String>(
                                  initialValue: _jenisKelamin,
                                  decoration: const InputDecoration(
                                    labelText: 'Jenis Kelamin',
                                    prefixIcon: Icon(Icons.wc_outlined),
                                  ),
                                  items: _genderOptions.map((g) {
                                    return DropdownMenuItem(value: g, child: Text(g));
                                  }).toList(),
                                  onChanged: (v) => setState(() => _jenisKelamin = v),
                                  validator: (v) =>
                                      Validators.validateRequired(v, 'Jenis Kelamin'),
                                ),
                                const SizedBox(height: 14),
                                CustomTextField(
                                  controller: _kotaController,
                                  label: 'Kota',
                                  prefixIcon: Icons.location_city_outlined,
                                  validator: (v) => Validators.validateRequired(v, 'Kota'),
                                ),
                                const SizedBox(height: 14),
                                CustomTextField(
                                  controller: _passwordController,
                                  label: 'Password',
                                  prefixIcon: Icons.lock_outlined,
                                  obscureText: _obscurePassword,
                                  suffixIcon: _obscurePassword
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  onSuffixTap: () =>
                                      setState(() => _obscurePassword = !_obscurePassword),
                                  validator: Validators.validatePassword,
                                ),
                                const SizedBox(height: 14),
                                CustomTextField(
                                  controller: _konfirmasiPasswordController,
                                  label: 'Konfirmasi Password',
                                  prefixIcon: Icons.lock_outlined,
                                  obscureText: _obscureKonfirmasi,
                                  suffixIcon: _obscureKonfirmasi
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  onSuffixTap: () => setState(
                                    () => _obscureKonfirmasi = !_obscureKonfirmasi,
                                  ),
                                  validator: (v) => Validators.validateConfirmPassword(
                                    _passwordController.text,
                                    v,
                                  ),
                                ),
                                const SizedBox(height: 24),
                                SizedBox(
                                  width: double.infinity,
                                  height: 50,
                                  child: ElevatedButton(
                                    onPressed: auth.isLoading ? null : _register,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF1565C0),
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: auth.isLoading
                                        ? const SizedBox(
                                            height: 22,
                                            width: 22,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2.5,
                                              color: Colors.white,
                                            ),
                                          )
                                        : const Text(
                                            'Daftar',
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Sudah punya akun? ',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                      ),
                      TextButton(
                        onPressed: () =>
                            Navigator.pushReplacementNamed(context, '/login'),
                        child: const Text(
                          'Masuk',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
