import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ImageHelper {
  static String mimeType(String fileName) {
    final ext = fileName.split('.').last.toLowerCase();
    switch (ext) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'gif':
        return 'image/gif';
      case 'webp':
        return 'image/webp';
      case 'bmp':
        return 'image/bmp';
      default:
        return 'image/jpeg';
    }
  }

  static String fileToBase64(File file) {
    final bytes = file.readAsBytesSync();
    final mime = mimeType(file.path);
    final b64 = base64Encode(bytes);
    return 'data:$mime;base64,$b64';
  }

  static String bytesToBase64(Uint8List bytes, String fileName) {
    final mime = mimeType(fileName);
    final b64 = base64Encode(bytes);
    return 'data:$mime;base64,$b64';
  }

  static bool isBase64(String? url) {
    if (url == null || url.isEmpty) return false;
    return url.startsWith('data:');
  }

  static ImageProvider? imageProvider(String? url) {
    if (url == null || url.isEmpty) return null;
    if (isBase64(url)) {
      final parts = url.split(',');
      if (parts.length != 2) return null;
      try {
        return MemoryImage(base64Decode(parts[1]));
      } catch (_) {
        return null;
      }
    }
    return CachedNetworkImageProvider(url);
  }
}

class AppImage extends StatelessWidget {
  final String? url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final double radius;
  final Color? backgroundColor;
  final bool showBorder;
  final Color? borderColor;
  final Widget? placeholder;
  final Widget Function(String)? errorBuilder;

  const AppImage({
    super.key,
    this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.radius = 0,
    this.backgroundColor,
    this.showBorder = false,
    this.borderColor,
    this.placeholder,
    this.errorBuilder,
  });

  @override
  Widget build(BuildContext context) {
    if (url == null || url!.isEmpty) {
      return errorBuilder?.call('') ?? const SizedBox.shrink();
    }

    if (ImageHelper.isBase64(url)) {
      final parts = url!.split(',');
      if (parts.length != 2) {
        return errorBuilder?.call(url!) ?? const SizedBox.shrink();
      }
      try {
        Widget image = Image.memory(
          base64Decode(parts[1]),
          width: width,
          height: height,
          fit: fit,
          errorBuilder: (_, __, ___) =>
              errorBuilder?.call(url!) ?? const SizedBox.shrink(),
        );
        if (radius > 0) {
          image = ClipRRect(
            borderRadius: BorderRadius.circular(radius),
            child: image,
          );
        }
        if (showBorder && borderColor != null) {
          image = Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: borderColor!, width: 2),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: image,
            ),
          );
        }
        return image;
      } catch (_) {
        return errorBuilder?.call(url!) ?? const SizedBox.shrink();
      }
    }

    return CachedNetworkImage(
      imageUrl: url!,
      width: width,
      height: height,
      fit: fit,
      placeholder: (_, __) => placeholder ?? const SizedBox.shrink(),
      errorWidget: (_, __, ___) =>
          errorBuilder?.call(url!) ?? const SizedBox.shrink(),
    );
  }
}

class AppCircleAvatar extends StatelessWidget {
  final String? url;
  final double radius;
  final Color? backgroundColor;
  final bool showBorder;

  const AppCircleAvatar({
    super.key,
    this.url,
    required this.radius,
    this.backgroundColor,
    this.showBorder = false,
  });

  @override
  Widget build(BuildContext context) {
    final provider = ImageHelper.imageProvider(url);
    if (provider == null) {
      return CircleAvatar(
        radius: radius,
        backgroundColor: backgroundColor,
      );
    }
    return CircleAvatar(
      radius: radius,
      backgroundImage: provider,
      backgroundColor: backgroundColor,
    );
  }
}
