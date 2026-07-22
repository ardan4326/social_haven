import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:social_haven/core/widgets/sport_app_bar.dart';
import 'package:social_haven/data/models/group_chat_model.dart';
import 'package:social_haven/presentation/providers/group_chat_provider.dart';

class JoinRequestPage extends StatefulWidget {
  final GroupChatModel group;

  const JoinRequestPage({super.key, required this.group});

  @override
  State<JoinRequestPage> createState() => _JoinRequestPageState();
}

class _JoinRequestPageState extends State<JoinRequestPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<GroupChatProvider>().loadJoinRequests(widget.group.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: SportAppBar(
        title: const Text('Permintaan Gabung'),
      ),
      body: Consumer<GroupChatProvider>(
        builder: (context, provider, _) {
          final requests = provider.joinRequests;

          if (provider.isLoading && requests.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (requests.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.inbox_outlined, size: 56, color: colorScheme.onSurfaceVariant.withValues(alpha: 0.3)),
                  const SizedBox(height: 12),
                  Text(
                    'Belum ada permintaan',
                    style: theme.textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: requests.length,
            itemBuilder: (context, index) {
              final request = requests[index];
              return _RequestTile(
                userName: request['user_name'] ?? 'Unknown',
                onApprove: () async {
                  await provider.approveJoinRequest(
                    widget.group.id,
                    request['user_id'],
                  );
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('${request['user_name']} disetujui')),
                    );
                  }
                },
                onReject: () async {
                  await provider.rejectJoinRequest(
                    widget.group.id,
                    request['user_id'],
                  );
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('${request['user_name']} ditolak')),
                    );
                  }
                },
              );
            },
          );
        },
      ),
    );
  }
}

class _RequestTile extends StatelessWidget {
  final String userName;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  const _RequestTile({
    required this.userName,
    required this.onApprove,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: colorScheme.primaryContainer,
            child: Text(
              userName.isNotEmpty ? userName[0].toUpperCase() : '?',
              style: TextStyle(
                color: colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  userName,
                  style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  'Ingin bergabung ke grup',
                  style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onReject,
            icon: const Icon(Icons.close, color: Colors.red),
            tooltip: 'Tolak',
          ),
          IconButton(
            onPressed: onApprove,
            icon: const Icon(Icons.check_circle, color: Colors.green),
            tooltip: 'Setujui',
          ),
        ],
      ),
    );
  }
}
