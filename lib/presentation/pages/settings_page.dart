import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:social_haven/core/widgets/sport_app_bar.dart';
import 'package:social_haven/presentation/providers/auth_provider.dart';
import 'package:social_haven/presentation/providers/friend_provider.dart';
import 'package:social_haven/presentation/providers/theme_provider.dart';
import 'package:social_haven/data/datasources/firebase/firebase_firestore_datasource.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: const SportAppBar(
        title: Text('Pengaturan'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          const SizedBox(height: 8),
          _buildSectionHeader('Tampilan', Icons.palette_outlined, colorScheme),
          const SizedBox(height: 12),
          _buildThemeCard(context, theme, colorScheme),
          const SizedBox(height: 24),
          _buildSectionHeader('Akun', Icons.person_outline, colorScheme),
          const SizedBox(height: 12),
          _buildAccountCard(context, theme, colorScheme),
          const SizedBox(height: 24),
          _buildSectionHeader('Tentang', Icons.info_outline, colorScheme),
          const SizedBox(height: 12),
          _buildAboutCard(context, theme, colorScheme),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon, ColorScheme colorScheme) {
    return Row(
      children: [
        Icon(icon, size: 18, color: colorScheme.primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: colorScheme.primary,
          ),
        ),
      ],
    );
  }

  Widget _buildThemeCard(BuildContext context, ThemeData theme, ColorScheme colorScheme) {
    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) {
          return Column(
            children: [
              _SettingsTile(
                icon: themeProvider.isDarkMode
                    ? Icons.dark_mode_rounded
                    : Icons.light_mode_rounded,
                iconBgColor: themeProvider.isDarkMode
                    ? const Color(0xFF7C4DFF)
                    : const Color(0xFFFFC107),
                title: 'Mode Gelap',
                subtitle: themeProvider.isDarkMode ? 'Aktif' : 'Nonaktif',
                trailing: Switch.adaptive(
                  value: themeProvider.isDarkMode,
                  onChanged: (_) => themeProvider.toggleTheme(),
                  activeTrackColor: colorScheme.primary,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildAccountCard(BuildContext context, ThemeData theme, ColorScheme colorScheme) {
    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _SettingsTile(
            icon: Icons.groups_outlined,
            iconBgColor: const Color(0xFF5C6BC0),
            title: 'Komunitas',
            subtitle: 'Lihat dan gabung komunitas olahraga',
            trailing: Icon(Icons.chevron_right_rounded, color: colorScheme.onSurfaceVariant),
            onTap: () => Navigator.pushNamed(context, '/community'),
          ),
          Divider(height: 1, indent: 60, color: colorScheme.outline.withValues(alpha: 0.2)),
          _SettingsTile(
            icon: Icons.cleaning_services_outlined,
            iconBgColor: const Color(0xFF43A047),
            title: 'Hapus Cache',
            subtitle: 'Bersihkan data sementara',
            trailing: Icon(Icons.chevron_right_rounded, color: colorScheme.onSurfaceVariant),
            onTap: () => _confirmClearCache(context),
          ),
          Divider(height: 1, indent: 60, color: colorScheme.outline.withValues(alpha: 0.2)),
          _SettingsTile(
            icon: Icons.logout_rounded,
            iconBgColor: const Color(0xFFE53935),
            title: 'Keluar',
            subtitle: 'Keluar dari akun Anda',
            trailing: Icon(Icons.chevron_right_rounded, color: colorScheme.onSurfaceVariant),
            onTap: () => _confirmLogout(context),
          ),
          Divider(height: 1, indent: 60, color: colorScheme.outline.withValues(alpha: 0.2)),
          _SettingsTile(
            icon: Icons.delete_forever_rounded,
            iconBgColor: const Color(0xFFD32F2F),
            title: 'Hapus Akun',
            subtitle: 'Hapus akun secara permanen',
            trailing: Icon(Icons.chevron_right_rounded, color: colorScheme.onSurfaceVariant),
            onTap: () => _confirmDeleteAccount(context),
          ),
        ],
      ),
    );
  }

  Widget _buildAboutCard(BuildContext context, ThemeData theme, ColorScheme colorScheme) {
    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _SettingsTile(
            icon: Icons.info_outline_rounded,
            iconBgColor: colorScheme.primary,
            title: 'CariSobat',
            subtitle: 'Versi 1.0.0+1',
            trailing: const SizedBox.shrink(),
          ),
          Divider(height: 1, indent: 60, color: colorScheme.outline.withValues(alpha: 0.2)),
          _SettingsTile(
            icon: Icons.description_outlined,
            iconBgColor: const Color(0xFF5C6BC0),
            title: 'Tentang Aplikasi',
            subtitle: 'Platform mencari teman olahraga',
            trailing: Icon(Icons.chevron_right_rounded, color: colorScheme.onSurfaceVariant),
            onTap: () => _showAboutDialog(context),
          ),
          Divider(height: 1, indent: 60, color: colorScheme.outline.withValues(alpha: 0.2)),
          _SettingsTile(
            icon: Icons.star_outline_rounded,
            iconBgColor: const Color(0xFFFFC107),
            title: 'Beri Rating',
            subtitle: 'Bantu kami berkembang',
            trailing: Icon(Icons.chevron_right_rounded, color: colorScheme.onSurfaceVariant),
            onTap: () async {
              final uri = Uri.parse('market://details?id=com.example.social_haven');
              if (await canLaunchUrl(uri)) {
                await launchUrl(uri);
              } else {
                final webUri = Uri.parse('https://play.google.com/store/apps/details?id=com.example.social_haven');
                if (await canLaunchUrl(webUri)) {
                  await launchUrl(webUri, mode: LaunchMode.externalApplication);
                }
              }
            },
          ),
        ],
      ),
    );
  }

  Future<void> _confirmClearCache(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Hapus Cache'),
        content: const Text('Hapus data sementara seperti gambar yang di-cache? Data akun tidak akan terpengaruh.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(c).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(c).pop(true),
            child: const Text('Hapus', style: TextStyle(color: Color(0xFF43A047))),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.clear();
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Cache berhasil dibersihkan')),
        );
      } catch (e) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal membersihkan cache: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }

  void _showAboutDialog(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'CariSobat',
      applicationVersion: '1.0.0+1',
      applicationIcon: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF0D47A1), Color(0xFF1565C0), Color(0xFF42A5F5)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.sports_soccer, color: Colors.white, size: 28),
      ),
      children: const [
        Padding(
          padding: EdgeInsets.only(top: 8),
          child: Text(
            'CariSobat adalah platform untuk mencari teman olahraga. '
            'Temukan event olahraga terdekat, gabung dengan komunitas, '
            'dan tetap aktif bersama teman-teman baru Anda.',
          ),
        ),
      ],
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Konfirmasi'),
        content: const Text('Apakah Anda yakin ingin keluar?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(c).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(c).pop(true),
            child: const Text('Keluar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      context.read<FriendProvider>().reset();
      await context.read<AuthProvider>().logout();
      if (!context.mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil('/login', (r) => false);
    }
  }

  Future<void> _confirmDeleteAccount(BuildContext context) async {
    final auth = context.read<AuthProvider>();
    final user = auth.user;
    if (user == null) return;

    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.red),
            SizedBox(width: 8),
            Text('Hapus Akun'),
          ],
        ),
        content: const Text(
          'Apakah Anda yakin ingin menghapus akun secara permanen? '
          'Semua data Anda akan hilang dan tidak dapat dikembalikan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(c).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(c).pop(true),
            child: const Text('Hapus', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (ok == true && context.mounted) {
      try {
        final firestore = FirebaseFirestoreDatasource();
        await firestore.deleteAccount(user.id, user.uid);
        if (!context.mounted) return;
        context.read<FriendProvider>().reset();
        await auth.logout();
        if (!context.mounted) return;
        Navigator.of(context).pushNamedAndRemoveUntil('/login', (r) => false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Akun berhasil dihapus')),
        );
      } catch (e) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menghapus akun: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final Color iconBgColor;
  final String title;
  final String subtitle;
  final Widget trailing;
  final VoidCallback? onTap;

  const _SettingsTile({
    required this.icon,
    required this.iconBgColor,
    required this.title,
    required this.subtitle,
    required this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: iconBgColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 20, color: iconBgColor),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            trailing,
          ],
        ),
      ),
    );
  }
}
