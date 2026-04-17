import 'package:flutter/material.dart';

import '../../utils/app_palette.dart';

class PageBackground extends StatelessWidget {
  const PageBackground({
    required this.child,
    super.key,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFF8FBFF),
            AppPalette.background,
          ],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -40,
            right: -10,
            child: _GlowOrb(
              size: 180,
              color: AppPalette.softBlue.withValues(alpha: 0.14),
            ),
          ),
          Positioned(
            bottom: 80,
            left: -24,
            child: _GlowOrb(
              size: 140,
              color: AppPalette.mint.withValues(alpha: 0.18),
            ),
          ),
          Positioned.fill(child: child),
        ],
      ),
    );
  }
}

class _GlowOrb extends StatelessWidget {
  const _GlowOrb({
    required this.size,
    required this.color,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(size),
        ),
      ),
    );
  }
}
