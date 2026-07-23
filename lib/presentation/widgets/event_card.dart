import 'package:flutter/material.dart';
import 'package:social_haven/core/utils/helpers.dart';
import 'package:social_haven/core/utils/image_helper.dart';
import 'package:social_haven/data/models/event_model.dart';

class SportEventCard extends StatelessWidget {
  final EventModel event;
  final VoidCallback onDetail;
  final List<Color>? gradientColors;
  final bool isBookmarked;
  final VoidCallback? onBookmarkToggle;

  const SportEventCard({
    super.key,
    required this.event,
    required this.onDetail,
    this.gradientColors,
    this.isBookmarked = false,
    this.onBookmarkToggle,
  });

  Color _resolveColor(Color fallback) {
    if (gradientColors != null && gradientColors!.isNotEmpty) {
      return gradientColors!.first;
    }
    return fallback;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final theme = Theme.of(context);
        final colorScheme = theme.colorScheme;
        final accent = _resolveColor(colorScheme.primary);
        final hasImage = event.imageUrl != null && event.imageUrl!.isNotEmpty;
        final availableH = constraints.maxHeight > 0
            ? constraints.maxHeight
            : 320.0;
        final imageH = (availableH * 0.30).clamp(80.0, 120.0);

        return SizedBox(
          height: availableH,
          child: Card(
            clipBehavior: Clip.antiAlias,
            elevation: 2,
            shadowColor: gradientColors?.first.withValues(alpha: 0.35) ??
                colorScheme.shadow.withValues(alpha: 0.3),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: InkWell(
              onTap: onDetail,
              child: Container(
                decoration: gradientColors != null
                    ? BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            gradientColors!.first.withValues(alpha: 0.07),
                            gradientColors!.last.withValues(alpha: 0.03),
                          ],
                        ),
                      )
                    : null,
                child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.max,
                children: [
                  SizedBox(
                    height: imageH,
                    width: double.infinity,
                    child: Stack(
                      children: [
                        ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(16),
                          ),
                          child: hasImage
                              ? AppImage(
                                  url: event.imageUrl!,
                                  height: imageH,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                  placeholder: Container(
                                    height: imageH,
                                    color: colorScheme.surfaceContainerHighest,
                                  ),
                                  errorBuilder: (_) =>
                                      _eventImagePlaceholderSized(
                                    theme,
                                    imageH,
                                    gradientColors,
                                  ),
                                )
                              : _eventImagePlaceholderSized(
                                  theme, imageH, gradientColors),
                        ),
                        Positioned.fill(
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.transparent,
                                  Colors.black.withValues(alpha: 0.45),
                                ],
                              ),
                            ),
                          ),
                        ),

                        if (event.sportType != null &&
                            event.sportType!.isNotEmpty)
                          Positioned(
                            top: 12,
                            left: 12,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: gradientColors != null
                                    ? gradientColors!.first.withValues(alpha: 0.85)
                                    : colorScheme.primaryContainer,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.15),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.sports_rounded,
                                    size: 14,
                                    color: Colors.white,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    event.sportType!,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                        if (event.participantCount != null ||
                            event.maxParticipants != null)
                          Positioned(
                            top: 12,
                            right: 12,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: (event.maxParticipants != null &&
                                        event.participantCount != null &&
                                        event.participantCount! >=
                                            event.maxParticipants!)
                                    ? colorScheme.errorContainer
                                    : Colors.black.withValues(alpha: 0.5),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.people,
                                    size: 12,
                                    color: (event.maxParticipants != null &&
                                            event.participantCount != null &&
                                            event.participantCount! >=
                                                event.maxParticipants!)
                                        ? colorScheme.onErrorContainer
                                        : Colors.white,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${event.participantCount ?? 0}/${event.maxParticipants ?? '-'}',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: (event.maxParticipants != null &&
                                              event.participantCount != null &&
                                              event.participantCount! >=
                                                  event.maxParticipants!)
                                          ? colorScheme.onErrorContainer
                                          : Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                        Positioned(
                          top: 48,
                          right: 12,
                          child: GestureDetector(
                            onTap: onBookmarkToggle,
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: isBookmarked
                                    ? const Color(0xFFFFC107).withValues(alpha: 0.9)
                                    : Colors.black.withValues(alpha: 0.5),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                                size: 16,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),

                        Positioned(
                          bottom: 12,
                          left: 12,
                          right: 12,
                          child: Text(
                            event.title,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              shadows: [
                                Shadow(
                                  color: Colors.black.withValues(alpha: 0.5),
                                  blurRadius: 4,
                                ),
                              ],
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),

                  Expanded(
                    child: SingleChildScrollView(
                      physics: const NeverScrollableScrollPhysics(),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (event.location != null &&
                                event.location!.isNotEmpty) ...[
                              Row(
                                children: [
                                  Icon(
                                    Icons.location_on_outlined,
                                    size: 14,
                                    color: accent,
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      event.location!,
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                            ],

                            Row(
                              children: [
                                if (event.eventDate != null) ...[
                                  Icon(
                                    Icons.calendar_today_outlined,
                                    size: 14,
                                    color: accent,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    Helpers.formatDate(event.eventDate!),
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                ],
                                if (event.eventTime != null) ...[
                                  Icon(
                                    Icons.access_time_rounded,
                                    size: 14,
                                    color: accent,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    event.eventTime!,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: SizedBox(
                      width: double.infinity,
                      height: 38,
                      child: OutlinedButton(
                        onPressed: onDetail,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: accent,
                          side: BorderSide(color: accent),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('Detail Event'),
                            const SizedBox(width: 4),
                            Icon(Icons.arrow_forward_ios, size: 14, color: accent),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      },
    );
  }
}

Widget _eventImagePlaceholderSized(
  ThemeData theme,
  double height, [
  List<Color>? gradientColors,
]) {
  final colorScheme = theme.colorScheme;
  final colors = gradientColors ?? [
    colorScheme.primaryContainer,
    colorScheme.secondaryContainer,
  ];
  return Container(
    height: height,
    width: double.infinity,
    decoration: BoxDecoration(
      gradient: LinearGradient(
        colors: colors,
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    child: Center(
      child: Icon(
        Icons.sports_rounded,
        size: 48,
        color: gradientColors != null
            ? Colors.white.withValues(alpha: 0.4)
            : colorScheme.primary.withValues(alpha: 0.4),
      ),
    ),
  );
}


