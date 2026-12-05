import 'package:flutter/material.dart';
import 'package:sakina_swipe/core/theme/app_colors.dart';
import 'package:sakina_swipe/core/widgets/brand_paths.dart';

/// The Sakina mark on a disc: a crescent crossed by a rising line. By default
/// it wears the colours of the launcher icon.
class BrandMark extends StatelessWidget {
  const BrandMark({
    required this.size,
    this.background = AppColors.surface,
    this.crescent = AppColors.primary,
    this.stroke = AppColors.secondary,
    super.key,
  });

  /// How much of the disc's height the mark takes.
  static const _fill = 0.7;

  final double size;
  final Color background;
  final Color crescent;
  final Color stroke;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: background, shape: BoxShape.circle),
      child: CustomPaint(
        size: Size.square(size * _fill),
        painter: _MarkPainter(crescent: crescent, stroke: stroke),
      ),
    );
  }
}

/// Large, faint mark behind a text.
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
    final faint = color.withValues(alpha: opacity);

    return IgnorePointer(
      child: ExcludeSemantics(
        child: CustomPaint(
          size: Size.square(size),
          painter: _MarkPainter(crescent: faint, stroke: faint),
        ),
      ),
    );
  }
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter({required this.crescent, required this.stroke});

  static final _crescentPath = brandCrescentPath();
  static final _strokePath = brandStrokePath();

  final Color crescent;
  final Color stroke;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.shortestSide / brandArtSize)
      ..drawPath(_crescentPath, Paint()..color = crescent)
      ..drawPath(_strokePath, Paint()..color = stroke)
      ..restore();
  }

  @override
  bool shouldRepaint(_MarkPainter old) =>
      old.crescent != crescent || old.stroke != stroke;
}
