import 'package:flutter/material.dart';
import 'package:social_haven/core/utils/helpers.dart';
import 'package:social_haven/core/utils/image_helper.dart';

class SportAvatar extends StatelessWidget {
  final String? photo;
  final String name;
  final double radius;
  final bool showBorder;

  const SportAvatar({
    super.key,
    this.photo,
    required this.name,
    this.radius = 24,
    this.showBorder = false,
  });

  @override
  Widget build(BuildContext context) {
    final hasPhoto =
        photo != null && photo!.isNotEmpty && photo != 'default.jpg';
    final borderWidth = showBorder ? 2.0 : 0.0;

    final provider = hasPhoto ? ImageHelper.imageProvider(photo) : null;

    return CircleAvatar(
      radius: radius + borderWidth,
      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      child: CircleAvatar(
        radius: radius,
        backgroundColor: provider != null ? null : Helpers.generateColor(name),
        backgroundImage: provider,
        child: provider == null
            ? Text(
                Helpers.getInitials(name),
                style: TextStyle(
                  fontSize: radius * 0.7,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              )
            : null,
      ),
    );
  }
}
