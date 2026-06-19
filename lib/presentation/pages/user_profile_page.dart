import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:social_haven/core/widgets/custom_widgets.dart';
import 'package:social_haven/data/models/user_model.dart';
import 'package:social_haven/data/repositories/user_repository_impl.dart';
import 'package:social_haven/presentation/pages/chat_detail_page.dart';
import 'package:social_haven/presentation/providers/friend_provider.dart';

class UserProfilePage extends StatefulWidget {
  final int userId;

  const UserProfilePage({super.key, required this.userId});

  @override
  State<UserProfilePage> createState() => _UserProfilePageState();
}

class _UserProfilePageState extends State<UserProfilePage> {
  final UserRepositoryImpl _userRepository = UserRepositoryImpl();
  UserModel? _user;
  int _friendCount = 0;
  int _eventCount = 0;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await _userRepository.getProfile(userId: widget.userId);
      if (!mounted) return;
      setState(() {
        _user = UserModel.fromEntity(result);
        _friendCount = result.friendCount ?? 0;
        _eventCount = result.eventCount ?? 0;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _sendFriendRequest() async {
    final friendProvider = context.read<FriendProvider>();
    try {
      await friendProvider.sendFriendRequest(widget.userId);
      if (!mounted) return;
      await _loadProfile();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Permintaan pertemanan terkirim!')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString()), backgroundColor: Theme.of(context).colorScheme.error));
    }
  }

  Future<void> _openWhatsApp(String? whatsapp) async {
    if (whatsapp == null || whatsapp.isEmpty) return;
    final cleaned = whatsapp.replaceAll(RegExp(r'[\s\-]'), '');
    final number = cleaned.startsWith('62') ? cleaned : '62${cleaned.substring(1)}';
    final uri = Uri.parse('https://wa.me/$number');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _openChat(UserModel user) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => ChatDetailPage(otherUser: user)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final friendProvider = context.watch<FriendProvider>();
    final isFriend = friendProvider.friends.any((f) => f.id == widget.userId);
    final user = _user;

    return Scaffold(
      appBar: AppBar(title: Text(user?.name ?? 'Profil'), centerTitle: true),
      body: _isLoading && user == null
          ? const Center(child: CircularProgressIndicator())
          : user == null
              ? Center(child: Text(_errorMessage ?? 'Gagal memuat profil'))
              : Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 900),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Column(children: [
                        SportAvatar(photo: user.photoUrl, name: user.name, radius: 48, showBorder: true),
                        const SizedBox(height: 12),
                        Text(user.name, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text('@${user.username}', style: theme.textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant)),
                        if (user.city != null) ...[
                          const SizedBox(height: 4),
                          Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.location_on_outlined, size: 14, color: colorScheme.onSurfaceVariant), const SizedBox(width: 4), Text(user.city!, style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant))]),
                        ],
                        const SizedBox(height: 12),

                        Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                          _StatItem(value: '$_friendCount', label: 'Teman'),
                          Container(height: 32, width: 1, color: colorScheme.outlineVariant),
                          _StatItem(value: '$_eventCount', label: 'Event'),
                        ]),

                        const SizedBox(height: 20),

                        Container(width: double.infinity, padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: colorScheme.surface, borderRadius: BorderRadius.circular(12)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          if (user.gender != null) ...[ _InfoRow(label: 'Jenis Kelamin', value: user.gender!), const SizedBox(height: 12) ],
                          if (user.favoriteSport != null) ...[ _InfoRow(label: 'Olahraga Favorit', value: user.favoriteSport!), const SizedBox(height: 12) ],
                          if (user.whatsapp != null && user.whatsapp!.isNotEmpty) ...[ _InfoRow(label: 'WhatsApp', value: user.whatsapp!), const SizedBox(height: 12) ],
                        ])),

                        const SizedBox(height: 16),
                        if (user.whatsapp != null && user.whatsapp!.isNotEmpty) Padding(padding: const EdgeInsets.only(bottom: 12), child: ElevatedButton(onPressed: () => _openWhatsApp(user.whatsapp), child: const Text('Hubungi WhatsApp'))),

                        const SizedBox(height: 8),
                        isFriend
                            ? ElevatedButton(onPressed: () => _openChat(user), child: const Text('Chat'))
                            : ElevatedButton(onPressed: _sendFriendRequest, child: const Text('Tambah Teman')),

                        const SizedBox(height: 24),
                      ]),
                    ),
                  ),
                ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String value;
  final String label;

  const _StatItem({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(children: [Text(value, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)), const SizedBox(height: 4), Text(label, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant))]);
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(children: [Expanded(flex: 2, child: Text(label, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant))), Expanded(flex: 3, child: Text(value, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500))) ]);
  }
}
