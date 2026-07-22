import 'package:flutter/material.dart';
import 'package:social_haven/core/themes/app_theme.dart';
import 'package:social_haven/core/widgets/sport_pattern_painter.dart';

class SportAppBar extends StatelessWidget implements PreferredSizeWidget {
  final Widget? title;
  final bool centerTitle;
  final bool automaticallyImplyLeading;
  final Widget? leading;
  final List<Widget>? actions;
  final PreferredSizeWidget? bottom;
  final double patternOpacity;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double? titleSpacing;

  const SportAppBar({
    super.key,
    this.title,
    this.centerTitle = true,
    this.automaticallyImplyLeading = true,
    this.leading,
    this.actions,
    this.bottom,
    this.patternOpacity = 0.10,
    this.backgroundColor,
    this.foregroundColor,
    this.titleSpacing,
  });

  @override
  Size get preferredSize {
    final bottomHeight = bottom?.preferredSize.height ?? 0;
    return Size.fromHeight(kToolbarHeight + bottomHeight);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppBar(
      flexibleSpace: Container(
        decoration: BoxDecoration(
          gradient: backgroundColor != null
              ? null
              : (isDark
                  ? const LinearGradient(
                      colors: [Color(0xFF1E1E1E), Color(0xFF2C2C2C)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : AppTheme.primaryGradient),
          color: backgroundColor,
        ),
        child: CustomPaint(
          painter: SportPatternPainter(
            type: SportPatternType.general,
            opacity: patternOpacity,
          ),
          size: Size.infinite,
        ),
      ),
      title: title,
      titleSpacing: titleSpacing,
      centerTitle: centerTitle,
      automaticallyImplyLeading: automaticallyImplyLeading,
      leading: leading,
      actions: actions,
      bottom: bottom,
      foregroundColor: foregroundColor ?? Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
    );
  }
}
