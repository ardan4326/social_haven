import 'package:flutter/material.dart';
import 'package:social_haven/core/utils/helpers.dart';
import 'package:social_haven/data/models/partner_post_model.dart';
import 'package:social_haven/presentation/widgets/sport_avatar.dart';

class PartnerUserCard extends StatelessWidget {
  final PartnerPostModel post;
  final VoidCallback onViewProfile;
  final VoidCallback onAddFriend;

  const PartnerUserCard({
    super.key,
    required this.post,
    required this.onViewProfile,
    required this.onAddFriend,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sportIcon = post.sportType != null
        ? Helpers.getSportIcon(post.sportType!)
        : 'sports';

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: theme.colorScheme.outlineVariant, width: 1),
      ),
      child: InkWell(
        onTap: onViewProfile,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              SportAvatar(
                photo: post.userPhoto,
                name: post.userName ?? '?',
                radius: 28,
                showBorder: false,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      post.userName ?? 'Tidak dikenal',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    if (post.userCity != null && post.userCity!.isNotEmpty)
                      Row(
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            size: 14,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            post.userCity!,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          _getIconData(sportIcon),
                          size: 16,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          post.sportType ?? 'Olahraga',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FilledButton.tonal(
                    onPressed: onViewProfile,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text(
                      'Lihat Profil',
                      style: TextStyle(fontSize: 11),
                    ),
                  ),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: onAddFriend,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text(
                      'Tambah Teman',
                      style: TextStyle(fontSize: 11),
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

  IconData _getIconData(String iconName) {
    switch (iconName) {
      case 'sports_soccer':
        return Icons.sports_soccer;
      case 'sports_basketball':
        return Icons.sports_basketball;
      case 'sports_tennis':
        return Icons.sports_tennis;
      case 'sports_volleyball':
        return Icons.sports_volleyball;
      case 'sports_mma':
        return Icons.sports_mma;
      case 'sports_martial_arts':
        return Icons.sports_martial_arts;
      case 'fitness_center':
        return Icons.fitness_center;
      case 'directions_bike':
        return Icons.directions_bike;
      case 'pool':
        return Icons.pool;
      case 'golf_course':
        return Icons.golf_course;
      case 'self_improvement':
        return Icons.self_improvement;
      case 'terrain':
        return Icons.terrain;
      case 'skateboarding':
        return Icons.skateboarding;
      case 'hiking':
        return Icons.hiking;
      case 'running':
        return Icons.directions_run;
      default:
        return Icons.sports;
    }
  }
}
