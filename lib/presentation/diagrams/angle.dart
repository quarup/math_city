import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/presentation/theme/walkthrough_colors.dart';

/// Renders an [AngleSpec] as rays from a single vertex, with optional
/// labels inside the wedges between consecutive rays. Handles single-
/// angle, two-adjacent-angle, and intersecting-line cases.
class Angle extends StatelessWidget {
  const Angle({required this.spec, this.size = 200, super.key});

  final AngleSpec spec;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _AnglePainter(
          spec: spec,
          rayColor: theme.colorScheme.onSurface,
          arcColor: theme.colorScheme.primary,
          textStyle:
              theme.textTheme.bodyMedium ?? const TextStyle(fontSize: 14),
        ),
      ),
    );
  }
}

class _AnglePainter extends CustomPainter {
  _AnglePainter({
    required this.spec,
    required this.rayColor,
    required this.arcColor,
    required this.textStyle,
  });

  final AngleSpec spec;
  final Color rayColor;
  final Color arcColor;
  final TextStyle textStyle;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 16;

    final rayPaint = Paint()
      ..color = rayColor
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    final arcPaint = Paint()
      ..color = arcColor
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    // Convert degrees (0 = east, CCW positive) to canvas radians
    // (0 = east, CW positive — flip the sign).
    double canvasRad(int deg) => -deg * math.pi / 180;

    // Sweep from ray `from` CCW round to ray `to`, in degrees (1..360).
    int spanOf(int from, int to) {
      final span = spec.rayAnglesDeg[to] - spec.rayAnglesDeg[from];
      return span <= 0 ? span + 360 : span;
    }

    // Walk-through: a soft wash under the wedge a step asks about, drawn
    // first so the rays stay on top of it.
    for (var w = 0; w < spec.wedgeLabels.length; w++) {
      final wedge = spec.wedgeLabels[w];
      final i = wedge.rayIndex;
      if (wedge.mark != DiagramMark.asking || wedge.toRayIndex != null) {
        continue;
      }
      if (i >= spec.rayAnglesDeg.length) continue;
      final span = spanOf(i, (i + 1) % spec.rayAnglesDeg.length);
      canvas.drawArc(
        Rect.fromCircle(
          center: center,
          radius: radius * (0.28 + 0.10 * (w % 2)),
        ),
        canvasRad(spec.rayAnglesDeg[i]),
        -span * math.pi / 180,
        true,
        Paint()..color = kStepAskingSoft,
      );
    }

    // Draw rays.
    for (final deg in spec.rayAnglesDeg) {
      final theta = canvasRad(deg);
      final end = Offset(
        center.dx + radius * math.cos(theta),
        center.dy + radius * math.sin(theta),
      );
      canvas.drawLine(center, end, rayPaint);
    }
    // Vertex dot.
    canvas.drawCircle(center, 3, Paint()..color = rayColor);

    // Draw wedge labels. Successive labelled wedges get different arc
    // radii — adjacent wedges at one radius merged into a single sweep
    // that crossed the divider ray and marked no region at all.
    for (var w = 0; w < spec.wedgeLabels.length; w++) {
      final wedge = spec.wedgeLabels[w];
      final i = wedge.rayIndex;
      final to = wedge.toRayIndex;
      if (i >= spec.rayAnglesDeg.length) continue;
      if (to != null && to >= spec.rayAnglesDeg.length) continue;
      final aDeg = spec.rayAnglesDeg[i];
      // Sweep CCW from aDeg to bDeg; if bDeg < aDeg add 360.
      final span = spanOf(i, to ?? (i + 1) % spec.rayAnglesDeg.length);
      final midDeg = aDeg + span / 2;
      // An arc over several wedges sits outside the single-wedge arcs.
      final arcRadius = to != null
          ? radius * _spanArcFactor
          : radius * (0.28 + 0.10 * (w % 2));
      final theta = canvasRad(aDeg);
      final canvasSweep = -span * math.pi / 180; // CCW in math = CW in canvas
      final arcRect = Rect.fromCircle(center: center, radius: arcRadius);
      final stroke = markStroke(wedge.mark);
      canvas.drawArc(
        arcRect,
        theta,
        canvasSweep,
        false,
        stroke == null
            ? arcPaint
            : (Paint()
                ..color = stroke
                ..strokeWidth = 3.5
                ..style = PaintingStyle.stroke),
      );
      // Label position outside the arc.
      final labelR = arcRadius + 18;
      final labelTheta = canvasRad(midDeg.round());
      _drawLabel(
        canvas,
        wedge.label,
        Offset(
          center.dx + labelR * math.cos(labelTheta),
          center.dy + labelR * math.sin(labelTheta),
        ),
        size,
        wedge.mark,
      );
    }
  }

  /// Radius of an arc over several wedges, as a share of the ray length.
  static const _spanArcFactor = 0.8;

  void _drawLabel(
    Canvas canvas,
    String text,
    Offset center,
    Size size,
    DiagramMark mark,
  ) {
    if (text.isEmpty) return;
    final ink = markInk(mark);
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: ink == null
            ? textStyle
            : textStyle.copyWith(color: ink, fontWeight: FontWeight.bold),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    var topLeft = Offset(center.dx - tp.width / 2, center.dy - tp.height / 2);
    if (ink != null) {
      // A marked label sits on a chip so it reads over a ray, and is kept
      // inside the picture.
      const padX = 5.0;
      const padY = 1.0;
      topLeft = Offset(
        topLeft.dx.clamp(padX, math.max(padX, size.width - tp.width - padX)),
        topLeft.dy.clamp(padY, math.max(padY, size.height - tp.height - padY)),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            topLeft.dx - padX,
            topLeft.dy - padY,
            tp.width + 2 * padX,
            tp.height + 2 * padY,
          ),
          const Radius.circular(8),
        ),
        Paint()
          ..color = mark == DiagramMark.asking
              ? kStepAskingSoft
              : kStepWorkedSoft,
      );
    }
    tp.paint(canvas, topLeft);
  }

  @override
  bool shouldRepaint(_AnglePainter old) =>
      old.spec != spec || old.rayColor != rayColor || old.arcColor != arcColor;
}
