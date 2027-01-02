import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/presentation/theme/walkthrough_colors.dart';

/// Renders a [ProtractorSpec] as a semicircular protractor (0° to 180°)
/// with minor ticks every 5°, longer ticks every 10°, numeric labels every
/// 20° (any denser and the labels overprint at this widget size), the
/// fixed base ray on the right, the second ray drawn at
/// [ProtractorSpec.angleDeg] (CCW from the 0° mark), and an arc inside
/// the angle they form.
///
/// The 0° mark is on the right side of the base (east of the vertex);
/// the 180° mark is on the left (west). Mirrors how a paper protractor
/// is laid down with the straight edge horizontal.
class Protractor extends StatelessWidget {
  const Protractor({required this.spec, this.size = 300, super.key});

  final ProtractorSpec spec;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: size,
      height: size / 2 + 24,
      child: CustomPaint(
        painter: _ProtractorPainter(
          spec: spec,
          edgeColor: theme.colorScheme.outline,
          surfaceColor: theme.colorScheme.surface,
          rayColor: theme.colorScheme.primary,
          arcColor: theme.colorScheme.secondary,
          labelStyle:
              theme.textTheme.labelSmall ?? const TextStyle(fontSize: 10),
          bigLabelStyle:
              (theme.textTheme.bodyMedium ?? const TextStyle(fontSize: 14))
                  .copyWith(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

class _ProtractorPainter extends CustomPainter {
  _ProtractorPainter({
    required this.spec,
    required this.edgeColor,
    required this.surfaceColor,
    required this.rayColor,
    required this.arcColor,
    required this.labelStyle,
    required this.bigLabelStyle,
  });

  final ProtractorSpec spec;
  final Color edgeColor;
  final Color surfaceColor;
  final Color rayColor;
  final Color arcColor;
  final TextStyle labelStyle;
  final TextStyle bigLabelStyle;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = math.min(size.width / 2, size.height) - 24;
    final vertex = Offset(size.width / 2, size.height - 16);

    // Protractor edge: half-circle on top, straight line at the bottom.
    final edge = Paint()
      ..color = edgeColor
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke;
    final rect = Rect.fromCircle(center: vertex, radius: radius);
    canvas
      ..drawArc(rect, math.pi, math.pi, false, edge)
      ..drawLine(
        Offset(vertex.dx - radius, vertex.dy),
        Offset(vertex.dx + radius, vertex.dy),
        edge,
      );

    // Convert protractor degrees (0° on the right, increasing CCW) into
    // canvas angles. In canvas, y grows downward, so "up" is negative y;
    // an angle of θ° in our convention sits at canvas (cos(-θ), sin(-θ))
    // from the vertex.
    Offset pointAt(int deg, double r) {
      final th = -deg * math.pi / 180;
      return Offset(vertex.dx + r * math.cos(th), vertex.dy + r * math.sin(th));
    }

    // Where the printed number for `deg` goes. 0 and 180 sit just above
    // the straight edge: on it, the flat ray struck the 0 through.
    Offset numberAt(int deg) {
      final at = pointAt(deg, radius - 22);
      if (deg == 0 || deg == 180) return at.translate(0, -9);
      // A ray passing beside the number would cut through it: the number
      // steps aside by just as much as it needs.
      final off = deg - spec.angleDeg;
      if (off == 0 || off.abs() > 5) return at;
      final text = _painter('$deg', labelStyle);
      final th = spec.angleDeg * math.pi / 180;
      final needed =
          text.width / 2 * math.sin(th).abs() +
          text.height / 2 * math.cos(th).abs() +
          3;
      final clear = (radius - 22) * math.sin(off.abs() * math.pi / 180);
      if (clear >= needed) return at;
      final aside = (needed - clear) * off.sign;
      return at.translate(-math.sin(th) * aside, -math.cos(th) * aside);
    }

    // Minor ticks every 5° (angles are generated in 5° steps, so the ray
    // always lands on a tick), longer ticks every 10°, labels every 20° —
    // 10°-labels overprint into a smear around the top of the arc at this
    // widget size.
    final tickPaint = Paint()
      ..color = edgeColor
      ..strokeWidth = 1;
    // Walk-through: the ticks a step has the kid count along, from just
    // after `countFromDeg` up to the ray.
    final countFrom = spec.countFromDeg;
    final countPaint = Paint()
      ..color = kStepAsking
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (var d = 0; d <= 180; d += 5) {
      final tickLen = d % 10 == 0 ? 10.0 : 6.0;
      final outer = pointAt(d, radius);
      final inner = pointAt(d, radius - tickLen);
      final counted = countFrom != null && d > countFrom && d <= spec.angleDeg;
      canvas.drawLine(outer, inner, counted ? countPaint : tickPaint);
      if (d % 20 == 0) {
        final mark = spec.scaleMarks[d] ?? DiagramMark.none;
        final at = numberAt(d);
        // Marked numbers are drawn last, over the rays.
        if (mark == DiagramMark.none) {
          _drawLabel(canvas, '$d', at, labelStyle);
        }
      }
    }

    // Base ray: a thick segment along 0° from the vertex.
    final rayPaint = Paint()
      ..color = rayColor
      ..strokeWidth = 2.4;
    Paint rayPaintFor(DiagramMark mark) {
      final stroke = markStroke(mark);
      if (stroke == null) return rayPaint;
      return Paint()
        ..color = stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round;
    }

    canvas
      ..drawLine(vertex, pointAt(0, radius + 4), rayPaintFor(spec.baseRayMark))
      ..drawLine(
        vertex,
        pointAt(spec.angleDeg, radius + 4),
        rayPaintFor(spec.rayMark),
      )
      // Vertex dot.
      ..drawCircle(vertex, 3, Paint()..color = rayColor);

    // Walk-through: the scale numbers a step marks, on top of the rays (0
    // used to sit right on the flat ray).
    for (final MapEntry(key: d, value: mark) in spec.scaleMarks.entries) {
      if (mark == DiagramMark.none || d % 20 != 0 || d < 0 || d > 180) continue;
      _drawMarkedLabel(canvas, '$d', numberAt(d), mark);
    }

    // A ray that points straight at a printed number strikes that number
    // out, so the number is drawn again on top of the ray.
    if (spec.angleDeg % 20 == 0 &&
        (spec.scaleMarks[spec.angleDeg] ?? DiagramMark.none) ==
            DiagramMark.none) {
      final at = numberAt(spec.angleDeg);
      canvas.drawCircle(at, 10, Paint()..color = surfaceColor);
      _drawLabel(canvas, '${spec.angleDeg}', at, labelStyle);
    }

    // Arc inside the angle.
    final arcPaint = Paint()
      ..color = arcColor
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    final arcRect = Rect.fromCircle(center: vertex, radius: radius * 0.28);
    canvas.drawArc(
      arcRect,
      0, // canvas 0 = east
      -spec.angleDeg * math.pi / 180, // CCW = negative canvas angle
      false,
      arcPaint,
    );

    if (spec.showAngleLabel) {
      _drawLabel(
        canvas,
        '${spec.angleDeg}°',
        pointAt(spec.angleDeg ~/ 2, radius * 0.55),
        bigLabelStyle,
      );
    }
  }

  TextPainter _painter(String text, TextStyle style) => TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
  )..layout();

  void _drawLabel(Canvas canvas, String text, Offset center, TextStyle style) {
    final tp = _painter(text, style);
    tp.paint(
      canvas,
      Offset(center.dx - tp.width / 2, center.dy - tp.height / 2),
    );
  }

  /// A scale number a walk-through step marks: bold, in the mark's color,
  /// on a chip so it stands out from its neighbors.
  void _drawMarkedLabel(
    Canvas canvas,
    String text,
    Offset center,
    DiagramMark mark,
  ) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: labelStyle.copyWith(
          color: markInk(mark),
          fontWeight: FontWeight.bold,
          fontSize: (labelStyle.fontSize ?? 10) + 2,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: center,
          width: tp.width + 8,
          height: tp.height + 2,
        ),
        const Radius.circular(7),
      ),
      Paint()
        ..color = mark == DiagramMark.asking
            ? kStepAskingSoft
            : kStepWorkedSoft,
    );
    tp.paint(
      canvas,
      Offset(center.dx - tp.width / 2, center.dy - tp.height / 2),
    );
  }

  @override
  bool shouldRepaint(_ProtractorPainter old) =>
      old.spec != spec ||
      old.edgeColor != edgeColor ||
      old.rayColor != rayColor ||
      old.arcColor != arcColor;
}
