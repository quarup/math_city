import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/presentation/theme/walkthrough_colors.dart';

/// Renders a [SpinnerSpec] as an equal-sector pie chart with a label
/// on each sector and an arrow pointer at the top. Sector colors are
/// looked up from a fixed name → color table so that "red" always
/// renders red etc.
///
/// With [SpinnerSpec.count] set (a walk-through step), the sectors being
/// counted are outlined in the mark's color and numbered 1, 2, 3…,
/// and the rest are dimmed.
class Spinner extends StatelessWidget {
  const Spinner({required this.spec, this.size = 200, super.key});

  final SpinnerSpec spec;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _SpinnerPainter(
          spec: spec,
          edge: theme.colorScheme.onSurface,
          surface: theme.colorScheme.surface,
          labelStyle:
              (theme.textTheme.labelSmall ?? const TextStyle(fontSize: 11))
                  .copyWith(color: Colors.white),
        ),
      ),
    );
  }
}

// Fixed kid-friendly palette. Color names match the labels the
// probability generators pass into SpinnerSpec.sectors.
const Map<String, Color> _palette = {
  'red': Color(0xFFE53935),
  'blue': Color(0xFF1E88E5),
  'green': Color(0xFF43A047),
  'yellow': Color(0xFFFDD835),
  'purple': Color(0xFF8E24AA),
  'orange': Color(0xFFFB8C00),
  'black': Color(0xFF212121),
  'white': Color(0xFFFAFAFA),
};

class _SpinnerPainter extends CustomPainter {
  _SpinnerPainter({
    required this.spec,
    required this.edge,
    required this.surface,
    required this.labelStyle,
  });

  final SpinnerSpec spec;
  final Color edge;
  final Color surface;
  final TextStyle labelStyle;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = Offset(size.width / 2, size.height / 2);
    final r = size.shortestSide / 2 - 16;
    final n = spec.sectors.length;
    final sweep = 2 * math.pi / n;
    final stroke = Paint()
      ..color = edge
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke;

    // Sectors. Start at -π/2 (12 o'clock) so the pointer aligns with
    // the boundary between sector 0 (left) and sector n-1 (right).
    const start = -math.pi / 2;
    for (var i = 0; i < n; i++) {
      final color = _palette[spec.sectors[i].toLowerCase()] ?? Colors.grey;
      final wedge = Path()
        ..moveTo(centre.dx, centre.dy)
        ..arcTo(
          Rect.fromCircle(center: centre, radius: r),
          start + i * sweep,
          sweep,
          false,
        )
        ..close();
      canvas
        ..drawPath(wedge, Paint()..color = color)
        ..drawPath(wedge, stroke);
    }
    // A pale line between the sectors: two dark neighbors of one color
    // would otherwise look like a single big one.
    for (var i = 0; i < n; i++) {
      final a = start + i * sweep;
      canvas.drawLine(
        centre,
        centre + Offset(math.cos(a), math.sin(a)) * r,
        Paint()
          ..color = surface
          ..strokeWidth = 2.5,
      );
    }

    // Walk-through: which sectors a step is counting.
    final counting = spec.count != DiagramMark.none;
    bool counted(int i) =>
        counting &&
        (spec.countOnly == null || spec.sectors[i] == spec.countOnly);

    // Sector labels — placed at 60% of radius along the wedge midline.
    // A sector being counted shows its counting number there instead.
    for (var i = 0; i < n; i++) {
      if (counted(i)) continue;
      final mid = start + (i + 0.5) * sweep;
      final lp = Offset(
        centre.dx + math.cos(mid) * r * 0.6,
        centre.dy + math.sin(mid) * r * 0.6,
      );
      // Pick black text on light sectors (yellow / white) for legibility.
      final fillName = spec.sectors[i].toLowerCase();
      final useDark = fillName == 'yellow' || fillName == 'white';
      final tp = TextPainter(
        text: TextSpan(
          text: spec.sectors[i],
          style: labelStyle.copyWith(
            color: useDark ? Colors.black87 : Colors.white,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(lp.dx - tp.width / 2, lp.dy - tp.height / 2));
    }

    // Walk-through: dim what is not being counted, then outline and
    // number what is. Done after the labels so the dimming covers them.
    if (counting) {
      Path wedgeAt(int i) => Path()
        ..moveTo(centre.dx, centre.dy)
        ..arcTo(
          Rect.fromCircle(center: centre, radius: r),
          start + i * sweep,
          sweep,
          false,
        )
        ..close();
      final ring = Paint()
        ..color = markStroke(spec.count)!
        ..strokeWidth = 4
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;
      for (var i = 0; i < n; i++) {
        if (!counted(i)) {
          canvas.drawPath(
            wedgeAt(i),
            Paint()..color = surface.withValues(alpha: 0.65),
          );
        }
      }
      for (var i = 0; i < n; i++) {
        if (counted(i)) canvas.drawPath(wedgeAt(i), ring);
      }
      // Numbers last, so no outline runs through one.
      var k = 0;
      for (var i = 0; i < n; i++) {
        if (!counted(i)) continue;
        k++;
        final mid = start + (i + 0.5) * sweep;
        final at = Offset(
          centre.dx + math.cos(mid) * r * 0.62,
          centre.dy + math.sin(mid) * r * 0.62,
        );
        canvas
          ..drawCircle(at, 11, Paint()..color = surface)
          ..drawCircle(
            at,
            11,
            Paint()
              ..color = markStroke(spec.count)!
              ..strokeWidth = 2
              ..style = PaintingStyle.stroke,
          );
        final tp = TextPainter(
          text: TextSpan(
            text: '$k',
            style: labelStyle.copyWith(
              color: markInk(spec.count),
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(at.dx - tp.width / 2, at.dy - tp.height / 2));
      }
    }

    // Pointer — small triangle at the top.
    final pointer = Path()
      ..moveTo(centre.dx, centre.dy - r - 10)
      ..lineTo(centre.dx - 8, centre.dy - r + 2)
      ..lineTo(centre.dx + 8, centre.dy - r + 2)
      ..close();
    canvas
      ..drawPath(pointer, Paint()..color = edge)
      ..drawPath(pointer, stroke);
  }

  @override
  bool shouldRepaint(_SpinnerPainter old) =>
      old.spec != spec || old.edge != edge;
}
