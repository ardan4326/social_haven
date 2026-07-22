import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';

import 'package:social_haven/core/themes/app_theme.dart';
import 'package:social_haven/core/utils/helpers.dart';
import 'package:social_haven/core/utils/image_helper.dart';
import 'package:social_haven/core/widgets/custom_widgets.dart';
import 'package:social_haven/core/widgets/sport_pattern_painter.dart';
import 'package:social_haven/core/services/event_reminder_service.dart';
import 'package:social_haven/data/models/event_model.dart';
import 'package:social_haven/presentation/providers/auth_provider.dart';
import 'package:social_haven/presentation/providers/event_provider.dart';

class EventDetailPage extends StatefulWidget {
  final int eventId;

  const EventDetailPage({super.key, required this.eventId});

  @override
  State<EventDetailPage> createState() => _EventDetailPageState();
}

class _EventDetailPageState extends State<EventDetailPage> {
  String? _pendingLoadError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final ep = context.read<EventProvider>();
      try {
        await ep.loadEventDetail(widget.eventId);
        if (!mounted) return;
        final auth = context.read<AuthProvider>();
        final event = ep.currentEvent;
        if (event != null) {
          ep.loadAcceptedParticipants(widget.eventId);
        }
        if (event != null && auth.user?.id == event.creatorId) {
                  try {
                    setState(() => _pendingLoadError = null);
                    await ep.loadPendingParticipants(widget.eventId);
                  } catch (e) {
                    debugPrint('loadPendingParticipants error: $e');
                    if (!mounted) return;
                    setState(() => _pendingLoadError =
                        'Gagal memuat permintaan. Ketuk "Muat Ulang" untuk mencoba lagi.');
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Gagal memuat permintaan. Coba muat ulang.'),
                        backgroundColor: Theme.of(context).colorScheme.error,
                      ),
                    );
                  }
        }
        if (event != null && auth.user != null && auth.user?.id != event.creatorId) {
          ep.checkRegistrationStatus(widget.eventId, auth.user!.id);
        }
      } catch (e) {
        debugPrint('EventDetailPage initState error: $e');
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memuat detail event: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    });
  }

  void _showRegisterDialog() {
    final nameController = TextEditingController();
    final whatsappController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Daftar Event'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Permintaan akan dikirim ke penyelenggara untuk disetujui.',
                  style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                        color: Theme.of(ctx).colorScheme.onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Nama Lengkap',
                    prefixIcon: Icon(Icons.person_outlined),
                  ),
                  validator: (v) => v == null || v.trim().isEmpty
                      ? 'Nama tidak boleh kosong'
                      : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: whatsappController,
                  decoration: const InputDecoration(
                    labelText: 'Nomor WhatsApp',
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                  keyboardType: TextInputType.phone,
                  validator: (v) => v == null || v.trim().isEmpty
                      ? 'Nomor WhatsApp tidak boleh kosong'
                      : null,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                final eventProvider = context.read<EventProvider>();
                final auth = context.read<AuthProvider>();
                try {
                  await eventProvider.registerForEvent(
                    widget.eventId,
                    nameController.text.trim(),
                    whatsappController.text.trim(),
                  );
                  if (!ctx.mounted) return;
                  Navigator.pop(ctx);
                  await eventProvider.loadEventDetail(widget.eventId);
                  if (!mounted) return;
                  final event = eventProvider.currentEvent;
                  if (event != null && auth.user?.id == event.creatorId) {
                    try {
                      await eventProvider.loadPendingParticipants(
                        widget.eventId,
                      );
                    } catch (_) {}
                  }
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Permintaan berhasil dikirim! Menunggu persetujuan penyelenggara.',
                      ),
                    ),
                  );
                } catch (e) {
                  if (!ctx.mounted) return;
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    SnackBar(
                      content: Text(e.toString()),
                      backgroundColor: Theme.of(ctx).colorScheme.error,
                    ),
                  );
                }
              },
              child: const Text('Kirim Permintaan'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _openMap(EventModel event) async {
    if (event.location != null && event.location!.trim().isNotEmpty) {
      final loc = event.location!.trim();
      if (loc.startsWith('http://') || loc.startsWith('https://')) {
        final uri = Uri.parse(loc);
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        }
        return;
      }
    }
    if (event.latitude != null && event.longitude != null) {
      final url =
          'https://www.google.com/maps/search/?api=1&query=${event.latitude},${event.longitude}';
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } else if (event.location != null) {
      final url =
          'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(event.location!)}';
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final eventProvider = context.watch<EventProvider>();
    final authProvider = context.watch<AuthProvider>();

    final event = eventProvider.currentEvent;
    final participants = eventProvider.participants;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: eventProvider.isLoading && event == null
          ? const Center(child: CircularProgressIndicator())
          : event == null
              ? ErrorStateWidget(
                  message: eventProvider.errorMessage ??
                      'Gagal memuat detail event',
                  onRetry: () =>
                      eventProvider.loadEventDetail(widget.eventId),
                )
              : CustomScrollView(
                  slivers: [
                    _buildSliverAppBar(
                        theme, colorScheme, event, authProvider),
                    SliverToBoxAdapter(
                      child: _buildContent(
                        theme,
                        colorScheme,
                        event,
                        participants,
                        authProvider,
                        eventProvider,
                      ),
                    ),
                  ],
                ),
      bottomNavigationBar: event != null
          ? _buildBottomBar(theme, colorScheme, event, authProvider)
          : null,
    );
  }

  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Event'),
        content: const Text(
          'Apakah Anda yakin ingin menghapus event ini? Tindakan ini tidak dapat dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              final eventProvider = context.read<EventProvider>();
              try {
                await eventProvider.deleteEvent(widget.eventId);
                if (!mounted) return;
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Event berhasil dihapus')),
                );
              } catch (e) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(e.toString()),
                    backgroundColor: Theme.of(context).colorScheme.error,
                  ),
                );
              }
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  void _navigateToEdit(EventModel event) {
    final eventProvider = context.read<EventProvider>();
    Navigator.pushNamed(
      context,
      '/event-edit',
      arguments: {
        'event_id': event.id,
        'initial_data': {
          'title': event.title,
          'sportType': event.sportType,
          'location': event.location,
          'eventDate': event.eventDate,
          'eventTime': event.eventTime,
          'description': event.description,
          'maxParticipants': event.maxParticipants,
          'bookingPrice': event.bookingPrice,
          'latitude': event.latitude,
          'longitude': event.longitude,
        },
      },
    ).then((updated) {
      if (updated == true) {
        eventProvider.loadEventDetail(widget.eventId);
      }
    });
  }

  void _shareEvent(EventModel event) {
    final text = StringBuffer();
    text.writeln('🏀 ${event.title}');
    if (event.sportType != null) text.writeln('Sport: ${event.sportType}');
    if (event.eventDate != null) text.writeln('Tanggal: ${Helpers.formatDate(event.eventDate!)}');
    if (event.eventTime != null) text.writeln('Jam: ${Helpers.formatTime(event.eventTime!)}');
    if (event.location != null) text.writeln('Lokasi: ${event.location}');
    text.writeln('');
    text.writeln('Yuk gabung di CariSobat!');

    Share.share(text.toString(), subject: event.title);
  }

  void _scheduleReminder(EventModel event) async {
    if (event.eventDate == null || event.eventTime == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data waktu event tidak lengkap')),
      );
      return;
    }

    try {
      final dateParts = event.eventDate!.split('-');
      final timeParts = event.eventTime!.split(':');
      final eventDateTime = DateTime(
        int.parse(dateParts[0]),
        int.parse(dateParts[1]),
        int.parse(dateParts[2]),
        int.parse(timeParts[0]),
        int.parse(timeParts[1]),
      );

      if (eventDateTime.isBefore(DateTime.now())) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Event sudah lewat, tidak bisa mengatur pengingat')),
        );
        return;
      }

      final reminderService = EventReminderService();
      await reminderService.initialize();
      await reminderService.scheduleEventReminder(
        eventId: event.id,
        eventTitle: event.title,
        eventDateTime: eventDateTime,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pengingat diatur 1 jam sebelum event dimulai'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengatur pengingat: $e'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  Widget _buildSliverAppBar(
    ThemeData theme,
    ColorScheme colorScheme,
    EventModel event,
    AuthProvider authProvider,
  ) {
    final isCreator = authProvider.user?.id == event.creatorId;

    return SliverAppBar(
      expandedHeight: 220,
      pinned: true,
      actions: [
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert),
                onSelected: (value) {
                  if (value == 'edit') {
                    _navigateToEdit(event);
                  } else if (value == 'delete') {
                    _confirmDelete();
                  } else if (value == 'share') {
                    _shareEvent(event);
                  } else if (value == 'reminder') {
                    _scheduleReminder(event);
                  }
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(
                    value: 'share',
                    child: ListTile(
                      leading: Icon(Icons.share_outlined),
                      title: Text('Bagikan'),
                      contentPadding: EdgeInsets.zero,
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'reminder',
                    child: ListTile(
                      leading: Icon(Icons.alarm_outlined),
                      title: Text('Atur Pengingat'),
                      contentPadding: EdgeInsets.zero,
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                  if (isCreator) ...[
                    const PopupMenuItem(
                      value: 'edit',
                      child: ListTile(
                        leading: Icon(Icons.edit_outlined),
                        title: Text('Edit'),
                        contentPadding: EdgeInsets.zero,
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: ListTile(
                        leading: Icon(Icons.delete_outlined, color: colorScheme.error),
                        title:
                            Text('Hapus', style: TextStyle(color: colorScheme.error)),
                        contentPadding: EdgeInsets.zero,
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                  ],
                ],
              ),
            ],
      title: Text(
        event.title,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            if (event.imageUrl != null)
              AppImage(
                url: event.imageUrl!,
                fit: BoxFit.cover,
                placeholder: _imagePlaceholder(colorScheme),
                errorBuilder: (_) => _imagePlaceholder(colorScheme),
              )
            else
              _imagePlaceholder(colorScheme),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.6),
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: 16,
              left: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (event.sportType != null && event.sportType!.isNotEmpty)
                    CustomChip(label: event.sportType!, selected: true),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _imagePlaceholder(ColorScheme colorScheme) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            colorScheme.primary.withValues(alpha: 0.6),
            colorScheme.secondary.withValues(alpha: 0.4),
          ],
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
        child: Center(
          child: Icon(
            Icons.sports_rounded,
            size: 64,
            color: Colors.white.withValues(alpha: 0.4),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(
    ThemeData theme,
    ColorScheme colorScheme,
    EventModel event,
    List<dynamic> participants,
    AuthProvider authProvider,
    EventProvider eventProvider,
  ) {
    final isCreator = authProvider.user?.id == event.creatorId;
    final isFull = event.maxParticipants != null &&
        event.participantCount != null &&
        event.participantCount! >= event.maxParticipants!;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: colorScheme.shadow.withValues(alpha: 0.05),
                  blurRadius: 20,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Text(
              event.title,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (event.creatorName != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: colorScheme.shadow.withValues(alpha: 0.05),
                    blurRadius: 20,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  SportAvatar(
                    imageUrl: event.creatorPhoto,
                    name: event.creatorName!,
                    radius: 22,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Diselenggarakan oleh',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        Text(
                          event.creatorName!,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

          const SizedBox(height: 20),

          Row(
            children: [
              Expanded(
                child: _InfoCard(
                  icon: Icons.calendar_today_outlined,
                  title: 'Tanggal',
                  value: event.eventDate != null
                      ? Helpers.formatDate(event.eventDate!)
                      : '-',
                  color: colorScheme.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _InfoCard(
                  icon: Icons.access_time_outlined,
                  title: 'Jam',
                  value: event.eventTime != null
                      ? Helpers.formatTime(event.eventTime!)
                      : '-',
                  color: colorScheme.tertiary,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          _InfoCard(
            icon: Icons.location_on_outlined,
            title: 'Lokasi',
            value: event.location ?? '-',
            color: colorScheme.secondary,
            onTap: () => _openMap(event),
            isLink: true,
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: _InfoCard(
                  icon: Icons.people_outlined,
                  title: 'Peserta',
                  value:
                      '${event.participantCount ?? 0} / ${event.maxParticipants ?? '-'}',
                  color: isFull ? colorScheme.error : colorScheme.primary,
                ),
              ),
              if (event.bookingPrice != null && event.bookingPrice! > 0)
                Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: Expanded(
                    child: _InfoCard(
                      icon: Icons.monetization_on_outlined,
                      title: 'Harga',
                      value: Helpers.formatCurrency(event.bookingPrice),
                      color: colorScheme.tertiary,
                    ),
                  ),
                ),
            ],
          ),

          if (event.maxParticipants != null) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: (event.participantCount ?? 0) /
                          event.maxParticipants!,
                      backgroundColor:
                          colorScheme.surfaceContainerHighest,
                      color: isFull ? colorScheme.error : colorScheme.primary,
                      minHeight: 8,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '${((event.participantCount ?? 0) / event.maxParticipants! * 100).round()}%',
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],

          if (event.description != null &&
              event.description!.isNotEmpty) ...[
            const SizedBox(height: 24),
            Text(
              'Deskripsi',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: colorScheme.shadow.withValues(alpha: 0.05),
                    blurRadius: 20,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Text(
                event.description!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  height: 1.5,
                ),
              ),
            ),
          ],

          const SizedBox(height: 24),

          // Accepted participants section
          _buildAcceptedParticipantsSection(theme, colorScheme, eventProvider),

          const SizedBox(height: 24),

          // Pending Requests section for creator
          if (isCreator) _buildPendingRequestsSection(theme, colorScheme, eventProvider),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildPendingRequestsSection(
    ThemeData theme,
    ColorScheme colorScheme,
    EventProvider eventProvider,
  ) {
    final pending = eventProvider.pendingParticipants;
    final isLoadingPending = eventProvider.isLoading;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Permintaan Bergabung',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 8),
            if (pending.isNotEmpty)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: colorScheme.tertiary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${pending.length}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            const Spacer(),
            TextButton.icon(
              onPressed: isLoadingPending
                  ? null
                  : () async {
                      setState(() => _pendingLoadError = null);
                      try {
                        await eventProvider.loadPendingParticipants(
                            widget.eventId);
                      } catch (e) {
                        debugPrint('reload pending participants error: $e');
                        setState(() => _pendingLoadError =
                            'Gagal memuat permintaan. Ketuk "Muat Ulang" untuk mencoba lagi.');
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content:
                                Text('Gagal memuat permintaan. Coba muat ulang.'),
                            backgroundColor: colorScheme.error,
                          ),
                        );
                      }
                    },
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('Muat Ulang'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (_pendingLoadError != null)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: colorScheme.errorContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'Gagal memuat permintaan. Ketuk "Muat Ulang" untuk mencoba lagi.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onErrorContainer,
              ),
            ),
          )
        else if (isLoadingPending && pending.isEmpty)
          const Center(child: Padding(
            padding: EdgeInsets.all(16),
            child: CircularProgressIndicator(),
          ))
        else if (pending.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'Belum ada permintaan bergabung.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          )
        else
          ...pending.map((p) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: colorScheme.tertiary.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    SportAvatar(
                      imageUrl: p.userPhoto,
                      name: p.name,
                      radius: 22,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.name,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (p.whatsapp != null)
                            Text(
                              p.whatsapp!,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () async {
                        try {
                          await eventProvider.approveJoinRequest(
                              widget.eventId, p.id);
                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('${p.name} disetujui!'),
                            ),
                          );
                        } catch (e) {
                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(e.toString()),
                              backgroundColor: colorScheme.error,
                            ),
                          );
                        }
                      },
                      icon: Icon(Icons.check_circle_outline,
                          color: colorScheme.primary),
                      tooltip: 'Setujui',
                    ),
                    IconButton(
                      onPressed: () async {
                        try {
                          await eventProvider.rejectJoinRequest(
                              widget.eventId, p.id);
                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('${p.name} ditolak.'),
                            ),
                          );
                        } catch (e) {
                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(e.toString()),
                              backgroundColor: colorScheme.error,
                            ),
                          );
                        }
                      },
                      icon: Icon(Icons.cancel_outlined,
                          color: colorScheme.error),
                      tooltip: 'Tolak',
                    ),
                  ],
                ),
              )),
      ],
    );
  }

  Widget _buildAcceptedParticipantsSection(
    ThemeData theme,
    ColorScheme colorScheme,
    EventProvider eventProvider,
  ) {
    final accepted = eventProvider.acceptedParticipants;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Peserta',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 8),
            if (accepted.isNotEmpty)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: colorScheme.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${accepted.length}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (accepted.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'Belum ada peserta yang bergabung.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          )
        else
          ...accepted.map((p) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: colorScheme.shadow.withValues(alpha: 0.04),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    SportAvatar(
                      imageUrl: p.userPhoto,
                      name: p.name,
                      radius: 22,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.name,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (p.whatsapp != null && p.whatsapp!.isNotEmpty)
                            Text(
                              p.whatsapp!,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (p.whatsapp != null && p.whatsapp!.isNotEmpty)
                      IconButton(
                        onPressed: () async {
                          final uri = Uri.parse(
                              'https://wa.me/${p.whatsapp!.replaceAll(RegExp(r'[^0-9]'), '')}');
                          if (await canLaunchUrl(uri)) {
                            await launchUrl(uri,
                                mode: LaunchMode.externalApplication);
                          }
                        },
                        icon: const Icon(Icons.chat_outlined,
                            color: Color(0xFF25D366)),
                        tooltip: 'WhatsApp',
                      ),
                  ],
                ),
              )),
      ],
    );
  }

  Widget? _buildBottomBar(
    ThemeData theme,
    ColorScheme colorScheme,
    EventModel event,
    AuthProvider authProvider,
  ) {
    final isCreator = authProvider.user?.id == event.creatorId;
    final isFull = event.maxParticipants != null &&
        (event.participantCount ?? 0) >= event.maxParticipants!;
    final isRegistered = context.watch<EventProvider>().isRegistered;

    if (isCreator) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: event.status == 'closed'
                  ? null
                  : () async {
                      final eventProvider = context.read<EventProvider>();
                      try {
                        await eventProvider.closeEvent(widget.eventId);
                        await eventProvider.loadEventDetail(widget.eventId);
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content:
                                Text('Pendaftaran event berhasil ditutup'),
                          ),
                        );
                      } catch (e) {
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(e.toString()),
                            backgroundColor: colorScheme.error,
                          ),
                        );
                      }
                    },
              icon: Icon(
                  event.status == 'closed'
                      ? Icons.lock_outlined
                      : Icons.lock_open_outlined,
                  size: 20),
              label: Text(
                event.status == 'closed'
                    ? 'Pendaftaran Ditutup'
                    : 'Tutup Pendaftaran',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: colorScheme.error,
                foregroundColor: colorScheme.onError,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 0,
              ),
            ),
          ),
        ),
      );
    }

    if (isRegistered) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: null,
              icon: const Icon(Icons.check_circle_outline, size: 20),
              label: const Text(
                'Anda sudah mendaftar',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: colorScheme.primary.withValues(alpha: 0.12),
                foregroundColor: colorScheme.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 0,
              ),
            ),
          ),
        ),
      );
    }

    if (event.status == 'closed' || isFull) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: null,
              icon: Icon(
                isFull ? Icons.group_off_outlined : Icons.lock_outlined,
                size: 20,
              ),
              label: Text(
                isFull ? 'Peserta Penuh' : 'Pendaftaran Ditutup',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: colorScheme.surfaceContainerHighest,
                foregroundColor: colorScheme.onSurfaceVariant,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 0,
              ),
            ),
          ),
        ),
      );
    }

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Container(
          width: double.infinity,
          height: 50,
          decoration: BoxDecoration(
            gradient: AppTheme.primaryGradient,
            borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: colorScheme.primary.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
          ),
          child: ElevatedButton.icon(
            onPressed: _showRegisterDialog,
            icon: const Icon(Icons.how_to_reg_outlined, size: 20),
            label: const Text(
              'Daftar Event',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              foregroundColor: Colors.white,
              shadowColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              elevation: 0,
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;
  final VoidCallback? onTap;
  final bool isLink;

  const _InfoCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
    this.onTap,
    this.isLink = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: color.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 8),
              Text(
                title,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          GestureDetector(
            onTap: onTap,
            child: Text(
              value,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: isLink ? color : null,
                decoration: isLink ? TextDecoration.underline : null,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
