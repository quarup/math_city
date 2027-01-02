import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/presentation/theme/walkthrough_colors.dart';

/// Renders a [TriangleAnglesSpec] as a triangle with three labelled
/// vertex angles. Vertex positions are computed from the angle measures
/// using the law of sines so the visible triangle reflects the spec's
/// shape (e.g. a 90-45-45 right triangle looks visibly right-angled).
class TriangleAngles extends StatelessWidget {
  const TriangleAngles({required this.spec, this.width = 280, super.key});

  final TriangleAnglesSpec spec;
  final double width;

  /// Room around the triangle for the corner letters.
  static const _margin = 36.0;

  /// The tallest a triangle is drawn.
  static const _maxFigure = 150.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // A flat triangle takes the whole width and only the height it needs.
    final (_, span) = _shapeOf(spec);
    final scale = math.min(
      (width - 2 * _margin) / span.width,
      _maxFigure / span.height,
    );
    return SizedBox(
      width: width,
      height:
          span.height * scale +
          2 * _margin +
          (spec.caption == null ? 0 : _TrianglePainter._captionBand),
      child: CustomPaint(
        painter: _TrianglePainter(
          spec: spec,
          edgeColor: theme.colorScheme.onSurface,
          dashColor: theme.colorScheme.tertiary,
          textStyle:
              theme.textTheme.bodyMedium ?? const TextStyle(fontSize: 14),
        ),
      ),
    );
  }
}

/// The corners A, B, C with side AB from 0 to 1 along the x-axis (y up),
/// and the size of the box around them.
///
/// For a triangle with angles A, B, C opposite sides a, b, c, c = AB. We
/// pick AB = 1, then AC = sin(B) / sin(C) (law of sines), and C sits at
/// angle A above AB.
(List<Offset>, Size) _shapeOf(TriangleAnglesSpec spec) {
  final aRad = spec.angleDegA * math.pi / 180;
  final bRad = spec.angleDegB * math.pi / 180;
  final cRad = spec.angleDegC * math.pi / 180;
  final ac = math.sin(bRad) / math.sin(cRad);
  final c = Offset(ac * math.cos(aRad), ac * math.sin(aRad));
  final width = math.max<double>(1, c.dx) - math.min<double>(0, c.dx);
  return ([Offset.zero, const Offset(1, 0), c], Size(width, c.dy));
}

class _TrianglePainter extends CustomPainter {
  _TrianglePainter({
    required this.spec,
    required this.edgeColor,
    required this.dashColor,
    required this.textStyle,
  });

  final TriangleAnglesSpec spec;
  final Color edgeColor;
  final Color dashColor;
  final TextStyle textStyle;

  @override
  void paint(Canvas canvas, Size size) {
    final (corners, span) = _shapeOf(spec);
    const margin = TriangleAngles._margin;
    // A walk-through caption takes a band along the bottom.
    final caption = spec.caption;
    final figureH = size.height - (caption == null ? 0 : _captionBand);
    final scale = math.min(
      (size.width - 2 * margin) / span.width,
      (figureH - 2 * margin) / span.height,
    );
    final left =
        (size.width - span.width * scale) / 2 -
        math.min<double>(0, corners[2].dx) * scale;
    final bottom = (figureH + span.height * scale) / 2;
    Offset canvasOf(Offset p) =>
        Offset(left + p.dx * scale, bottom - p.dy * scale);
    final aPt = canvasOf(corners[0]);
    final bPt = canvasOf(corners[1]);
    final cPt = canvasOf(corners[2]);

    final edgePaint = Paint()
      ..color = edgeColor
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    // Walk-through: an arc in each marked corner, under the edges.
    _drawCornerArc(canvas, aPt, bPt, cPt, spec.markA);
    _drawCornerArc(canvas, bPt, cPt, aPt, spec.markB);
    _drawCornerArc(canvas, cPt, aPt, bPt, spec.markC);

    final path = Path()
      ..moveTo(aPt.dx, aPt.dy)
      ..lineTo(bPt.dx, bPt.dy)
      ..lineTo(cPt.dx, cPt.dy)
      ..close();
    canvas.drawPath(path, edgePaint);

    // Optional exterior-angle marker at C — extend side BC past C with
    // a dashed segment, and label the exterior wedge (between side CA and
    // the extension) if a label is set. The unknown lives out here, not on
    // the interior angle — a '?' drawn inside the triangle reads as asking
    // for the interior measure.
    final sides = [(aPt, bPt), (bPt, cPt), (cPt, aPt)];
    final taken = <Rect>[];
    if (spec.showExteriorAtC) {
      final dir = (cPt - bPt) / (cPt - bPt).distance;
      const extLen = 42.0;
      final extEnd = cPt + dir * extLen;
      _drawDashed(canvas, cPt, extEnd, dashColor);
      sides.add((cPt, extEnd));
      _drawCornerArc(canvas, cPt, extEnd, aPt, spec.exteriorMarkC);
      final label = spec.exteriorLabelC;
      if (label != null) {
        final toA = (aPt - cPt) / (aPt - cPt).distance;
        final bisector = dir + toA;
        final bisDir = bisector / bisector.distance;
        final at = cPt + bisDir * 28;
        taken.add(_labelRect(label, spec.exteriorMarkC, at));
        _drawLabel(
          canvas,
          label,
          at,
          mark: spec.exteriorMarkC,
          bounds: size,
        );
      }
    }

    // Vertex labels (corner letters). With the side drawn on past C, its
    // letter goes to the free side of it.
    final on = (cPt - bPt) / (cPt - bPt).distance;
    final letters = [
      _offsetLabel(aPt, bPt, cPt, away: aPt, dist: 14),
      _offsetLabel(aPt, bPt, cPt, away: bPt, dist: 14),
      if (spec.showExteriorAtC)
        cPt + Offset(-on.dy, on.dx) * 13
      else
        _offsetLabel(aPt, bPt, cPt, away: cPt, dist: 14),
    ];
    for (final (i, at) in letters.indexed) {
      _drawLabel(canvas, 'ABC'[i], at);
      taken.add(_labelRect('ABC'[i], DiagramMark.none, at));
    }

    // Interior angle labels: inside each corner, as far in as they need
    // to be clear of the sides; beside the corner's letter when the corner
    // is too thin. The widest corner first: its label has one best place.
    final points = [aPt, bPt, cPt];
    final labels = [
      (spec.angleDegA, spec.labelA, spec.markA),
      (spec.angleDegB, spec.labelB, spec.markB),
      (spec.angleDegC, spec.labelC, spec.markC),
    ];
    final order = [0, 1, 2]
      ..sort((i, j) => labels[j].$1.compareTo(labels[i].$1));
    for (final i in order) {
      final (_, label, mark) = labels[i];
      if (label.isEmpty) continue;
      final others = [
        for (final (j, p) in points.indexed)
          if (j != i) p,
      ];
      bool free(Offset at) {
        final rect = _labelRect(label, mark, at).inflate(2);
        return !taken.any(rect.overlaps) &&
            !sides.any((s) => _crosses(s.$1, s.$2, rect)) &&
            _clearOfArc(points[i], mark, rect);
      }

      final at =
          _insideCorner(points[i], others, free) ??
          _besideLetter(points[i], letters[i], size, free);
      taken.add(_labelRect(label, mark, at));
      _drawLabel(canvas, label, at, mark: mark);
    }

    if (caption != null) {
      _drawLabel(
        canvas,
        caption,
        Offset(size.width / 2, size.height - 14),
        mark: spec.captionMark,
        bounds: size,
        big: true,
      );
    }
  }

  /// Height kept free under the triangle for [TriangleAnglesSpec.caption].
  static const _captionBand = 38.0;

  /// The arc of the angle at [v] between the directions to [p] and [q],
  /// in the color of [mark]; nothing for [DiagramMark.none].
  void _drawCornerArc(
    Canvas canvas,
    Offset v,
    Offset p,
    Offset q,
    DiagramMark mark,
  ) {
    final stroke = markStroke(mark);
    if (stroke == null) return;
    final start = (p - v).direction;
    var sweep = (q - v).direction - start;
    // The angle of a triangle corner is the short way round.
    if (sweep > math.pi) sweep -= 2 * math.pi;
    if (sweep < -math.pi) sweep += 2 * math.pi;
    final rect = Rect.fromCircle(center: v, radius: 15);
    if (mark == DiagramMark.asking) {
      canvas.drawArc(
        rect,
        start,
        sweep,
        true,
        Paint()..color = kStepAskingSoft,
      );
    }
    canvas.drawArc(
      rect,
      start,
      sweep,
      false,
      Paint()
        ..color = stroke
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke,
    );
  }

  void _drawDashed(Canvas canvas, Offset from, Offset to, Color color) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2;
    const dash = 6.0;
    const gap = 4.0;
    final total = (to - from).distance;
    final dir = (to - from) / total;
    var t = 0.0;
    while (t < total) {
      final start = from + dir * t;
      final end = from + dir * math.min(t + dash, total);
      canvas.drawLine(start, end, paint);
      t += dash + gap;
    }
  }

  /// The place on the bisector of the corner [v], nearest the corner, that
  /// is [free] and still plainly belongs to this corner and not to one of
  /// the [others]; null when there is none.
  Offset? _insideCorner(
    Offset v,
    List<Offset> others,
    bool Function(Offset at) free,
  ) {
    final [p, q] = others;
    final sum = (p - v) / (p - v).distance + (q - v) / (q - v).distance;
    final dir = sum / sum.distance;
    for (var d = 24.0; d < 90; d += 2) {
      final at = v + dir * d;
      if (others.any((o) => (o - at).distance < d)) return null;
      if (free(at)) return at;
    }
    return null;
  }

  /// The [free] place around the corner [v] nearest its [letter].
  Offset _besideLetter(
    Offset v,
    Offset letter,
    Size size,
    bool Function(Offset at) free,
  ) {
    Offset? best;
    for (var r = 20.0; r <= 40; r += 4) {
      for (var i = 0; i < 24; i++) {
        final at = v + Offset.fromDirection(i * math.pi / 12, r);
        if (at.dx < 18 || at.dx > size.width - 18) continue;
        if (!free(at)) continue;
        if (best == null ||
            (at - letter).distance < (best - letter).distance - 0.5) {
          best = at;
        }
      }
    }
    return best ?? v + const Offset(0, 24);
  }

  /// Whether [rect] leaves the marked corner's arc in view.
  static bool _clearOfArc(Offset v, DiagramMark mark, Rect rect) {
    if (mark == DiagramMark.none) return true;
    final nearest = Offset(
      v.dx.clamp(rect.left, rect.right),
      v.dy.clamp(rect.top, rect.bottom),
    );
    return (nearest - v).distance >= 17;
  }

  static bool _crosses(Offset a, Offset b, Rect rect) {
    final steps = ((b - a).distance / 2).ceil();
    for (var i = 0; i <= steps; i++) {
      if (rect.contains(Offset.lerp(a, b, i / steps)!)) return true;
    }
    return false;
  }

  Rect _labelRect(String text, DiagramMark mark, Offset center) {
    final marked = mark != DiagramMark.none;
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: marked
            ? textStyle.copyWith(fontWeight: FontWeight.bold)
            : textStyle,
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    return Rect.fromCenter(
      center: center,
      width: tp.width + (marked ? 10 : 0),
      // Digits fill only the middle of their line.
      height: marked ? tp.height + 2 : tp.height * 0.7,
    );
  }

  Offset _offsetLabel(
    Offset a,
    Offset b,
    Offset c, {
    required Offset away,
    required double dist,
  }) {
    final centroid = Offset((a.dx + b.dx + c.dx) / 3, (a.dy + b.dy + c.dy) / 3);
    final away2centroid = centroid - away;
    final away2c = away2centroid / away2centroid.distance;
    return away - away2c * dist;
  }

  void _drawLabel(
    Canvas canvas,
    String text,
    Offset center, {
    DiagramMark mark = DiagramMark.none,
    Size? bounds,
    bool big = false,
  }) {
    final ink = markInk(mark);
    var style = textStyle;
    if (ink != null) {
      style = style.copyWith(color: ink, fontWeight: FontWeight.bold);
    }
    if (big) style = style.copyWith(fontSize: 16);
    const padX = 5.0;
    const padY = 1.0;
    var tp = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    // A caption wider than the picture is set smaller rather than cut off.
    final room = bounds == null ? null : bounds.width - 2 * padX;
    if (room != null && room > 0 && tp.width > room) {
      final fontSize = (style.fontSize ?? 14) * room / tp.width;
      tp = TextPainter(
        text: TextSpan(
          text: text,
          style: style.copyWith(fontSize: fontSize),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
    }
    var topLeft = Offset(center.dx - tp.width / 2, center.dy - tp.height / 2);
    if (ink != null && text.isNotEmpty) {
      // A marked label sits on a chip so it reads over an edge, and is
      // kept inside the picture.
      if (bounds != null) {
        topLeft = Offset(
          topLeft.dx.clamp(
            padX,
            math.max(padX, bounds.width - tp.width - padX),
          ),
          topLeft.dy.clamp(
            padY,
            math.max(padY, bounds.height - tp.height - padY),
          ),
        );
      }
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
  bool shouldRepaint(_TrianglePainter old) =>
      old.spec != spec ||
      old.edgeColor != edgeColor ||
      old.dashColor != dashColor;
}
