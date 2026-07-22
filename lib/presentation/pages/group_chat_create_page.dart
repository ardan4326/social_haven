import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:social_haven/core/widgets/sport_app_bar.dart';
import 'package:social_haven/data/models/user_model.dart';
import 'package:social_haven/presentation/providers/auth_provider.dart';
import 'package:social_haven/presentation/providers/friend_provider.dart';
import 'package:social_haven/presentation/providers/group_chat_provider.dart';
import 'package:social_haven/presentation/pages/group_chat_detail_page.dart';
import 'package:social_haven/presentation/widgets/sport_avatar.dart';

class GroupChatCreatePage extends StatefulWidget {
  const GroupChatCreatePage({super.key});

  @override
  State<GroupChatCreatePage> createState() => _GroupChatCreatePageState();
}

class _GroupChatCreatePageState extends State<GroupChatCreatePage> {
  final _nameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  String? _selectedSport;
  final Set<int> _selectedMemberIds = {};
  bool _isPublic = false;
  String _joinMode = 'direct';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FriendProvider>().loadFriends();
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final friends = context.watch<FriendProvider>().friends;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: const SportAppBar(
        title: Text('Buat Grup Chat'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Nama Grup',
                hintText: 'Contoh: Tim Futsal Weekend',
                prefixIcon: const Icon(Icons.group_outlined),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              validator: (v) => v == null || v.trim().isEmpty
                  ? 'Nama grup tidak boleh kosong'
                  : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedSport,
              decoration: InputDecoration(
                labelText: 'Jenis Olahraga (opsional)',
                prefixIcon: const Icon(Icons.sports_outlined),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              items: const [
                DropdownMenuItem(value: 'Futsal', child: Text('Futsal')),
                DropdownMenuItem(value: 'Badminton', child: Text('Badminton')),
                DropdownMenuItem(value: 'Jogging', child: Text('Jogging')),
                DropdownMenuItem(value: 'Basket', child: Text('Basket')),
                DropdownMenuItem(value: 'Lainnya', child: Text('Lainnya')),
              ],
              onChanged: (value) => setState(() => _selectedSport = value),
            ),
            const SizedBox(height: 24),

            // ─── Visibilitas Grup ─────────────────────
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        _isPublic ? Icons.public : Icons.lock_outline,
                        size: 20,
                        color: _isPublic ? Colors.green : colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Visibilitas Grup',
                        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildVisibilityOption(
                          context,
                          icon: Icons.lock_outline,
                          label: 'Privat',
                          isSelected: !_isPublic,
                          onTap: () => setState(() => _isPublic = false),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildVisibilityOption(
                          context,
                          icon: Icons.public,
                          label: 'Publik',
                          isSelected: _isPublic,
                          onTap: () => setState(() => _isPublic = true),
                        ),
                      ),
                    ],
                  ),
                  if (_isPublic) ...[
                    const SizedBox(height: 16),
                    Text(
                      'Cara Bergabung',
                      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: _buildJoinModeOption(
                            context,
                            icon: Icons.how_to_reg,
                            label: 'Disetujui\nAdmin',
                            isSelected: _joinMode == 'approval',
                            onTap: () => setState(() => _joinMode = 'approval'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildJoinModeOption(
                            context,
                            icon: Icons.login,
                            label: 'Langsung\nMasuk',
                            isSelected: _joinMode == 'direct',
                            onTap: () => setState(() => _joinMode = 'direct'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ─── Pilih Anggota ─────────────────────
            Text(
              'Pilih Anggota',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              _isPublic
                  ? 'Undang teman untuk menjadi anggota awal grup'
                  : 'Pilih minimal 1 teman untuk bergabung',
              style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 12),
            if (friends.isEmpty)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  'Anda belum punya teman. Undang teman terlebih dahulu.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
                ),
              )
            else
              ...friends.map((friend) => _buildFriendTile(friend, theme)),
            const SizedBox(height: 24),
            Container(
              height: 50,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [colorScheme.primary, colorScheme.primary.withValues(alpha: 0.8)],
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: ElevatedButton(
                onPressed: _selectedMemberIds.isEmpty ? null : _createGroup,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  foregroundColor: Colors.white,
                  shadowColor: Colors.transparent,
                  disabledBackgroundColor: Colors.grey.withValues(alpha: 0.3),
                  disabledForegroundColor: Colors.white70,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Buat Grup',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVisibilityOption(
    BuildContext context, {
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? colorScheme.primary.withValues(alpha: 0.1)
              : colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? colorScheme.primary : colorScheme.outlineVariant,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected ? colorScheme.primary : colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                color: isSelected ? colorScheme.primary : colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildJoinModeOption(
    BuildContext context, {
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? Colors.green.withValues(alpha: 0.1)
              : colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? Colors.green : colorScheme.outlineVariant,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.green : colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                color: isSelected ? Colors.green : colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFriendTile(UserModel friend, ThemeData theme) {
    final isSelected = _selectedMemberIds.contains(friend.id);

    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      decoration: BoxDecoration(
        color: isSelected
            ? theme.colorScheme.primary.withValues(alpha: 0.08)
            : theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected ? theme.colorScheme.primary.withValues(alpha: 0.3) : Colors.transparent,
        ),
      ),
      child: ListTile(
        onTap: () {
          setState(() {
            if (isSelected) {
              _selectedMemberIds.remove(friend.id);
            } else {
              _selectedMemberIds.add(friend.id);
            }
          });
        },
        leading: SportAvatar(photo: friend.photoUrl, name: friend.name, radius: 20),
        title: Text(friend.name, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500)),
        trailing: Checkbox(
          value: isSelected,
          onChanged: (value) {
            setState(() {
              if (value == true) {
                _selectedMemberIds.add(friend.id);
              } else {
                _selectedMemberIds.remove(friend.id);
              }
            });
          },
          activeColor: theme.colorScheme.primary,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Future<void> _createGroup() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    final user = auth.user;
    if (user == null) return;

    try {
      final provider = context.read<GroupChatProvider>();
      final group = await provider.createGroup(
        name: _nameController.text.trim(),
        sportType: _selectedSport,
        creatorId: user.id,
        creatorName: user.name,
        memberIds: _selectedMemberIds.toList(),
        isPublic: _isPublic,
        joinMode: _joinMode,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Grup berhasil dibuat!')),
        );
        Navigator.pop(context);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => GroupChatDetailPage(group: group),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal membuat grup: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }
}
