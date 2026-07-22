import 'dart:math';
import 'package:flutter/material.dart';

enum SportPatternType { futsal, badminton, jogging, general }

class SportPatternPainter extends CustomPainter {
  final SportPatternType type;
  final double opacity;

  SportPatternPainter({required this.type, this.opacity = 0.10});

  @override
  void paint(Canvas canvas, Size size) {
    switch (type) {
      case SportPatternType.futsal:
        _drawFutsalPattern(canvas, size);
        break;
      case SportPatternType.badminton:
        _drawBadmintonPattern(canvas, size);
        break;
      case SportPatternType.jogging:
        _drawJoggingPattern(canvas, size);
        break;
      case SportPatternType.general:
        _drawGeneralPattern(canvas, size);
        break;
    }
  }

  void _drawFutsalPattern(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    // Hexagon grid (bola sepak pattern)
    final double hexRadius = 18;
    final double hexW = hexRadius * 2;
    final double hexH = hexRadius * sqrt(3);

    for (double row = -1; row < size.height / hexH + 1; row++) {
      for (double col = -1; col < size.width / (hexW * 0.75) + 1; col++) {
        final double x = col * hexW * 0.75;
        final double y = row * hexH + (col % 2 == 0 ? 0 : hexH / 2);

        paint.color = Colors.white.withValues(alpha: opacity);
        _drawHexagon(canvas, x, y, hexRadius * 0.6, paint);

        // Inner dot
        paint.color = Colors.white.withValues(alpha: opacity * 1.5);
        canvas.drawCircle(Offset(x, y), 2, paint);
      }
    }

    // Scatter soccer ball icons
    _drawScatteredIcons(canvas, size, Icons.sports_soccer, opacity * 2.5);
  }

  void _drawBadmintonPattern(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.stroke;
    paint.strokeWidth = 1.2;
    paint.color = Colors.white.withValues(alpha: opacity);

    // Diagonal cross-hatch lines (raket pattern)
    final double spacing = 24;
    for (double i = -size.height; i < size.width + size.height; i += spacing) {
      canvas.drawLine(Offset(i, 0), Offset(i + size.height, size.height), paint);
      canvas.drawLine(Offset(i + size.height, 0), Offset(i, size.height), paint);
    }

    // Small dots at intersections
    final dotPaint = Paint()..style = PaintingStyle.fill;
    dotPaint.color = Colors.white.withValues(alpha: opacity * 1.8);
    for (double x = 0; x < size.width; x += spacing) {
      for (double y = 0; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), 2, dotPaint);
      }
    }

    _drawScatteredIcons(canvas, size, Icons.sports_tennis, opacity * 2.5);
  }

  void _drawJoggingPattern(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.stroke;
    paint.strokeWidth = 1.0;
    paint.color = Colors.white.withValues(alpha: opacity);

    // Wave lines (lari/jalan)
    final double spacing = 16;
    final random = Random(42);
    for (double y = 0; y < size.height; y += spacing) {
      final path = Path();
      path.moveTo(0, y);
      for (double x = 0; x <= size.width; x += 8) {
        final wave = sin((x / size.width) * pi * 3 + random.nextDouble()) * 5;
        path.lineTo(x, y + wave);
      }
      canvas.drawPath(path, paint);
    }

    // Dots pattern
    final dotPaint = Paint()..style = PaintingStyle.fill;
    dotPaint.color = Colors.white.withValues(alpha: opacity * 1.5);
    for (double x = 10; x < size.width; x += 32) {
      for (double y = 10; y < size.height; y += 32) {
        canvas.drawCircle(Offset(x, y), 2.5, dotPaint);
      }
    }

    _drawScatteredIcons(canvas, size, Icons.directions_run, opacity * 2.5);
  }

  void _drawGeneralPattern(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    final random = Random(77);

    // Diagonal stripes
    final stripePaint = Paint()..style = PaintingStyle.stroke;
    stripePaint.strokeWidth = 0.8;
    stripePaint.color = Colors.white.withValues(alpha: opacity * 0.7);
    for (double i = -size.height; i < size.width + size.height; i += 20) {
      canvas.drawLine(Offset(i, 0), Offset(i + size.height, size.height), stripePaint);
    }

    // Dot grid
    paint.color = Colors.white.withValues(alpha: opacity * 1.2);
    for (double x = 0; x < size.width; x += 28) {
      for (double y = 0; y < size.height; y += 28) {
        final offset = (random.nextDouble() - 0.5) * 4;
        canvas.drawCircle(Offset(x + offset, y + offset), 2, paint);
      }
    }

    // Scatter mixed icons
    _drawScatteredIcons(canvas, size, Icons.sports, opacity * 2.2);
  }

  void _drawHexagon(Canvas canvas, double cx, double cy, double radius, Paint paint) {
    final path = Path();
    for (int i = 0; i < 6; i++) {
      final angle = (pi / 3) * i - pi / 6;
      final x = cx + radius * cos(angle);
      final y = cy + radius * sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  void _drawScatteredIcons(Canvas canvas, Size size, IconData icon, double iconOpacity) {
    final textPainter = TextPainter(textDirection: TextDirection.ltr);
    final random = Random(icon.hashCode);
    final count = (size.width * size.height / 3500).round().clamp(2, 8);

    for (int i = 0; i < count; i++) {
      final double x = random.nextDouble() * size.width;
      final double y = random.nextDouble() * size.height;
      final double scale = 0.7 + random.nextDouble() * 0.6;

      textPainter.text = TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontFamily: icon.fontFamily,
          package: icon.fontPackage,
          fontSize: 24 * scale,
          color: Colors.white.withValues(alpha: iconOpacity),
        ),
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(x - 12 * scale, y - 12 * scale));
    }
  }

  @override
  bool shouldRepaint(covariant SportPatternPainter oldDelegate) =>
      oldDelegate.type != type || oldDelegate.opacity != opacity;
}

Color sportColor(String? sport) {
  switch (sport?.toLowerCase()) {
    case 'futsal':
      return const Color(0xFF2196F3);
    case 'badminton':
      return const Color(0xFF9C27B0);
    case 'jogging':
      return const Color(0xFF4CAF50);
    default:
      return const Color(0xFF1565C0);
  }
}

Color sportColorEnd(String? sport) {
  switch (sport?.toLowerCase()) {
    case 'futsal':
      return const Color(0xFF00BCD4);
    case 'badminton':
      return const Color(0xFFE040FB);
    case 'jogging':
      return const Color(0xFF009688);
    default:
      return const Color(0xFF42A5F5);
  }
}

SportPatternType sportPatternType(String? sport) {
  switch (sport?.toLowerCase()) {
    case 'futsal':
      return SportPatternType.futsal;
    case 'badminton':
      return SportPatternType.badminton;
    case 'jogging':
      return SportPatternType.jogging;
    default:
      return SportPatternType.general;
  }
}
