import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:social_haven/core/widgets/sport_app_bar.dart';
import 'package:social_haven/data/models/group_chat_model.dart';
import 'package:social_haven/presentation/providers/auth_provider.dart';
import 'package:social_haven/presentation/providers/group_chat_provider.dart';
import 'package:social_haven/presentation/pages/group_chat_detail_page.dart';

class CommunityPage extends StatefulWidget {
  const CommunityPage({super.key});

  @override
  State<CommunityPage> createState() => _CommunityPageState();
}

class _CommunityPageState extends State<CommunityPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<GroupChatProvider>().loadPublicGroups();
    });
  }

  void _showJoinDialog(GroupChatModel group) {
    final provider = context.read<GroupChatProvider>();
    final auth = context.read<AuthProvider>();
    if (auth.user == null) return;

    final userId = auth.user!.id;
    final userName = auth.user!.name;
    final isMember = group.memberIds.contains(userId);

    if (isMember) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => GroupChatDetailPage(group: group),
        ),
      );
      return;
    }

    if (group.joinMode == 'direct') {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text('Gabung ${group.name}?'),
          content: const Text('Anda akan langsung masuk ke grup ini.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
            TextButton(
              onPressed: () async {
                Navigator.pop(ctx);
                await provider.joinGroupDirectly(group.id, userId);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Berhasil bergabung ke ${group.name}!')),
                  );
                }
              },
              child: const Text('Gabung'),
            ),
          ],
        ),
      );
    } else {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text('Gabung ${group.name}?'),
          content: const Text('Permintaan akan dikirim ke admin grup untuk disetujui.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
            TextButton(
              onPressed: () async {
                Navigator.pop(ctx);
                await provider.requestJoinGroup(group.id, userId, userName);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Permintaan terkirim ke ${group.creatorName}')),
                  );
                }
              },
              child: const Text('Minta Gabung'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: const SportAppBar(
        title: Text('Komunitas Publik'),
      ),
      body: Consumer<GroupChatProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.publicGroups.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.errorMessage != null && provider.publicGroups.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline, size: 56, color: Color(0xFF1976D2)),
                  const SizedBox(height: 16),
                  Text(
                    provider.errorMessage!,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => provider.loadPublicGroups(),
                    style: FilledButton.styleFrom(backgroundColor: const Color(0xFF1976D2)),
                    child: const Text('Coba lagi'),
                  ),
                ],
              ),
            );
          }

          if (provider.publicGroups.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.public_off, size: 64, color: colorScheme.onSurfaceVariant.withValues(alpha: 0.4)),
                  const SizedBox(height: 16),
                  Text(
                    'Belum ada grup publik',
                    style: theme.textTheme.bodyLarge?.copyWith(color: colorScheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Grup publik akan muncul di sini',
                    style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            itemCount: provider.publicGroups.length,
            itemBuilder: (context, index) {
              final group = provider.publicGroups[index];
              return _PublicGroupTile(
                group: group,
                onTap: () => _showJoinDialog(group),
              );
            },
          );
        },
      ),
    );
  }
}

class _PublicGroupTile extends StatelessWidget {
  final GroupChatModel group;
  final VoidCallback onTap;

  const _PublicGroupTile({required this.group, required this.onTap});

  Color _sportColor(String? sport) {
    switch (sport?.toLowerCase()) {
      case 'futsal': return const Color(0xFF2196F3);
      case 'badminton': return const Color(0xFF9C27B0);
      case 'jogging': return const Color(0xFF4CAF50);
      case 'basket': return const Color(0xFFFF9800);
      default: return const Color(0xFF1565C0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final color = _sportColor(group.sportType);
    final auth = context.watch<AuthProvider>();
    final isMember = group.memberIds.contains(auth.user?.id);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [color, color.withValues(alpha: 0.7)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.group_rounded, color: Colors.white, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      group.name,
                      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.person_outline, size: 14, color: colorScheme.onSurfaceVariant),
                        const SizedBox(width: 4),
                        Text(
                          group.creatorName,
                          style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                        ),
                        const SizedBox(width: 12),
                        Icon(Icons.people_outline, size: 14, color: colorScheme.onSurfaceVariant),
                        const SizedBox(width: 4),
                        Text(
                          '${group.memberCount} anggota',
                          style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            group.sportType ?? 'Umum',
                            style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w500),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: group.joinMode == 'direct'
                                ? Colors.green.withValues(alpha: 0.1)
                                : Colors.orange.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            group.joinMode == 'direct' ? 'Langsung Masuk' : 'Perlu Persetujuan',
                            style: TextStyle(
                              fontSize: 11,
                              color: group.joinMode == 'direct' ? Colors.green : Colors.orange,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: isMember ? colorScheme.primary.withValues(alpha: 0.1) : colorScheme.primary,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  isMember ? 'Masuk' : 'Gabung',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isMember ? colorScheme.primary : Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
