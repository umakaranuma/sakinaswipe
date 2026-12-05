import 'dart:math' as math;

import 'package:flutter/material.dart';

/// The Sakina crescent, used as the app's mark and as its watermark.
class BrandMark extends StatelessWidget {
  const BrandMark({
    required this.size,
    required this.color,
    required this.background,
    super.key,
  });

  static const icon = Icons.nightlight_round;

  /// Tilts the crescent so it reads as a young moon.
  static const tilt = -math.pi / 7;

  final double size;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: background, shape: BoxShape.circle),
      child: Transform.rotate(
        angle: tilt,
        child: Icon(icon, size: size * 0.55, color: color),
      ),
    );
  }
}

/// Large, faint crescent behind a card's text.
class BrandWatermark extends StatelessWidget {
  const BrandWatermark({
    required this.size,
    required this.color,
    this.opacity = 0.07,
    super.key,
  });

  final double size;
  final Color color;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ExcludeSemantics(
        child: Transform.rotate(
          angle: BrandMark.tilt,
          child: Icon(
            BrandMark.icon,
            size: size,
            color: color.withValues(alpha: opacity),
          ),
        ),
      ),
    );
  }
}
