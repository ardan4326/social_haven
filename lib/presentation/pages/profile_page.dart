
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shimmer/shimmer.dart';

import 'package:social_haven/core/utils/image_helper.dart';
import 'package:social_haven/core/widgets/custom_widgets.dart';
import 'package:social_haven/core/widgets/sport_app_bar.dart';
import 'package:social_haven/core/widgets/sport_pattern_painter.dart';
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
      if (!mounted) return;
      context.read<ProfileProvider>().loadProfile();
    });
  }

  void _showFullImage(String? imageUrl) {
    if (imageUrl == null || imageUrl.isEmpty) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _FullScreenImagePage(imageUrl: imageUrl),
      ),
    );
  }

  Future<void> _openWhatsApp(String? phone) async {
    if (phone == null || phone.isEmpty) return;
    final digits = phone.replaceAll(RegExp(r'[^0-9]'), '');
    String number;
    if (digits.startsWith('62')) {
      number = digits;
    } else if (digits.startsWith('0')) {
      number = '62${digits.substring(1)}';
    } else {
      number = '62$digits';
    }
    final uri = Uri.parse('https://wa.me/$number');
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {}
  }

  String _formatPhone(String raw) {
    final digits = raw.replaceAll(RegExp(r"[^0-9]"), '');
    if (digits.startsWith('62')) return '+$digits';
    if (digits.startsWith('0')) return '+62${digits.substring(1)}';
    return '+$digits';
  }

  void _shareProfile(dynamic user) {
    final text = 'Profil ${user.name}\n'
        '@${user.username}\n'
        '${user.city != null ? '📍 ${user.city}' : ''}\n'
        '${user.favoriteSport != null ? '🏅 ${user.favoriteSport}' : ''}\n\n'
        'Gabung di CariSobat untuk cari teman olahraga! 🏃‍♂️⚽';
    Share.share(text);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final profileProvider = context.watch<ProfileProvider>();
    final user = profileProvider.profile;

    if (user == null) {
      return Scaffold(
        appBar: SportAppBar(
          automaticallyImplyLeading: false,
          title: const Text('Profil'),
        ),
        body: _buildProfileShimmer(),
      );
    }

    return Scaffold(
      appBar: SportAppBar(
        automaticallyImplyLeading: false,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Cari', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
            const Text('Sobat', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFFBBDEFB))),
            const SizedBox(width: 12),
            Container(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: const Icon(Icons.settings_outlined, color: Colors.white, size: 20),
                onPressed: () => Navigator.pushNamed(context, '/settings'),
                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                padding: EdgeInsets.zero,
              ),
            ),
          ],
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () => context.read<ProfileProvider>().loadProfile(),
        child: SingleChildScrollView(
          child: Column(
            children: [
              _buildCover(user, colorScheme),
              Transform.translate(
                offset: const Offset(0, -30),
                child: GestureDetector(
                  onTap: () => _showFullImage(user.photoUrl),
                  child: Stack(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: colorScheme.surface,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.12),
                              blurRadius: 15,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: SportAvatar(
                          imageUrl: user.photoUrl,
                          name: user.name,
                          radius: 55,
                          showBorder: true,
                        ),
                      ),
                      Positioned(
                        bottom: 5,
                        right: 5,
                        child: Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: user.isOnline
                                ? const Color(0xFF43A047)
                                : colorScheme.surfaceContainerHighest,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: colorScheme.surface,
                              width: 3,
                            ),
                          ),
                          child: Icon(
                            user.isOnline ? Icons.circle : Icons.circle_outlined,
                            size: 10,
                            color: user.isOnline
                                ? Colors.white
                                : colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              _buildProfileInfo(user, theme, colorScheme),
              const SizedBox(height: 16),
              _buildCompletionIndicator(user, colorScheme),
              const SizedBox(height: 20),
              _buildStatsCard(profileProvider, theme, colorScheme),
              const SizedBox(height: 16),
              _buildBioCard(user, theme, colorScheme),
              const SizedBox(height: 16),
              _buildInfoSection(user, theme, colorScheme),
              const SizedBox(height: 24),
              _buildActionButtons(user, theme, colorScheme),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Profile Shimmer Loading ───────────────────────────────
  Widget _buildProfileShimmer() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor = isDark ? Colors.grey[800]! : Colors.grey[300]!;
    final highlightColor = isDark ? Colors.grey[700]! : Colors.grey[100]!;

    return SingleChildScrollView(
      child: Column(
        children: [
          // Cover shimmer
          Shimmer.fromColors(
            baseColor: baseColor,
            highlightColor: highlightColor,
            child: Container(
              height: 200,
              width: double.infinity,
              color: baseColor,
            ),
          ),
          Transform.translate(
            offset: const Offset(0, -30),
            child: Shimmer.fromColors(
              baseColor: baseColor,
              highlightColor: highlightColor,
              child: Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: baseColor,
                  border: Border.all(color: Colors.white, width: 5),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          // Name shimmer
          Shimmer.fromColors(
            baseColor: baseColor,
            highlightColor: highlightColor,
            child: Container(
              height: 22,
              width: 150,
              decoration: BoxDecoration(
                color: baseColor,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          const SizedBox(height: 8),
          // Username shimmer
          Shimmer.fromColors(
            baseColor: baseColor,
            highlightColor: highlightColor,
            child: Container(
              height: 14,
              width: 100,
              decoration: BoxDecoration(
                color: baseColor,
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ),
          const SizedBox(height: 24),
          // Stats card shimmer
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Shimmer.fromColors(
              baseColor: baseColor,
              highlightColor: highlightColor,
              child: Container(
                height: 100,
                decoration: BoxDecoration(
                  color: baseColor,
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Info card shimmer
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Shimmer.fromColors(
              baseColor: baseColor,
              highlightColor: highlightColor,
              child: Container(
                height: 120,
                decoration: BoxDecoration(
                  color: baseColor,
                  borderRadius: BorderRadius.circular(22),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Profile Completion Indicator ─────────────────────────────
  Widget _buildCompletionIndicator(dynamic user, ColorScheme colorScheme) {
    int completed = 0;
    int total = 6;
    if (user.photoUrl != null && user.photoUrl!.isNotEmpty) completed++;
    if (user.bio != null && user.bio!.isNotEmpty) completed++;
    if (user.city != null && user.city!.isNotEmpty) completed++;
    if (user.favoriteSport != null && user.favoriteSport!.isNotEmpty) completed++;
    if (user.whatsapp != null && user.whatsapp!.isNotEmpty) completed++;
    if (user.gender != null && user.gender!.isNotEmpty) completed++;

    final percentage = (completed / total * 100).round();
    final isComplete = percentage == 100;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isComplete
              ? const Color(0xFF43A047).withValues(alpha: 0.1)
              : colorScheme.primaryContainer.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isComplete
                ? const Color(0xFF43A047).withValues(alpha: 0.3)
                : colorScheme.primary.withValues(alpha: 0.2),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isComplete ? Icons.check_circle : Icons.info_outline,
                  size: 18,
                  color: isComplete ? const Color(0xFF43A047) : colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  isComplete ? 'Profil Lengkap!' : 'Lengkapi Profil Anda',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isComplete ? const Color(0xFF43A047) : colorScheme.onSurface,
                  ),
                ),
                const Spacer(),
                Text(
                  '$percentage%',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: isComplete ? const Color(0xFF43A047) : colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: completed / total,
                backgroundColor: colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                color: isComplete ? const Color(0xFF43A047) : colorScheme.primary,
                minHeight: 6,
              ),
            ),
            if (!isComplete) ...[
              const SizedBox(height: 10),
              Text(
                'Tambahkan ${_getMissingFields(user)} untuk melengkapi profil.',
                style: TextStyle(fontSize: 12, color: colorScheme.onSurfaceVariant),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _getMissingFields(dynamic user) {
    final missing = <String>[];
    if (user.photoUrl == null || user.photoUrl!.isEmpty) missing.add('foto profil');
    if (user.bio == null || user.bio!.isEmpty) missing.add('bio');
    if (user.city == null || user.city!.isEmpty) missing.add('kota');
    if (user.favoriteSport == null || user.favoriteSport!.isEmpty) missing.add('olahraga favorit');
    if (user.whatsapp == null || user.whatsapp!.isEmpty) missing.add('WhatsApp');
    if (user.gender == null || user.gender!.isEmpty) missing.add('jenis kelamin');
    if (missing.isEmpty) return '';
    if (missing.length == 1) return missing[0];
    if (missing.length == 2) return '${missing[0]} dan ${missing[1]}';
    return '${missing.sublist(0, missing.length - 1).join(', ')}, dan ${missing.last}';
  }

  // ─── Cover ──────────────────────────────────────────────────
  Widget _buildCover(dynamic user, ColorScheme colorScheme) {
    final hasImage = user.coverPhoto != null || user.photoUrl != null;
    return SizedBox(
      height: 200,
      width: double.infinity,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: hasImage
                ? AppImage(
                    url: (user.coverPhoto ?? user.photoUrl)!,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: double.infinity,
                  )
                : Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF1976D2), Color(0xFF0D47A1), Color(0xFF1565C0)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: CustomPaint(
                      painter: SportPatternPainter(
                        type: SportPatternType.general,
                        opacity: 0.12,
                      ),
                      size: Size.infinite,
                    ),
                  ),
          ),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.1),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Profile Info ───────────────────────────────────────────
  Widget _buildProfileInfo(dynamic user, ThemeData theme, ColorScheme colorScheme) {
    return Column(
      children: [
        Text(
          user.name,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            fontSize: 26,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '@${user.username}',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        if (user.city != null) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF1976D2).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.location_on_outlined, size: 16, color: const Color(0xFF1976D2)),
                const SizedBox(width: 4),
                Text(
                  user.city!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: const Color(0xFF1976D2),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  // ─── Stats Card ─────────────────────────────────────────────
  Widget _buildStatsCard(ProfileProvider provider, ThemeData theme, ColorScheme colorScheme) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1565C0).withValues(alpha: 0.1),
              blurRadius: 25,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              child: SizedBox(
                height: 32,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            const Color(0xFF1565C0).withValues(alpha: 0.4),
                            const Color(0xFF42A5F5).withValues(alpha: 0.25),
                          ],
                        ),
                      ),
                    ),
                    CustomPaint(
                      painter: SportPatternPainter(
                        type: SportPatternType.general,
                        opacity: 0.08,
                      ),
                      size: Size.infinite,
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Row(
                children: [
                  Expanded(child: _StatItem(icon: Icons.people_outline, value: '${provider.friendCount}', label: 'Teman', color: const Color(0xFF1976D2))),
                  _dividerV(colorScheme),
                  Expanded(child: _StatItem(icon: Icons.event_outlined, value: '${provider.eventCount}', label: 'Event Diikuti', color: const Color(0xFF1976D2))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dividerV(ColorScheme colorScheme) {
    return Container(width: 1, height: 40, color: colorScheme.outline.withValues(alpha: 0.2));
  }

  // ─── Bio Card ───────────────────────────────────────────────
  Widget _buildBioCard(dynamic user, ThemeData theme, ColorScheme colorScheme) {
    final bio = user.bio;
    if (bio == null || bio.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF1976D2).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(Icons.format_quote, size: 24, color: Color(0xFF1976D2)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Bio', style: theme.textTheme.labelSmall?.copyWith(color: colorScheme.onSurfaceVariant)),
                  const SizedBox(height: 4),
                  Text(
                    bio,
                    style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Info Section ──────────────────────────────────────────
  Widget _buildInfoSection(dynamic user, ThemeData theme, ColorScheme colorScheme) {
    final items = <_InfoItem>[
      _InfoItem(icon: Icons.person_outline, label: 'Jenis Kelamin', value: user.gender ?? 'Laki-laki'),
      if (user.whatsapp != null && user.whatsapp!.isNotEmpty)
        _InfoItem(icon: Icons.chat_outlined, label: 'Nomor WhatsApp', value: _formatPhone(user.whatsapp!)),
      _InfoItem(icon: Icons.directions_run_outlined, label: 'Olahraga Favorit', value: user.favoriteSport ?? 'Belum diatur'),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Informasi Profil', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 6),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              children: List.generate(items.length, (i) {
                final item = items[i];
                final isLast = i == items.length - 1;
                return _InfoRowWidget(item: item, isLast: isLast, theme: theme, colorScheme: colorScheme);
              }),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Action Buttons ─────────────────────────────────────────
  Widget _buildActionButtons(dynamic user, ThemeData theme, ColorScheme colorScheme) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pushNamed(context, '/edit-profile'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1976D2),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      textStyle: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600, fontSize: 13),
                    ),
                    child: const Text('Ubah Profil'),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () => _openWhatsApp(user.whatsapp),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF25D366),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      textStyle: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600, fontSize: 13),
                    ),
                    child: const Text('WhatsApp'),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: OutlinedButton.icon(
              onPressed: () => _shareProfile(user),
              icon: const Icon(Icons.share_outlined, size: 20),
              label: const Text('Bagikan Profil'),
              style: OutlinedButton.styleFrom(
                foregroundColor: colorScheme.primary,
                side: BorderSide(color: colorScheme.primary.withValues(alpha: 0.4)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                textStyle: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600, fontSize: 13),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Helper Widgets ──────────────────────────────────────────

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const _StatItem({required this.icon, required this.value, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: Center(child: Icon(icon, size: 20, color: color)),
        ),
        const SizedBox(height: 12),
        Text(value, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, fontSize: 22)),
        const SizedBox(height: 6),
        Text(label, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
      ],
    );
  }
}

class _InfoItem {
  final IconData icon;
  final String label;
  final String value;
  const _InfoItem({required this.icon, required this.label, required this.value});
}

class _InfoRowWidget extends StatelessWidget {
  final _InfoItem item;
  final bool isLast;
  final ThemeData theme;
  final ColorScheme colorScheme;

  const _InfoRowWidget({required this.item, required this.isLast, required this.theme, required this.colorScheme});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFF1976D2).withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Center(child: Icon(item.icon, size: 20, color: const Color(0xFF1976D2))),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.label, style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant)),
                    const SizedBox(height: 2),
                    Text(item.value, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, size: 20, color: colorScheme.onSurfaceVariant.withValues(alpha: 0.4)),
            ],
          ),
        ),
        if (!isLast) Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Divider(height: 1, color: colorScheme.outline.withValues(alpha: 0.12)),
        ),
      ],
    );
  }
}

class _FullScreenImagePage extends StatelessWidget {
  final String imageUrl;
  const _FullScreenImagePage({required this.imageUrl});

  bool _isBase64(String s) => s.startsWith('data:image') || (s.length > 100 && !s.startsWith('http') && !s.startsWith('gs://'));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Center(
        child: InteractiveViewer(
          minScale: 0.5,
          maxScale: 4.0,
          child: _isBase64(imageUrl)
              ? Image.memory(
                  base64Decode(imageUrl.contains(',') ? imageUrl.split(',').last : imageUrl),
                  fit: BoxFit.contain,
                )
              : AppImage(
                  url: imageUrl,
                  fit: BoxFit.contain,
                ),
        ),
      ),
    );
  }
}


