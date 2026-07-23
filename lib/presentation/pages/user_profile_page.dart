import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:social_haven/core/utils/image_helper.dart';

import 'package:social_haven/core/widgets/custom_widgets.dart';
import 'package:social_haven/data/models/user_model.dart';
import 'package:social_haven/data/repositories/user_repository_impl.dart';
import 'package:social_haven/presentation/providers/auth_provider.dart';
import 'package:social_haven/presentation/providers/block_provider.dart';

class UserProfilePage extends StatefulWidget {
  final int userId;

  const UserProfilePage({super.key, required this.userId});

  @override
  State<UserProfilePage> createState() => _UserProfilePageState();
}

class _UserProfilePageState extends State<UserProfilePage> {
  bool _isLoading = true;
  UserModel? _user;
  int _friendCount = 0;
  int _eventCount = 0;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadUserLocal());
  }

  Future<void> _loadUserLocal() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final repo = UserRepositoryImpl();
      final entity = await repo.getProfile(userId: widget.userId);
      final model = UserModel.fromEntity(entity);
      setState(() {
        _user = model;
        _friendCount = entity.friendCount;
        _eventCount = entity.eventCount;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _openWhatsApp(String? whatsapp) async {
    if (whatsapp == null || whatsapp.isEmpty) return;
    final digits = whatsapp.replaceAll(RegExp(r'[^0-9]'), '');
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

  // Chat/send-friend helpers removed — not referenced by current UI.

  void _confirmBlock(BuildContext context, BlockProvider blockProvider) {
    final auth = context.read<AuthProvider>();
    final currentUser = auth.user;
    if (currentUser == null) return;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Blokir Pengguna'),
        content: Text('Blokir ${_user?.name ?? 'pengguna ini'}? '
            'Anda tidak akan melihat konten dari pengguna ini lagi.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await blockProvider.blockUser(currentUser.id, widget.userId);
              if (ctx.mounted) {
                ScaffoldMessenger.of(ctx).showSnackBar(
                  const SnackBar(content: Text('Pengguna berhasil diblokir')),
                );
                Navigator.pop(ctx);
              }
            },
            child: const Text('Blokir', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showReportDialog(BuildContext context, BlockProvider blockProvider) {
    final auth = context.read<AuthProvider>();
    final currentUser = auth.user;
    if (currentUser == null) return;

    String? selectedReason;
    final descriptionController = TextEditingController();

    final reasons = [
      'Spam',
      'Pelecehan atau kekerasan',
      'Konten tidak pantas',
      'Penipuan',
      'Akun palsu',
      'Lainnya',
    ];

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Laporkan Pengguna'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pilih alasan pelaporan:',
                  style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                ...reasons.map((reason) => RadioListTile<String>(
                  value: reason,
                  groupValue: selectedReason,
                  onChanged: (value) => setState(() => selectedReason = value),
                  title: Text(reason, style: const TextStyle(fontSize: 14)),
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                )),
                const SizedBox(height: 12),
                TextField(
                  controller: descriptionController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: 'Deskripsi tambahan (opsional)',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding: const EdgeInsets.all(12),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: selectedReason == null
                  ? null
                  : () async {
                      Navigator.pop(ctx);
                      await blockProvider.reportUser(
                        reporterId: currentUser.id,
                        reporterName: currentUser.name,
                        reportedId: widget.userId,
                        reason: selectedReason!,
                        description: descriptionController.text.trim().isEmpty
                            ? null
                            : descriptionController.text.trim(),
                      );
                      if (ctx.mounted) {
                        ScaffoldMessenger.of(ctx).showSnackBar(
                          const SnackBar(
                            content: Text('Laporan berhasil dikirim. Terima kasih!'),
                          ),
                        );
                      }
                    },
              child: const Text(
                'Kirim',
                style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final authProvider = context.watch<AuthProvider>();
    final blockProvider = context.watch<BlockProvider>();
    final isOwnProfile = authProvider.user?.id == widget.userId;
    final isBlocked = blockProvider.isBlocked(widget.userId);

    if (_isLoading && _user == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Profil'), centerTitle: true),
        body: Center(child: Text(_errorMessage ?? 'Gagal memuat profil')),
      );
    }

    final user = _user!;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('', style: theme.textTheme.titleMedium),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Cover image + avatar (overlapping)
            Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                SizedBox(
                  height: 180,
                  width: double.infinity,
                  child: user.photoUrl != null
                      ? AppImage(
                          url: user.photoUrl!,
                          fit: BoxFit.cover,
                          width: double.infinity,
                        )
                      : SvgPicture.asset(
                          'assets/images/hero_banner.svg',
                          fit: BoxFit.cover,
                          width: double.infinity,
                        ),
                ),
                Positioned(
                  bottom: -56,
                  child: Stack(
                    children: [
                      GestureDetector(
                        onTap: () => _showFullImage(user.photoUrl),
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surface,
                            shape: BoxShape.circle,
                          ),
                          child: SportAvatar(
                            imageUrl: user.photoUrl,
                            name: user.name,
                            size: 72,
                            showBorder: true,
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 2,
                        right: 2,
                        child: Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            color: user.isOnline
                                ? const Color(0xFF43A047)
                                : theme.colorScheme.surfaceContainerHighest,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: theme.colorScheme.surface,
                              width: 3,
                            ),
                          ),
                          child: Icon(
                            user.isOnline ? Icons.circle : Icons.circle_outlined,
                            size: 8,
                            color: user.isOnline
                                ? Colors.white
                                : theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 72),

            // Name, username, city
            Text(
              user.name,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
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
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.location_on_outlined,
                      size: 14, color: colorScheme.onSurfaceVariant),
                  const SizedBox(width: 4),
                  Text(user.city!,
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: colorScheme.onSurfaceVariant)),
                ],
              ),
            ],

            const SizedBox(height: 16),

            // Stats cards
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      margin: const EdgeInsets.only(right: 8),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surface,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          Text('$_friendCount',
                              style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold)),
                          const SizedBox(height: 6),
                          Text('Teman',
                              style: theme.textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant)),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surface,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          Text('$_eventCount',
                              style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold)),
                          const SizedBox(height: 6),
                          Text('Event Diikuti',
                              style: theme.textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant)),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      margin: const EdgeInsets.only(left: 8),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surface,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.sports_outlined, size: 18, color: theme.colorScheme.primary),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  user.favoriteSport ?? '-',
                                  style: theme.textTheme.bodyLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text('Olahraga',
                              style: theme.textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Info card + actions
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Informasi Profil',
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 12),

                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        if (user.gender != null)
                          ListTile(
                            leading: const Icon(Icons.person_outline),
                            title: const Text('Jenis Kelamin'),
                            subtitle: Text(user.gender!),
                          ),
                        if (user.whatsapp != null && user.whatsapp!.isNotEmpty)
                          ListTile(
                            leading: const Icon(Icons.message_outlined),
                            title: const Text('Nomor WhatsApp'),
                            subtitle: Text(user.whatsapp!),
                            trailing: IconButton(
                              icon: const Icon(Icons.open_in_new_outlined),
                              onPressed: () => _openWhatsApp(user.whatsapp),
                            ),
                          ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  if (!isOwnProfile) ...[
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: const Color(0xFF25D366),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ElevatedButton(
                        onPressed: () => _openWhatsApp(user.whatsapp),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          foregroundColor: Colors.white,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: Text('Hubungi WhatsApp',
                            style: theme.textTheme.titleMedium
                                ?.copyWith(color: Colors.white)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: isBlocked
                                ? null
                                : () => _confirmBlock(context, blockProvider),
                            icon: Icon(
                              isBlocked ? Icons.block : Icons.block_outlined,
                              size: 18,
                            ),
                            label: Text(isBlocked ? 'Diblokir' : 'Blokir'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.red,
                              side: BorderSide(color: Colors.red.withValues(alpha: 0.3)),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _showReportDialog(context, blockProvider),
                            icon: const Icon(Icons.flag_outlined, size: 18),
                            label: const Text('Laporkan'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.orange,
                              side: BorderSide(color: Colors.orange.withValues(alpha: 0.3)),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Removed unused helper widgets (_StatItem, _InfoRow)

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
