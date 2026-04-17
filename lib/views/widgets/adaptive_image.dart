import 'dart:io';

import 'package:flutter/material.dart';

class AdaptiveImage extends StatelessWidget {
  const AdaptiveImage({
    required this.imagePath,
    required this.placeholder,
    this.borderRadius,
    this.fit = BoxFit.cover,
    this.height,
    this.width,
    super.key,
  });

  final String? imagePath;
  final Widget placeholder;
  final BorderRadius? borderRadius;
  final BoxFit fit;
  final double? height;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final path = imagePath;

    if (path == null || path.isEmpty) {
      return placeholder;
    }

    final file = File(path);
    if (!file.existsSync()) {
      return placeholder;
    }

    return ClipRRect(
      borderRadius: borderRadius ?? BorderRadius.circular(24),
      child: Image.file(
        file,
        fit: fit,
        width: width,
        height: height,
      ),
    );
  }
}
