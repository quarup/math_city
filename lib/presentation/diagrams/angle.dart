import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/presentation/theme/walkthrough_colors.dart';

/// Renders an [AngleSpec] as rays from a single vertex, with optional
/// labels inside the wedges between consecutive rays. Handles single-
/// angle, two-adjacent-angle, and intersecting-line cases.
class Angle extends StatelessWidget {
  const Angle({required this.spec, super.key});

  final AngleSpec spec;

  /// The picture is this wide, unless it would be taller than [_tallest].
  static const double _width = 260;
  static const double _tallest = 210;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final extent = _extentOf(spec);
    final radius = math.min(
      (_width - 2 * _air) / extent.width,
      (_tallest - 2 * _air) / extent.height,
    );
    return SizedBox(
      width: extent.width * radius + 2 * _air,
      height: extent.height * radius + 2 * _air,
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

/// Room around the drawing, for the labels.
const double _air = 22;

/// What an angle takes up around its vertex, in ray lengths: a 62° angle
/// needs only one corner of a full turn.
Rect _extentOf(AngleSpec spec) {
  var extent = Rect.zero;
  void add(num deg, double length) {
    final t = -deg * math.pi / 180;
    final x = math.cos(t) * length;
    final y = math.sin(t) * length;
    extent = Rect.fromLTRB(
      math.min(extent.left, x),
      math.min(extent.top, y),
      math.max(extent.right, x),
      math.max(extent.bottom, y),
    );
  }

  final rays = spec.rayAnglesDeg;
  for (final deg in rays) {
    add(deg, 1);
  }
  // The arcs and the labels outside them.
  for (final wedge in spec.wedgeLabels) {
    final from = wedge.rayIndex;
    final to = wedge.toRayIndex ?? (from + 1) % math.max(1, rays.length);
    if (from >= rays.length || to >= rays.length) continue;
    var span = rays[to] - rays[from];
    if (span <= 0) span += 360;
    for (var d = 0; d <= span; d += 15) {
      add(rays[from] + d, wedge.toRayIndex != null ? 1 : 0.7);
    }
  }
  // Never a sliver: a flat angle still has its label above the line.
  return Rect.fromCenter(
    center: extent.center,
    width: math.max(extent.width, 0.5),
    height: math.max(extent.height, 0.5),
  );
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
    final (center, radius) = _place(size);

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
      // Label position outside the arc. In a narrow wedge that spot is
      // tighter than the text, and a ray strikes the label through, so
      // the label moves out along the bisector to where it fits between
      // the rays, or past their tips when it fits nowhere.
      final labelTheta = canvasRad(midDeg.round());
      var labelR = arcRadius + 18;
      var pushed = false;
      if (to == null && wedge.label.isNotEmpty && span < 90) {
        final half = _labelHalfSize(wedge.label, wedge.mark);
        var need = 0.0;
        for (final rayDeg in [aDeg, aDeg + span]) {
          final t = canvasRad(rayDeg);
          final reach =
              half.width * math.sin(t).abs() +
              half.height * math.cos(t).abs() +
              3;
          need = math.max(need, reach / math.sin(span * math.pi / 360));
        }
        if (need > labelR) {
          pushed = true;
          final along =
              half.width * math.cos(labelTheta).abs() +
              half.height * math.sin(labelTheta).abs();
          final pastTips = radius + along + 4;
          labelR = math.min(need, pastTips);
          // Keep off the arc that spans several wedges.
          final spanR = radius * _spanArcFactor;
          final hasSpanArc = spec.wedgeLabels.any((w) => w.toRayIndex != null);
          if (hasSpanArc && (labelR - spanR).abs() < along + 3) {
            labelR = spanR + along + 4;
            if (labelR < need) labelR = pastTips;
          }
        }
      }
      _drawLabel(
        canvas,
        wedge.label,
        Offset(
          center.dx + labelR * math.cos(labelTheta),
          center.dy + labelR * math.sin(labelTheta),
        ),
        size,
        wedge.mark,
        pushed: pushed,
      );
    }
  }

  /// Where the vertex goes and how long the rays are, so that what is drawn
  /// fills the picture.
  (Offset, double) _place(Size size) {
    final extent = _extentOf(spec);
    final radius = math.min(
      (size.width - 2 * _air) / extent.width,
      (size.height - 2 * _air) / extent.height,
    );
    return (size.center(Offset.zero) - extent.center * radius, radius);
  }

  /// Radius of an arc over several wedges, as a share of the ray length.
  static const _spanArcFactor = 0.8;

  static const _chipPadX = 5.0;
  static const _chipPadY = 1.0;

  TextPainter _labelPainter(String text, DiagramMark mark) {
    final ink = markInk(mark);
    return TextPainter(
      text: TextSpan(
        text: text,
        style: ink == null
            ? textStyle
            : textStyle.copyWith(color: ink, fontWeight: FontWeight.bold),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
  }

  /// Half the width and height a label takes up, chip included.
  Size _labelHalfSize(String text, DiagramMark mark) {
    final tp = _labelPainter(text, mark);
    final chip = mark != DiagramMark.none;
    return Size(
      tp.width / 2 + (chip ? _chipPadX : 0),
      tp.height / 2 + (chip ? _chipPadY : 0),
    );
  }

  void _drawLabel(
    Canvas canvas,
    String text,
    Offset center,
    Size size,
    DiagramMark mark, {
    bool pushed = false,
  }) {
    if (text.isEmpty) return;
    final ink = markInk(mark);
    final tp = _labelPainter(text, mark);
    var topLeft = Offset(center.dx - tp.width / 2, center.dy - tp.height / 2);
    // A marked label is kept inside the picture. One moved out past the
    // ray tips is not held back sideways: that would put it on the tips.
    if (ink != null && !pushed) {
      topLeft = Offset(
        topLeft.dx.clamp(
          _chipPadX,
          math.max(_chipPadX, size.width - tp.width - _chipPadX),
        ),
        topLeft.dy,
      );
    }
    if (ink != null || pushed) {
      topLeft = Offset(
        topLeft.dx,
        topLeft.dy.clamp(
          _chipPadY,
          math.max(_chipPadY, size.height - tp.height - _chipPadY),
        ),
      );
    }
    if (ink != null) {
      // A marked label sits on a chip so it reads over a ray.
      const padX = _chipPadX;
      const padY = _chipPadY;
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
