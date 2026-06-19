import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:social_haven/core/utils/helpers.dart';
import 'package:social_haven/core/widgets/custom_widgets.dart';
import 'package:social_haven/data/models/event_model.dart';
import 'package:social_haven/core/constants/api_constants.dart';
import 'package:social_haven/presentation/providers/auth_provider.dart';
import 'package:social_haven/presentation/providers/event_provider.dart';

class EventDetailPage extends StatefulWidget {
  final int eventId;

  const EventDetailPage({super.key, required this.eventId});

  @override
  State<EventDetailPage> createState() => _EventDetailPageState();
}

class _EventDetailPageState extends State<EventDetailPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<EventProvider>().loadEventDetail(widget.eventId);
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
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Berhasil mendaftar event!')),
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
              child: const Text('Daftar'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _openMap(EventModel event) async {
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
      body: eventProvider.isLoading && event == null
          ? const Center(child: CircularProgressIndicator())
          : event == null
          ? ErrorStateWidget(
              message:
                  eventProvider.errorMessage ?? 'Gagal memuat detail event',
              onRetry: () => eventProvider.loadEventDetail(widget.eventId),
            )
          : CustomScrollView(
              slivers: [
                _buildSliverAppBar(theme, colorScheme, event),
                SliverToBoxAdapter(
                  child: _buildContent(
                    theme,
                    colorScheme,
                    event,
                    participants,
                    authProvider,
                  ),
                ),
              ],
            ),
      bottomNavigationBar: event != null
          ? _buildBottomBar(theme, colorScheme, event, authProvider)
          : null,
    );
  }

  Widget _buildSliverAppBar(
    ThemeData theme,
    ColorScheme colorScheme,
    EventModel event,
  ) {
    return SliverAppBar(
      expandedHeight: 220,
      pinned: true,
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            if (event.imageUrl != null)
              Image.network(
                event.imageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => _imagePlaceholder(colorScheme),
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
                  if (event.sportType != null)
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
      color: colorScheme.primaryContainer,
      child: Center(
        child: Icon(
          Icons.sports_rounded,
          size: 64,
          color: colorScheme.primary.withValues(alpha: 0.5),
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
  ) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            event.title,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          if (event.creatorName != null)
            Row(
              children: [
                SportAvatar(
                  photo: event.creatorPhotoUrl,
                  name: event.creatorName!,
                  radius: 20,
                ),
                const SizedBox(width: 12),
                Text(event.creatorName!, style: theme.textTheme.bodyLarge),
              ],
            ),
          const SizedBox(height: 20),
          _InfoSection(
            icon: Icons.calendar_today_outlined,
            title: 'Tanggal',
            value: event.eventDate != null
                ? Helpers.formatDate(event.eventDate!)
                : '-',
          ),
          _InfoSection(
            icon: Icons.access_time_outlined,
            title: 'Jam',
            value: event.eventTime != null
                ? Helpers.formatTime(event.eventTime!)
                : '-',
          ),
          _InfoSection(
            icon: Icons.location_on_outlined,
            title: 'Lokasi',
            value: event.location ?? '-',
            onTap: () => _openMap(event),
            isLink: true,
          ),
          _InfoSection(
            icon: Icons.monetization_on_outlined,
            title: 'Harga',
            value: Helpers.formatCurrency(event.bookingPrice),
          ),
          _InfoSection(
            icon: Icons.people_outlined,
            title: 'Peserta',
            value:
                '${event.participantCount ?? 0} / ${event.maxParticipants ?? '-'}',
          ),
          if (event.description != null && event.description!.isNotEmpty) ...[
            const SizedBox(height: 20),
            Text(
              'Deskripsi',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              event.description!,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          if (participants.isNotEmpty) ...[
            const SizedBox(height: 24),
            Text(
              'Peserta Terdaftar',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            ...participants.map((p) {
              final name = _getParticipantName(p);
              final photo = _getParticipantPhoto(p);
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    SportAvatar(photo: photo, name: name, radius: 18),
                    const SizedBox(width: 12),
                    Text(name),
                  ],
                ),
              );
            }),
          ],
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  String _getParticipantName(dynamic participant) {
    if (participant is Map) {
      return participant['name']?.toString() ?? 'Peserta';
    }
    try {
      return participant.name?.toString() ?? 'Peserta';
    } catch (_) {
      return 'Peserta';
    }
  }

  String? _getParticipantPhoto(dynamic participant) {
    final photo = participant is Map
        ? participant['photo']?.toString()
        : participant.photo?.toString();
    if (photo == null || photo == 'default.jpg') return null;
    if (photo.startsWith('http://') || photo.startsWith('https://')) return photo;
    return '${ApiConstants.baseUrl}${ApiConstants.uploads}$photo';
  }

  Widget? _buildBottomBar(
    ThemeData theme,
    ColorScheme colorScheme,
    EventModel event,
    AuthProvider authProvider,
  ) {
    final isCreator = authProvider.user?.id == event.creatorId;
    final isFull =
        event.maxParticipants != null &&
        (event.participantCount ?? 0) >= event.maxParticipants!;

    if (isCreator) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: CustomButton(
            text: event.status == 'closed'
                ? 'Pendaftaran Ditutup'
                : 'Tutup Pendaftaran',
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
                          content: Text('Pendaftaran event berhasil ditutup'),
                        ),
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
            icon: Icons.lock_outlined,
            backgroundColor: colorScheme.error,
          ),
        ),
      );
    }

    if (event.status == 'closed' || isFull) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: CustomButton(
            text: isFull ? 'Peserta Penuh' : 'Pendaftaran Ditutup',
            onPressed: null,
          ),
        ),
      );
    }

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: CustomButton(
          text: 'Daftar Event',
          onPressed: _showRegisterDialog,
          icon: Icons.how_to_reg_outlined,
        ),
      ),
    );
  }
}

class _InfoSection extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final VoidCallback? onTap;
  final bool isLink;

  const _InfoSection({
    required this.icon,
    required this.title,
    required this.value,
    this.onTap,
    this.isLink = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: theme.colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                GestureDetector(
                  onTap: onTap,
                  child: Text(
                    value,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                      color: isLink ? theme.colorScheme.primary : null,
                      decoration: isLink ? TextDecoration.underline : null,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
