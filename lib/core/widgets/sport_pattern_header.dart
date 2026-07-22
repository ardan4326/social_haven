import 'package:flutter/material.dart';
import 'sport_pattern_painter.dart';

class SportPatternHeader extends StatelessWidget {
  final String? sportType;
  final double height;
  final double opacity;
  final Widget? child;
  final BorderRadius borderRadius;

  const SportPatternHeader({
    super.key,
    this.sportType,
    this.height = 60,
    this.opacity = 0.10,
    this.child,
    this.borderRadius = const BorderRadius.vertical(top: Radius.circular(16)),
  });

  @override
  Widget build(BuildContext context) {
    final c1 = sportColor(sportType);
    final c2 = sportColorEnd(sportType);
    final patternType = sportPatternType(sportType);

    return ClipRRect(
      borderRadius: borderRadius,
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    c1.withValues(alpha: 0.7),
                    c2.withValues(alpha: 0.5),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
            CustomPaint(
              painter: SportPatternPainter(type: patternType, opacity: opacity),
              size: Size.infinite,
            ),
            if (child != null) child!,
          ],
        ),
      ),
    );
  }
}
