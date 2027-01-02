import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/presentation/theme/walkthrough_colors.dart';

/// Renders a [LineFigureSpec] as a schematic one-dimensional figure:
/// a single line / ray / segment (with arrows or dots to indicate the
/// kind), or a pair of two lines in a parallel / perpendicular /
/// intersecting arrangement.
class LineFigure extends StatelessWidget {
  const LineFigure({required this.spec, this.size = 200, super.key});

  final LineFigureSpec spec;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // A walk-through step draws small marks on the figure (a ring round an
    // end, a square where the lines cross), so it gets the figure larger.
    final marked =
        spec.endsMark != DiagramMark.none ||
        spec.linesMark != DiagramMark.none ||
        spec.crossingMark != DiagramMark.none ||
        spec.gapMark != DiagramMark.none;
    final size = this.size * (marked ? 1.35 : 1);
    return SizedBox(
      width: size,
      height: size * 0.7,
      child: CustomPaint(
        painter: _LineFigurePainter(
          spec: spec,
          color: theme.colorScheme.primary,
          dotColor: theme.colorScheme.onSurface,
        ),
      ),
    );
  }
}

class _LineFigurePainter extends CustomPainter {
  _LineFigurePainter({
    required this.spec,
    required this.color,
    required this.dotColor,
  });

  final LineFigureSpec spec;
  final Color color;
  final Color dotColor;

  @override
  void paint(Canvas canvas, Size canvasSize) {
    // Drawn on a 200-wide sheet and scaled to the widget, so a larger
    // figure has thicker lines and larger arrowheads too.
    final scale = canvasSize.width / 200;
    canvas.scale(scale);
    final size = canvasSize / scale;
    final lines = markStroke(spec.linesMark);
    final stroke = Paint()
      ..color = lines ?? color
      ..strokeWidth = lines == null ? 2.2 : 3.2
      ..style = PaintingStyle.stroke;
    const pad = 14.0;
    final mid = Offset(size.width / 2, size.height / 2);
    final ends = markStroke(spec.endsMark);
    if (ends != null) {
      // Behind the figure, so the dot or arrow inside each ring stays
      // sharp.
      final inset = spec.kind == LineFigureKind.line ? pad + 5 : pad + 6;
      for (final x in [inset, size.width - inset]) {
        canvas
          ..drawCircle(
            Offset(x, mid.dy),
            13,
            Paint()
              ..color = spec.endsMark == DiagramMark.asking
                  ? kStepAskingSoft
                  : kStepWorkedSoft,
          )
          ..drawCircle(
            Offset(x, mid.dy),
            13,
            Paint()
              ..color = ends
              ..strokeWidth = 2.5
              ..style = PaintingStyle.stroke,
          );
      }
    }

    switch (spec.kind) {
      case LineFigureKind.line:
        _drawSingle(
          canvas,
          stroke,
          Offset(pad, mid.dy),
          Offset(size.width - pad, mid.dy),
          arrowLeft: true,
          arrowRight: true,
        );
      case LineFigureKind.ray:
        _drawSingle(
          canvas,
          stroke,
          Offset(pad + 6, mid.dy),
          Offset(size.width - pad, mid.dy),
          dotLeft: true,
          arrowRight: true,
        );
      case LineFigureKind.segment:
        _drawSingle(
          canvas,
          stroke,
          Offset(pad + 6, mid.dy),
          Offset(size.width - pad - 6, mid.dy),
          dotLeft: true,
          dotRight: true,
        );
      case LineFigureKind.parallelLines:
        // Two horizontal lines at different heights — both lines, arrows
        // on both ends.
        _drawSingle(
          canvas,
          stroke,
          Offset(pad, mid.dy - 24),
          Offset(size.width - pad, mid.dy - 24),
          arrowLeft: true,
          arrowRight: true,
        );
        _drawSingle(
          canvas,
          stroke,
          Offset(pad, mid.dy + 24),
          Offset(size.width - pad, mid.dy + 24),
          arrowLeft: true,
          arrowRight: true,
        );
        final gap = markStroke(spec.gapMark);
        if (gap != null) {
          // The same gap measured in two places.
          final paint = Paint()
            ..color = gap
            ..strokeWidth = 2.5
            ..strokeCap = StrokeCap.round;
          for (final x in [size.width * 0.3, size.width * 0.7]) {
            canvas
              ..drawLine(
                Offset(x, mid.dy - 19),
                Offset(x, mid.dy + 19),
                paint,
              )
              ..drawLine(
                Offset(x - 5, mid.dy - 19),
                Offset(x + 5, mid.dy - 19),
                paint,
              )
              ..drawLine(
                Offset(x - 5, mid.dy + 19),
                Offset(x + 5, mid.dy + 19),
                paint,
              );
          }
        }
      case LineFigureKind.perpendicularLines:
        // Horizontal + vertical line, intersecting at the centre.
        _drawSingle(
          canvas,
          stroke,
          Offset(pad, mid.dy),
          Offset(size.width - pad, mid.dy),
          arrowLeft: true,
          arrowRight: true,
        );
        _drawSingle(
          canvas,
          stroke,
          Offset(mid.dx, pad),
          Offset(mid.dx, size.height - pad),
          arrowLeft: true,
          arrowRight: true,
        );
        if (spec.crossingMark == DiagramMark.none) {
          // Small right-angle marker at the intersection.
          const m = 10.0;
          final marker = Path()
            ..moveTo(mid.dx + m, mid.dy)
            ..lineTo(mid.dx + m, mid.dy - m)
            ..lineTo(mid.dx, mid.dy - m);
          canvas.drawPath(marker, stroke);
        } else {
          _drawCrossing(canvas, mid, const Offset(1, 0), const Offset(0, -1));
        }
      case LineFigureKind.intersectingLines:
        // Two lines crossing at a non-right angle.
        _drawSingle(
          canvas,
          stroke,
          Offset(pad, mid.dy - 22),
          Offset(size.width - pad, mid.dy + 22),
          arrowLeft: true,
          arrowRight: true,
        );
        _drawSingle(
          canvas,
          stroke,
          Offset(pad, mid.dy + 22),
          Offset(size.width - pad, mid.dy - 22),
          arrowLeft: true,
          arrowRight: true,
        );
        if (spec.crossingMark != DiagramMark.none) {
          final half = size.width / 2 - pad;
          final len = math.sqrt(half * half + 22 * 22);
          _drawCrossing(
            canvas,
            mid,
            Offset(half / len, 22 / len),
            Offset(half / len, -22 / len),
          );
        }
    }
  }

  /// The mark where two lines cross at [at], between the directions [u1]
  /// and [u2]. Asking: a square corner laid along [u1], which lines up
  /// with [u2] only at a right angle. Worked: the right-angle square, or
  /// an arc for any other angle.
  void _drawCrossing(Canvas canvas, Offset at, Offset u1, Offset u2) {
    const m = 18.0;
    final mark = spec.crossingMark;
    final dot = u1.dx * u2.dx + u1.dy * u2.dy;
    final line = Paint()
      ..color = markStroke(mark)!
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round;
    if (mark == DiagramMark.worked && dot.abs() > 0.02) {
      final cross = u1.dx * u2.dy - u1.dy * u2.dx;
      canvas.drawArc(
        Rect.fromCircle(center: at, radius: 40),
        math.atan2(u1.dy, u1.dx),
        math.atan2(cross, dot),
        false,
        line,
      );
      return;
    }
    var up = Offset(-u1.dy, u1.dx);
    if (up.dx * u2.dx + up.dy * u2.dy < 0) up = -up;
    final square = Path()
      ..addPolygon([at, at + u1 * m, at + u1 * m + up * m, at + up * m], true);
    canvas
      // See-through, so a line that cuts across the square still shows.
      ..drawPath(square, Paint()..color = line.color.withValues(alpha: 0.25))
      ..drawPath(square, line);
  }

  /// Draws one straight segment from [a] to [b], optionally with
  /// arrowheads / dots at each end.
  void _drawSingle(
    Canvas canvas,
    Paint stroke,
    Offset a,
    Offset b, {
    bool arrowLeft = false,
    bool arrowRight = false,
    bool dotLeft = false,
    bool dotRight = false,
  }) {
    canvas.drawLine(a, b, stroke);
    if (arrowLeft) _arrow(canvas, stroke, b: a, a: b);
    if (arrowRight) _arrow(canvas, stroke, b: b, a: a);
    final dotPaint = Paint()..color = dotColor;
    if (dotLeft) canvas.drawCircle(a, 3.4, dotPaint);
    if (dotRight) canvas.drawCircle(b, 3.4, dotPaint);
  }

  /// Draws a small arrowhead at [b] pointing in the direction
  /// `(b - a)`. Two short lines forming the V.
  void _arrow(
    Canvas canvas,
    Paint stroke, {
    required Offset a,
    required Offset b,
  }) {
    final dx = b.dx - a.dx;
    final dy = b.dy - a.dy;
    final angle = math.atan2(dy, dx);
    const len = 9.0;
    const spread = 0.5; // radians
    final p1 = Offset(
      b.dx - len * math.cos(angle - spread),
      b.dy - len * math.sin(angle - spread),
    );
    final p2 = Offset(
      b.dx - len * math.cos(angle + spread),
      b.dy - len * math.sin(angle + spread),
    );
    canvas
      ..drawLine(b, p1, stroke)
      ..drawLine(b, p2, stroke);
  }

  @override
  bool shouldRepaint(_LineFigurePainter old) =>
      old.spec != spec || old.color != color || old.dotColor != dotColor;
}
