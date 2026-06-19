import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:social_haven/core/utils/validators.dart';
import 'package:social_haven/core/widgets/custom_widgets.dart';
import 'package:social_haven/presentation/providers/auth_provider.dart';

class ResetPasswordPage extends StatefulWidget {
  final String email;

  const ResetPasswordPage({super.key, required this.email});

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscureNewPassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _codeController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _resetPassword() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    await auth.resetPassword(
      email: widget.email,
      code: _codeController.text.trim(),
      newPassword: _newPasswordController.text,
      confirmPassword: _confirmPasswordController.text,
    );

    if (!mounted) return;

    if (auth.errorMessage == null) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          icon: Icon(
            Icons.check_circle_rounded,
            color: Theme.of(context).colorScheme.primary,
            size: 56,
          ),
          title: const Text('Berhasil'),
          content: const Text('Password Anda berhasil direset. Silakan login dengan password baru Anda.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/login',
                  (_) => false,
                );
              },
              child: const Text('OK'),
            ),
          ],
        ),
      );
    } else {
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
    final colorScheme = theme.colorScheme;
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reset Password'),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth > 600;

          if (isWide) {
            return Center(
              child: SizedBox(
                width: 480,
                child: _buildForm(theme, colorScheme, auth),
              ),
            );
          }

          return _buildForm(theme, colorScheme, auth);
        },
      ),
    );
  }

  Widget _buildForm(ThemeData theme, ColorScheme colorScheme, AuthProvider auth) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 32),
            Container(
              height: 80,
              width: 80,
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.key_rounded,
                size: 40,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Reset Password',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Masukkan kode reset dan password baru Anda',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            if (widget.email.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                widget.email,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            const SizedBox(height: 32),
            CustomTextField(
              controller: _codeController,
              label: 'Kode Reset',
              hintText: '6 digit kode',
              prefixIcon: Icons.pin_outlined,
              keyboardType: TextInputType.number,
              maxLength: 6,
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'Kode reset tidak boleh kosong';
                }
                if (v.trim().length != 6) {
                  return 'Kode reset harus 6 digit';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            CustomTextField(
              controller: _newPasswordController,
              label: 'Password Baru',
              prefixIcon: Icons.lock_outlined,
              obscureText: _obscureNewPassword,
              suffixIcon: _obscureNewPassword
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              onSuffixTap: () =>
                  setState(() => _obscureNewPassword = !_obscureNewPassword),
              validator: Validators.validatePassword,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              controller: _confirmPasswordController,
              label: 'Konfirmasi Password Baru',
              prefixIcon: Icons.lock_outlined,
              obscureText: _obscureConfirmPassword,
              suffixIcon: _obscureConfirmPassword
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              onSuffixTap: () =>
                  setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
              validator: (v) => Validators.validateConfirmPassword(
                _newPasswordController.text,
                v,
              ),
            ),
            const SizedBox(height: 24),
            CustomButton(
              text: 'Reset Password',
              isLoading: auth.isLoading,
              onPressed: _resetPassword,
            ),
            const SizedBox(height: 16),
            Center(
              child: TextButton(
                onPressed: () => Navigator.pushReplacementNamed(context, '/login'),
                child: const Text('Kembali ke Login'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
