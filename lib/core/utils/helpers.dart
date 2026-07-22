import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class Helpers {
  static String formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('dd MMM yyyy', 'id').format(date);
    } catch (_) {
      return dateStr;
    }
  }

  static String formatTime(String timeStr) {
    try {
      final time = DateFormat('HH:mm').parse(timeStr);
      return DateFormat('HH:mm').format(time);
    } catch (_) {
      return timeStr;
    }
  }

  static String formatDateTime(String dateTimeStr) {
    try {
      final date = DateTime.parse(dateTimeStr);
      return DateFormat('dd MMM yyyy HH:mm', 'id').format(date);
    } catch (_) {
      return dateTimeStr;
    }
  }

  static String formatCurrency(dynamic amount) {
    if (amount == null) return 'Rp0';
    final number = double.tryParse(amount.toString()) ?? 0;
    final formatter = NumberFormat('#,###', 'id_ID');
    return 'Rp${formatter.format(number)}';
  }

  static String getTimeAgo(String dateTimeStr) {
    try {
      final date = DateTime.parse(dateTimeStr);
      final now = DateTime.now();
      final diff = now.difference(date);

      if (diff.inSeconds < 60) {
        return 'Baru saja';
      } else if (diff.inMinutes < 60) {
        return '${diff.inMinutes}m yang lalu';
      } else if (diff.inHours < 24) {
        return '${diff.inHours}j yang lalu';
      } else if (diff.inDays < 7) {
        return '${diff.inDays}h yang lalu';
      } else if (diff.inDays < 30) {
        return '${(diff.inDays / 7).floor()}minggu yang lalu';
      } else if (diff.inDays < 365) {
        return '${(diff.inDays / 30).floor()}bln yang lalu';
      } else {
        return '${(diff.inDays / 365).floor()}thn yang lalu';
      }
    } catch (_) {
      return dateTimeStr;
    }
  }

  static String getInitials(String name) {
    if (name.isEmpty) return '?';
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name[0].toUpperCase();
  }

  static Color generateColor(String name) {
    if (name.isEmpty) return Colors.blue;
    final hash = name.codeUnits.fold<int>(0, (prev, code) => prev + code);
    const colors = [
      Color(0xFF1565C0),
      Color(0xFF1E88E5),
      Color(0xFF42A5F5),
      Color(0xFF0D47A1),
      Color(0xFF1976D2),
      Color(0xFF2196F3),
      Color(0xFF2962FF),
      Color(0xFF1565C0),
    ];
    return colors[hash % colors.length];
  }

  static String getSportIcon(String sportType) {
    switch (sportType.toLowerCase()) {
      case 'running':
      case 'lari':
        return 'running';
      case 'football':
      case 'sepak bola':
      case 'futsal':
        return 'sports_soccer';
      case 'basketball':
      case 'basket':
        return 'sports_basketball';
      case 'badminton':
        return 'sports_tennis';
      case 'swimming':
      case 'renang':
        return 'pool';
      case 'cycling':
      case 'sepeda':
        return 'directions_bike';
      case 'volleyball':
      case 'voli':
        return 'sports_volleyball';
      case 'tennis':
        return 'sports_tennis';
      case 'golf':
        return 'golf_course';
      case 'yoga':
        return 'self_improvement';
      case 'gym':
      case 'fitness':
        return 'fitness_center';
      case 'boxing':
      case 'tinju':
        return 'sports_mma';
      case 'martial_arts':
      case 'bela diri':
        return 'sports_martial_arts';
      case 'climbing':
      case 'panjat':
        return 'terrain';
      case 'skateboarding':
        return 'skateboarding';
      case 'hiking':
      case 'mendaki':
        return 'hiking';
      default:
        return 'sports';
    }
  }

  static IconData getSportIconData(String sportType) {
    switch (sportType.toLowerCase()) {
      case 'running':
      case 'lari':
        return Icons.directions_run;
      case 'football':
      case 'sepak bola':
      case 'futsal':
        return Icons.sports_soccer;
      case 'basketball':
      case 'basket':
        return Icons.sports_basketball;
      case 'badminton':
        return Icons.sports_tennis;
      case 'swimming':
      case 'renang':
        return Icons.pool;
      case 'cycling':
      case 'sepeda':
        return Icons.directions_bike;
      case 'volleyball':
      case 'voli':
        return Icons.sports_volleyball;
      case 'tennis':
        return Icons.sports_tennis;
      case 'golf':
        return Icons.golf_course;
      case 'yoga':
        return Icons.self_improvement;
      case 'gym':
      case 'fitness':
        return Icons.fitness_center;
      case 'boxing':
      case 'tinju':
        return Icons.sports_mma;
      case 'martial_arts':
      case 'bela diri':
        return Icons.sports_martial_arts;
      case 'climbing':
      case 'panjat':
        return Icons.terrain;
      case 'skateboarding':
        return Icons.skateboarding;
      case 'hiking':
      case 'mendaki':
        return Icons.hiking;
      default:
        return Icons.sports;
    }
  }

  static String formatDistance(double distance) {
    if (distance < 1) {
      return '${(distance * 1000).toStringAsFixed(0)} m';
    }
    return '${distance.toStringAsFixed(1)} km';
  }

  static Future<void> openGoogleMaps(
    double lat,
    double lng,
    String name,
  ) async {
    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$lat,$lng',
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  static Future<void> openMapLink(String url) async {
    final uri = Uri.tryParse(url.trim());
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  static String formatChatTime(String? dateTimeStr) {
    if (dateTimeStr == null || dateTimeStr.isEmpty) return '';
    try {
      final date = DateTime.parse(dateTimeStr);
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final dateOnly = DateTime(date.year, date.month, date.day);

      if (dateOnly == today) {
        return DateFormat('HH:mm').format(date);
      } else if (dateOnly == today.subtract(const Duration(days: 1))) {
        return 'Kemarin';
      } else if (now.difference(date).inDays < 7) {
        return DateFormat('EEEE', 'id').format(date);
      } else {
        return DateFormat('dd/MM/yy').format(date);
      }
    } catch (_) {
      return dateTimeStr;
    }
  }
}
