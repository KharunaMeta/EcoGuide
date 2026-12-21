import 'dart:io';

import 'package:flutter/material.dart';

import '../theme/eco_colors.dart';

/// Shows a network image (http/https) or a local file, with a soft fallback.
class EcoImage extends StatelessWidget {
  const EcoImage({
    super.key,
    required this.source,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.radius = 16,
    this.semanticLabel,
    this.fallbackIcon = Icons.image_outlined,
  });

  final String? source;
  final double? width;
  final double? height;
  final BoxFit fit;
  final double radius;
  final String? semanticLabel;
  final IconData fallbackIcon;

  @override
  Widget build(BuildContext context) {
    Widget fallback() => Container(
          width: width,
          height: height,
          color: EcoColors.cream,
          alignment: Alignment.center,
          child: Icon(fallbackIcon, color: EcoColors.sage, size: 32),
        );

    final src = source;
    Widget image;
    if (src == null || src.isEmpty) {
      image = fallback();
    } else if (src.startsWith('http')) {
      image = Image.network(
        src,
        width: width,
        height: height,
        fit: fit,
        semanticLabel: semanticLabel,
        errorBuilder: (_, __, ___) => fallback(),
        loadingBuilder: (_, child, progress) => progress == null ? child : fallback(),
      );
    } else {
      image = Image.file(
        File(src),
        width: width,
        height: height,
        fit: fit,
        semanticLabel: semanticLabel,
        errorBuilder: (_, __, ___) => fallback(),
      );
    }
    return ClipRRect(borderRadius: BorderRadius.circular(radius), child: image);
  }
}
