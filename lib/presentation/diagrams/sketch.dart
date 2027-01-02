import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/presentation/theme/walkthrough_colors.dart';

/// Renders a [SketchSpec]: a geometry drawing fitted to the space, its
/// numbers beside the lines they belong to, and its lines of working
/// under it. Orange is what a step asks about, green what was worked out.
class Sketch extends StatelessWidget {
  const Sketch({
    required this.spec,
    this.width = 300,
    this.maxFigureHeight = 130,
    super.key,
  });

  final SketchSpec spec;
  final double width;

  /// The tallest the drawing itself gets, labels not counted.
  final double maxFigureHeight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bounds = _boundsOf(spec);
    final scale = math.min(
      (width - 2 * _padX) / bounds.width,
      maxFigureHeight / bounds.height,
    );
    return SizedBox(
      width: width,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomPaint(
            size: Size(width, bounds.height * scale + 2 * _padY),
            painter: _SketchPainter(
              spec: spec,
              bounds: bounds,
              scale: scale,
              ink: theme.colorScheme.onSurface,
              fill: theme.colorScheme.primary.withValues(alpha: 0.12),
              labelStyle:
                  (theme.textTheme.bodyMedium ?? const TextStyle(fontSize: 14))
                      .copyWith(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
          for (final line in spec.caption)
            Container(
              margin: const EdgeInsets.only(top: 4),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
              decoration: BoxDecoration(
                color: line.mark == DiagramMark.asking ? kStepAskingSoft : null,
                borderRadius: BorderRadius.circular(10),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  line.text,
                  maxLines: 1,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: markInk(line.mark) ?? theme.colorScheme.onSurface,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Room around the drawing for the numbers beside it.
const double _padX = 30;
const double _padY = 24;

/// The smallest box around everything drawn to scale (labels excluded).
Rect _boundsOf(SketchSpec spec) {
  final points = [
    for (final s in spec.shapes) ...s.points,
    for (final l in spec.lines) ...[l.from, l.to],
  ];
  final xs = [for (final p in points) p.x];
  final ys = [for (final p in points) p.y];
  return Rect.fromLTRB(
    xs.reduce(math.min),
    ys.reduce(math.min),
    xs.reduce(math.max),
    ys.reduce(math.max),
  );
}

class _SketchPainter extends CustomPainter {
  _SketchPainter({
    required this.spec,
    required this.bounds,
    required this.scale,
    required this.ink,
    required this.fill,
    required this.labelStyle,
  });

  final SketchSpec spec;
  final Rect bounds;
  final double scale;
  final Color ink;
  final Color fill;
  final TextStyle labelStyle;

  @override
  void paint(Canvas canvas, Size size) {
    final left = (size.width - bounds.width * scale) / 2;
    final bottom = size.height - _padY;
    Offset at(SketchPoint p) => Offset(
      left + (p.x - bounds.left) * scale,
      bottom - (p.y - bounds.top) * scale,
    );

    for (final s in spec.shapes) {
      final corners = [for (final p in s.points) at(p)];
      if (s.filled) {
        canvas.drawPath(
          Path()..addPolygon(corners, true),
          Paint()..color = _wash(s.mark),
        );
      }
      for (var i = 0; i < corners.length; i++) {
        _line(
          canvas,
          corners[i],
          corners[(i + 1) % corners.length],
          s.mark,
          dashed: s.dashed,
        );
      }
    }
    for (final l in spec.lines) {
      _line(
        canvas,
        at(l.from),
        at(l.to),
        l.mark,
        dashed: l.dashed,
        arrow: l.arrow,
      );
    }
    for (final a in spec.angles) {
      _angle(canvas, at(a.at), a);
    }
    for (final l in spec.labels) {
      final tp = _painter(l.text, l.mark);
      const gap = 5.0;
      final away = switch (l.side) {
        SketchSide.above => Offset(0, -tp.height / 2 - gap + 2),
        SketchSide.below => Offset(0, tp.height / 2 + gap - 2),
        SketchSide.left => Offset(-tp.width / 2 - gap - 2, 0),
        SketchSide.right => Offset(tp.width / 2 + gap + 2, 0),
      };
      _label(canvas, tp, at(l.at) + away, l.mark);
    }
  }

  Color _wash(DiagramMark mark) => switch (mark) {
    DiagramMark.none => fill,
    DiagramMark.asking => kStepAskingSoft,
    DiagramMark.worked => kStepWorkedSoft,
  };

  void _line(
    Canvas canvas,
    Offset from,
    Offset to,
    DiagramMark mark, {
    bool dashed = false,
    bool arrow = false,
  }) {
    final paint = Paint()
      ..color = markStroke(mark) ?? ink
      ..strokeWidth = mark == DiagramMark.none ? 2 : 3.5
      ..strokeCap = StrokeCap.round;
    final span = to - from;
    if (dashed) {
      final dashes = math.max(2, (span.distance / 10).round());
      for (var i = 0; i < dashes; i++) {
        canvas.drawLine(
          from + span * (i / dashes),
          from + span * ((i + 0.5) / dashes),
          paint,
        );
      }
    } else {
      canvas.drawLine(from, to, paint);
    }
    if (arrow) {
      for (final turn in [0.8, -0.8]) {
        final back = Offset.fromDirection(span.direction + math.pi + turn, 11);
        canvas.drawLine(to, to + back, paint);
      }
    }
  }

  void _angle(Canvas canvas, Offset vertex, SketchAngle a) {
    const r = 20.0;
    final start = -a.startDeg * math.pi / 180;
    final sweep = -a.sweepDeg * math.pi / 180;
    final rect = Rect.fromCircle(center: vertex, radius: r);
    if (a.mark != DiagramMark.none) {
      canvas.drawArc(rect, start, sweep, true, Paint()..color = _wash(a.mark));
    }
    canvas.drawArc(
      rect,
      start,
      sweep,
      false,
      Paint()
        ..color = markStroke(a.mark) ?? ink
        ..strokeWidth = a.mark == DiagramMark.none ? 2 : 3.5
        ..style = PaintingStyle.stroke,
    );
    // The label goes out along the middle of the angle to where it is
    // clear of both lines.
    final tp = _painter(a.label, a.mark);
    final halfW = tp.width / 2 + 3;
    final halfH = tp.height * 0.4 + 2;
    var out = r + 14;
    for (final line in [start, start + sweep]) {
      final reach = halfW * math.sin(line).abs() + halfH * math.cos(line).abs();
      out = math.max(out, reach / math.sin(sweep.abs() / 2));
    }
    _label(
      canvas,
      tp,
      vertex + Offset.fromDirection(start + sweep / 2, out),
      a.mark,
    );
  }

  TextPainter _painter(String text, DiagramMark mark) => TextPainter(
    text: TextSpan(
      text: text,
      style: labelStyle.copyWith(color: markInk(mark) ?? ink),
    ),
    textDirection: TextDirection.ltr,
  )..layout();

  void _label(Canvas canvas, TextPainter tp, Offset center, DiagramMark mark) {
    if (mark != DiagramMark.none) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: center,
            width: tp.width + 10,
            height: tp.height + 1,
          ),
          const Radius.circular(8),
        ),
        Paint()..color = _wash(mark),
      );
    }
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(_SketchPainter old) =>
      old.spec != spec ||
      old.scale != scale ||
      old.ink != ink ||
      old.fill != fill;
}
