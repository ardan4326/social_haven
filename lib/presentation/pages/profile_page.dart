import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:social_haven/core/widgets/custom_widgets.dart';
import 'package:social_haven/presentation/providers/auth_provider.dart';
import 'package:social_haven/presentation/providers/profile_provider.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProfileProvider>().loadProfile();
    });
  }

  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      if (!mounted) return;
      final profileProvider = context.read<ProfileProvider>();
      try {
        await profileProvider.updatePhoto(File(picked.path));
        if (!mounted) return;

        // Sinkronisasi data ke AuthProvider agar perubahan terlihat secara global
        if (profileProvider.profile != null) {
          context.read<AuthProvider>().setUser(profileProvider.profile!);
        }

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Foto berhasil diperbarui')),
        );
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }
  }

  Future<void> _openWhatsApp(String? whatsapp) async {
    if (whatsapp == null || whatsapp.isEmpty) return;
    final cleaned = whatsapp.replaceAll(RegExp(r'[\s\-]'), '');
    final number = cleaned.startsWith('62')
        ? cleaned
        : '62${cleaned.substring(1)}';
    final uri = Uri.parse('https://wa.me/$number');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar'),
        content: const Text('Apakah Anda yakin ingin keluar?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<AuthProvider>().logout();
              Navigator.pushReplacementNamed(context, '/login');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final profileProvider = context.watch<ProfileProvider>();
    final authProvider = context.watch<AuthProvider>();
    final user = profileProvider.profile ?? authProvider.user;

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: RefreshIndicator(
        onRefresh: () => context.read<ProfileProvider>().loadProfile(),
        child: profileProvider.isLoading && user == null
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  children: [
                    // Banner & Profile Header
                    Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.topCenter,
                      children: [
                        // Banner Image
                        Container(
                          height: 80,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            image: const DecorationImage(
                              image: NetworkImage(
                                'https://images.unsplash.com/photo-1530549387074-d5622d2c420a?q=80&w=2070&auto=format&fit=crop',
                              ),
                              fit: BoxFit.cover,
                            ),
                            color: colorScheme.primary,
                          ),
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.black.withValues(alpha: 0.3),
                                  Colors.transparent,
                                ],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                            ),
                          ),
                        ),
                        // Top Bar Actions
                        Positioned(
                          top: MediaQuery.of(context).padding.top + 10,
                          left: 16,
                          right: 16,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Row(
                                children: [
                                  Icon(Icons.sports_soccer, color: Colors.white),
                                  SizedBox(width: 8),
                                  Text(
                                    'SportMate',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                    ),
                                  ),
                                ],
                              ),
                              IconButton(
                                icon: const Icon(Icons.notifications_none, color: Colors.white),
                                onPressed: () {},
                              ),
                            ],
                          ),
                        ),
                        // Profile Content Card
                        Container(
                          margin: const EdgeInsets.only(top: 60),
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surface,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(24),
                            ),
                          ),
                          child: Column(
                            children: [
                              const SizedBox(height: 45),
                              // Name & username
                              Text(
                                user?.name ?? 'Budi Satria',
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: colorScheme.onSurface,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '@${user?.username ?? 'budisatria'}',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: colorScheme.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.location_on,
                                    size: 16,
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    user?.city ?? 'Jakarta Selatan',
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 24),

                              // Stats Card
                              Container(
                                margin: const EdgeInsets.symmetric(horizontal: 20),
                                padding: const EdgeInsets.symmetric(vertical: 10),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.surface,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: colorScheme.outlineVariant.withValues(alpha: 0.3)),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.03),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                  children: [
                                    _StatItem(
                                      value: '${user?.friendCount ?? profileProvider.friendCount}',
                                      label: 'Teman',
                                      icon: Icons.people_outline,
                                    ),
                                    _divider(),
                                    _StatItem(
                                      value: '${user?.eventCount ?? profileProvider.eventCount}',
                                      label: 'Event Diikuti',
                                      icon: Icons.calendar_today_outlined,
                                    ),
                                    _divider(),
                                    const _StatItem(
                                      value: '4.8',
                                      label: 'Rating',
                                      icon: Icons.star,
                                      iconColor: Colors.blue,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 24),

                              // Informas Profil
                              _SectionHeader(title: 'Informasi Profil'),
                              _ProfileInfoCard(user: user),

                              const SizedBox(height: 16),
                              // Payment Status
                              _PaymentStatusCard(),

                              const SizedBox(height: 24),
                              // Action Buttons
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 20),
                                child: Column(
                                  children: [
                                    _ActionButton(
                                      text: 'Ubah Profil',
                                      onPressed: () async {
                                        final provider = context.read<ProfileProvider>();
                                        await Navigator.pushNamed(context, '/edit-profile');
                                        if (mounted) provider.loadProfile();
                                      },
                                      icon: Icons.edit,
                                      color: colorScheme.primary,
                                    ),
                                    const SizedBox(height: 12),
                                    _ActionButton(
                                      text: 'Hubungi WhatsApp',
                                      onPressed: () => _openWhatsApp(user?.whatsapp),
                                      icon: Icons.chat_bubble_outline,
                                      color: Colors.green,
                                    ),
                                    const SizedBox(height: 12),
                                    _ActionButton(
                                      text: 'Bagikan Profil',
                                      onPressed: () {},
                                      icon: Icons.share_outlined,
                                      color: colorScheme.onSurfaceVariant,
                                      isOutline: true,
                                    ),
                                    const SizedBox(height: 12),
                                    _ActionButton(
                                      text: 'Keluar',
                                      onPressed: _confirmLogout,
                                      icon: Icons.logout,
                                      color: colorScheme.error,
                                      isOutline: true,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 40),
                            ],
                          ),
                        ),
                        // Avatar Overlapping
                        Positioned(
                          top: 35,
                          child: Stack(
                            children: [
                              SportAvatar(
                                photo: user?.photoUrl,
                                name: user?.name ?? 'User',
                                size: 50,
                                showBorder: true,
                                borderColor: theme.colorScheme.surface,
                                onTap: _pickPhoto,
                              ),
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: GestureDetector(
                                  onTap: _pickPhoto,
                                  child: Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      color: colorScheme.primary,
                                      shape: BoxShape.circle,
                                      border: Border.all(color: Colors.white, width: 1.5),
                                    ),
                                    child: const Icon(
                                      Icons.camera_alt,
                                      size: 14,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _divider() {
    return Container(
      height: 40,
      width: 1,
      color: Colors.grey.withValues(alpha: 0.2),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;
  final Color? iconColor;

  const _StatItem({
    required this.value,
    required this.label,
    required this.icon,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Icon(icon, color: iconColor ?? theme.colorScheme.primary, size: 20),
        const SizedBox(height: 4),
        Text(
          value,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontSize: 10,
          ),
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
      ),
    );
  }
}

class _ProfileInfoCard extends StatelessWidget {
  final dynamic user;
  const _ProfileInfoCard({this.user});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Column(
        children: [
          _InfoRow(
            icon: Icons.person_outline,
            label: 'Jenis Kelamin',
            value: user?.gender ?? 'Laki-laki',
          ),
          const Divider(height: 24),
          _InfoRow(
            icon: Icons.phone_outlined,
            label: 'Nomor WhatsApp',
            value: user?.whatsapp ?? '+62 812 3456 7890',
            trailing: const Icon(Icons.open_in_new, size: 16),
          ),
          const Divider(height: 24),
          _InfoRow(
            icon: Icons.sports_soccer_outlined,
            label: 'Olahraga Favorit',
            valueWidget: Row(
              children: [
                Text(
                  user?.favoriteSport ?? 'Sepak Bola',
                  style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'PRO',
                    style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const SizedBox(width: 32),
              _SportChip(icon: Icons.sports_basketball, label: 'Basket'),
              const SizedBox(width: 8),
              _SportChip(icon: Icons.sports_tennis, label: 'Badminton'),
              const SizedBox(width: 8),
              _SportChip(icon: Icons.directions_run, label: 'Lari'),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? value;
  final Widget? valueWidget;
  final Widget? trailing;

  const _InfoRow({
    required this.icon,
    required this.label,
    this.value,
    this.valueWidget,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, size: 20, color: theme.colorScheme.primary),
        const SizedBox(width: 12),
        Text(
          label,
          style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        const Spacer(),
        if (valueWidget != null) valueWidget! else Text(
          value ?? '-',
          style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        if (trailing != null) ...[
          const SizedBox(width: 8),
          trailing!,
        ],
      ],
    );
  }
}

class _SportChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _SportChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.grey.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.grey),
          const SizedBox(width: 4),
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }
}

class _PaymentStatusCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7ED),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.orange.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.account_balance_wallet_outlined, size: 20, color: Colors.brown),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Status Pembayaran Sewa Lapangan',
                  style: TextStyle(color: Colors.brown, fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
              Text(
                '75%',
                style: TextStyle(color: Colors.orange.shade800, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: 0.75,
              minHeight: 8,
              backgroundColor: Colors.orange.withValues(alpha: 0.1),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.brown),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Sisa pembayaran: Rp 50.000 untuk Pertandingan Futsal Sabtu ini.',
            style: theme.textTheme.bodySmall?.copyWith(color: Colors.brown.withValues(alpha: 0.8)),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final IconData icon;
  final Color color;
  final bool isOutline;

  const _ActionButton({
    required this.text,
    required this.onPressed,
    required this.icon,
    required this.color,
    this.isOutline = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isOutline) {
      return SizedBox(
        width: double.infinity,
        height: 50,
        child: OutlinedButton.icon(
          onPressed: onPressed,
          icon: Icon(icon, size: 20, color: color),
          label: Text(
            text,
            style: TextStyle(color: color, fontWeight: FontWeight.bold),
          ),
          style: OutlinedButton.styleFrom(
            side: BorderSide(color: color.withValues(alpha: 0.5)),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      );
    }
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 20, color: Colors.white),
        label: Text(
          text,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}

