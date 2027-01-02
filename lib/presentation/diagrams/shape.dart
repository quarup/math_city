import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/presentation/theme/walkthrough_colors.dart';

/// Renders a [ShapeSpec] as an outline figure. 2D polygons use a fixed
/// canonical orientation (the triangle apex on top, the rectangle wider
/// than tall, the trapezoid with the longer base down) so kids can
/// distinguish kinds at a glance. 3D solids are drawn as light wireframe
/// schematics — enough to recognize "cube" vs. "cylinder" but not
/// pretending to be photorealistic.
class Shape extends StatelessWidget {
  const Shape({required this.spec, this.size = 160, super.key});

  final ShapeSpec spec;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // A walk-through step draws small marks on the shape (a square in a
    // corner, a length on a side), so it gets the shape a third larger.
    final marked =
        spec.sideMarks.isNotEmpty ||
        spec.sideLabels.isNotEmpty ||
        spec.cornerMarks.isNotEmpty ||
        spec.folds.isNotEmpty ||
        spec.outlineMark != DiagramMark.none ||
        spec.faceMark != DiagramMark.none ||
        spec.pieceMark != DiagramMark.none ||
        spec.sliceMark != DiagramMark.none;
    final size = this.size * (marked ? _markedScale : 1);
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _ShapePainter(
          spec: spec,
          edgeColor: theme.colorScheme.onSurface,
          fillColor: theme.colorScheme.primary.withValues(alpha: 0.12),
          labelStyle:
              theme.textTheme.labelMedium ?? const TextStyle(fontSize: 12),
        ),
      ),
    );
  }
}

/// How much larger a shape with walk-through marks is drawn.
const double _markedScale = 4 / 3;

class _ShapePainter extends CustomPainter {
  _ShapePainter({
    required this.spec,
    required this.edgeColor,
    required this.fillColor,
    required this.labelStyle,
  });

  final ShapeSpec spec;
  final Color edgeColor;
  final Color fillColor;
  final TextStyle labelStyle;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = edgeColor
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()
      ..color = fillColor
      ..style = PaintingStyle.fill;
    final pad = size.shortestSide * 0.12;
    final box = Rect.fromLTWH(
      pad,
      pad,
      size.width - 2 * pad,
      size.height - 2 * pad,
    );

    final pts = _vertices(box);
    if (pts != null) {
      _drawPolygon(canvas, pts, fill, stroke);
    } else {
      switch (spec.kind) {
        case ShapeKind.circle:
          _drawCircle(canvas, box, fill, stroke);
        case ShapeKind.cube:
          _drawCube(canvas, box, fill, stroke);
        case ShapeKind.sphere:
          _drawSphere(canvas, box, fill, stroke);
        case ShapeKind.cylinder:
          _drawCylinder(canvas, box, fill, stroke);
        case ShapeKind.cone:
          _drawCone(canvas, box, fill, stroke);
        // The polygons, drawn above.
        case ShapeKind.triangleRight:
        case ShapeKind.triangleEquilateral:
        case ShapeKind.triangleIsosceles:
        case ShapeKind.triangleScalene:
        case ShapeKind.square:
        case ShapeKind.rectangle:
        case ShapeKind.parallelogram:
        case ShapeKind.rhombus:
        case ShapeKind.trapezoid:
        case ShapeKind.pentagon:
        case ShapeKind.hexagon:
        case ShapeKind.octagon:
          break;
      }
    }

    if (spec.label != null) {
      _drawLabel(canvas, spec.label!, Offset(size.width / 2, size.height - 6));
    }
  }

  // ── 2D ────────────────────────────────────────────────────────────────

  void _drawCircle(Canvas c, Rect box, Paint fill, Paint stroke) {
    final r = box.shortestSide / 2;
    c
      ..drawCircle(box.center, r, fill)
      ..drawCircle(box.center, r, stroke);
    final color = markStroke(spec.outlineMark);
    if (color != null) c.drawCircle(box.center, r, _markPaint(color));
  }

  /// The corners of a polygon kind, in the order documented on
  /// [ShapeSpec]; null for the circle and the solids. Each kind is drawn
  /// so that it is only what its name says: the rhombus has no right
  /// angles, the parallelogram's sides are not all equal, the scalene and
  /// right triangles have no two equal sides.
  List<Offset>? _vertices(Rect box) {
    final w = box.width;
    final h = box.height;
    final c = box.center;
    switch (spec.kind) {
      case ShapeKind.triangleRight:
        // Right angle at the bottom-left; legs 10 : 7.
        final half = w * 0.35;
        return [
          Offset(box.left, c.dy + half),
          Offset(box.right, c.dy + half),
          Offset(box.left, c.dy - half),
        ];
      case ShapeKind.triangleEquilateral:
        // Apex on top. Base width fills the box; height = base · √3/2.
        final height = w * math.sqrt(3) / 2;
        final dy = (h - height) / 2;
        return [
          Offset(box.left, box.bottom - dy),
          Offset(box.right, box.bottom - dy),
          Offset(c.dx, box.bottom - dy - height),
        ];
      case ShapeKind.triangleIsosceles:
        // Taller than equilateral so kids see "narrow isosceles".
        return [
          Offset(box.left + w * 0.15, box.bottom),
          Offset(box.right - w * 0.15, box.bottom),
          Offset(c.dx, box.top),
        ];
      case ShapeKind.triangleScalene:
        // Lopsided on purpose: sides about 10 : 11 : 8.
        return [
          Offset(box.left, box.bottom - h * 0.12),
          Offset(box.right, box.bottom - h * 0.12),
          Offset(box.left + w * 0.2, box.top + h * 0.13),
        ];
      case ShapeKind.square:
        if (spec.cornerUp) return _regular(box, 4, rotateDeg: -90);
        // Force aspect ratio 1:1 so kids see a true square.
        final side = box.shortestSide;
        return _corners(Rect.fromCenter(center: c, width: side, height: side));
      case ShapeKind.rectangle:
        // Visibly wider than tall (5:3) — or exactly 2:1 when cut in half,
        // so each half is a true square.
        final height = w * (spec.showHalvingCut ? 0.5 : 0.6);
        return _corners(Rect.fromCenter(center: c, width: w, height: height));
      case ShapeKind.parallelogram:
        // Sides 4 : 3, leaning at about 63°.
        final slant = w * 0.25;
        final half = w * 0.25;
        return [
          Offset(box.left + slant, c.dy - half),
          Offset(box.right, c.dy - half),
          Offset(box.right - slant, c.dy + half),
          Offset(box.left, c.dy + half),
        ];
      case ShapeKind.rhombus:
        // A tall diamond (corners of about 62° and 118°), not a square
        // standing on its corner.
        final halfWidth = w * 0.3;
        return [
          Offset(c.dx, box.top),
          Offset(c.dx + halfWidth, c.dy),
          Offset(c.dx, box.bottom),
          Offset(c.dx - halfWidth, c.dy),
        ];
      case ShapeKind.trapezoid:
        // Longer base on the bottom; top and legs 3, base 5.
        final inset = w * 0.2;
        final half = w * 0.283;
        return [
          Offset(box.left + inset, c.dy - half),
          Offset(box.right - inset, c.dy - half),
          Offset(box.right, c.dy + half),
          Offset(box.left, c.dy + half),
        ];
      case ShapeKind.pentagon:
        return _regular(box, 5, rotateDeg: -90);
      case ShapeKind.hexagon:
        return _regular(box, 6, rotateDeg: -90);
      case ShapeKind.octagon:
        return _regular(
          box,
          8,
          rotateDeg: spec.cornerUp ? -90 : -90 - 360 / 16,
        );
      case ShapeKind.circle:
      case ShapeKind.cube:
      case ShapeKind.sphere:
      case ShapeKind.cylinder:
      case ShapeKind.cone:
        return null;
    }
  }

  List<Offset> _corners(Rect r) => [
    r.topLeft,
    r.topRight,
    r.bottomRight,
    r.bottomLeft,
  ];

  List<Offset> _regular(Rect box, int n, {required double rotateDeg}) {
    final r = box.shortestSide / 2;
    return [
      for (var i = 0; i < n; i++)
        box.center +
            Offset.fromDirection((rotateDeg + i * 360 / n) * math.pi / 180, r),
    ];
  }

  void _drawPolygon(Canvas c, List<Offset> pts, Paint fill, Paint stroke) {
    final p = Path()..addPolygon(pts, true);
    c.drawPath(p, fill);
    for (final fold in spec.folds) {
      if (fold.showFolded) _drawFoldedHalf(c, pts, fold);
    }
    c.drawPath(p, stroke);
    _drawPieceMark(c, pts);
    if (spec.showRightAngleMark && spec.kind == ShapeKind.triangleRight) {
      const m = 14.0;
      final s = Path()
        ..moveTo(pts[0].dx + m, pts[0].dy)
        ..lineTo(pts[0].dx + m, pts[0].dy - m)
        ..lineTo(pts[0].dx, pts[0].dy - m);
      c.drawPath(s, stroke);
    }
    if (spec.showHalvingCut) {
      switch (spec.kind) {
        case ShapeKind.square || ShapeKind.rhombus:
          _drawDashed(c, pts[3], pts[1], edgeColor);
        case ShapeKind.rectangle:
          _drawDashed(
            c,
            (pts[0] + pts[1]) / 2,
            (pts[3] + pts[2]) / 2,
            edgeColor,
          );
        case ShapeKind.hexagon:
          _drawDashed(c, pts[0], pts[3], edgeColor);
        // No other shape is ever cut.
        // ignore: no_default_cases
        default:
          break;
      }
    }
    _drawMarks(c, pts);
  }

  /// One piece of a shape cut in two (see [ShapeSpec.pieceMark]).
  void _drawPieceMark(Canvas c, List<Offset> pts) {
    final color = markStroke(spec.pieceMark);
    if (color == null) return;
    final piece = switch (spec.kind) {
      ShapeKind.square || ShapeKind.rhombus => [pts[0], pts[1], pts[3]],
      ShapeKind.rectangle => [
        pts[0],
        (pts[0] + pts[1]) / 2,
        (pts[3] + pts[2]) / 2,
        pts[3],
      ],
      ShapeKind.hexagon => pts.sublist(0, 4),
      // No other shape is ever cut.
      _ => null,
    };
    if (piece == null) return;
    final path = Path()..addPolygon(piece, true);
    c.drawPath(path, _wash(spec.pieceMark));
    // The cut stays dashed: only the piece's own edges are solid.
    for (var i = 0; i < piece.length; i++) {
      final a = piece[i];
      final b = piece[(i + 1) % piece.length];
      final isCut = spec.kind == ShapeKind.rectangle
          ? i == 1
          : spec.kind == ShapeKind.hexagon
          ? i == 3
          : i == 1;
      if (!isCut) c.drawLine(a, b, _markPaint(color));
    }
  }

  /// The flat cut of a solid sliced across its middle
  /// (see [ShapeSpec.sliceMark]): an ellipse, or the cube's slanted square.
  void _drawSlice(Canvas c, Path cut) {
    final color = markStroke(spec.sliceMark);
    if (color == null) return;
    c
      ..drawPath(cut, _wash(spec.sliceMark))
      ..drawPath(cut, _markPaint(color));
  }

  /// A dashed line from [a] to [b]: where the shape is cut in two, or a
  /// fold line.
  void _drawDashed(Canvas c, Offset a, Offset b, Color color) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    const dash = 7.0;
    const gap = 5.0;
    final len = (b - a).distance;
    final dir = (b - a) / len;
    for (var d = 0.0; d < len; d += dash + gap) {
      c.drawLine(a + dir * d, a + dir * math.min(d + dash, len), paint);
    }
  }

  // ── Walk-through marks ────────────────────────────────────────────────

  Paint _markPaint(Color color) => Paint()
    ..color = color
    ..strokeWidth = 4.5
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  /// Point [k] of the outline: corner `k / 2`, or the middle of a side.
  Offset _outlinePoint(List<Offset> pts, int k) {
    final n = pts.length;
    final a = pts[(k ~/ 2) % n];
    return k.isEven ? a : (a + pts[(k ~/ 2 + 1) % n]) / 2;
  }

  /// One half of the shape folded over [fold] onto the other: the shape
  /// mirrored in the line, cut off at the line. It covers the other half
  /// exactly when the fold is a line of symmetry and sticks out otherwise.
  void _drawFoldedHalf(Canvas c, List<Offset> pts, ShapeFold fold) {
    final a = _outlinePoint(pts, fold.from);
    final b = _outlinePoint(pts, fold.to);
    final d = (b - a) / (b - a).distance;
    final normal = Offset(-d.dy, d.dx);
    Offset mirrored(Offset p) {
      final along = (p - a).dx * d.dx + (p - a).dy * d.dy;
      return (a + d * along) * 2 - p;
    }

    const far = 1000.0;
    final side = Path()
      ..addPolygon([
        a - d * far,
        a + d * far,
        a + d * far + normal * far,
        a - d * far + normal * far,
      ], true);
    final flap = Path()..addPolygon([for (final p in pts) mirrored(p)], true);
    c
      ..save()
      ..clipPath(side)
      ..drawPath(flap, Paint()..color = kStepAsking.withValues(alpha: 0.35))
      ..drawPath(
        flap,
        Paint()
          ..color = kStepAsking
          ..strokeWidth = 2.5
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round,
      )
      ..restore();
  }

  void _drawMarks(Canvas c, List<Offset> pts) {
    final n = pts.length;
    final center = pts.reduce((a, b) => a + b) / n.toDouble();

    for (final fold in spec.folds) {
      final a = _outlinePoint(pts, fold.from);
      final b = _outlinePoint(pts, fold.to);
      final d = (b - a) / (b - a).distance;
      // A little past the outline on both ends, so it reads as a line
      // across the shape and not as part of it.
      _drawDashed(
        c,
        a - d * 9,
        b + d * 9,
        markStroke(fold.mark) ?? edgeColor,
      );
      final label = fold.label;
      if (label != null) {
        _drawMarkText(c, label, a - d * 19, markInk(fold.mark) ?? edgeColor);
      }
    }

    for (var i = 0; i < n && i < spec.sideMarks.length; i++) {
      final color = markStroke(spec.sideMarks[i]);
      if (color != null) {
        c.drawLine(pts[i], pts[(i + 1) % n], _markPaint(color));
      }
    }

    for (var i = 0; i < n && i < spec.cornerMarks.length; i++) {
      if (spec.cornerMarks[i] == DiagramMark.none) continue;
      _drawCorner(
        c,
        pts[i],
        pts[(i + 1) % n],
        pts[(i + n - 1) % n],
        spec.cornerMarks[i],
      );
    }

    for (var i = 0; i < n && i < spec.sideLabels.length; i++) {
      final text = spec.sideLabels[i];
      if (text == null) continue;
      final a = pts[i];
      final b = pts[(i + 1) % n];
      final mid = (a + b) / 2;
      final d = (b - a) / (b - a).distance;
      var out = Offset(-d.dy, d.dx);
      if ((mid - center).dx * out.dx + (mid - center).dy * out.dy < 0) {
        out = -out;
      }
      final mark = i < spec.sideMarks.length
          ? spec.sideMarks[i]
          : DiagramMark.none;
      _drawMarkText(c, text, mid + out * 14, markInk(mark) ?? edgeColor);
    }
  }

  /// A count or a length written by a walk-through, centered on [at].
  void _drawMarkText(Canvas c, String text, Offset at, Color color) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: labelStyle.copyWith(
          fontSize: 16,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(c, at - Offset(tp.width / 2, tp.height / 2));
  }

  /// The mark in the corner at [v], between the sides toward [next] and
  /// [prev]. Asking: a square corner laid along one side, which lines up
  /// with the other side only when the angle is a right angle. Worked: the
  /// right-angle square, or an arc for any other angle.
  void _drawCorner(
    Canvas c,
    Offset v,
    Offset next,
    Offset prev,
    DiagramMark mark,
  ) {
    const m = 20.0;
    final u1 = (next - v) / (next - v).distance;
    final u2 = (prev - v) / (prev - v).distance;
    final dot = u1.dx * u2.dx + u1.dy * u2.dy;
    final isRight = dot.abs() < 0.02;
    final asking = mark == DiagramMark.asking;
    final line = Paint()
      ..color = markStroke(mark)!
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round;
    if (!asking && !isRight) {
      final cross = u1.dx * u2.dy - u1.dy * u2.dx;
      c.drawArc(
        Rect.fromCircle(center: v, radius: m),
        math.atan2(u1.dy, u1.dx),
        math.atan2(cross, dot),
        false,
        line,
      );
      return;
    }
    // Lay the square along the side that is closer to level or upright.
    double level(Offset u) => math.max(u.dx.abs(), u.dy.abs());
    final along = level(u1) >= level(u2) ? u1 : u2;
    final other = identical(along, u1) ? u2 : u1;
    var up = Offset(-along.dy, along.dx);
    if (up.dx * other.dx + up.dy * other.dy < 0) up = -up;
    final square = Path()
      ..addPolygon([
        v,
        v + along * m,
        v + along * m + up * m,
        v + up * m,
      ], true);
    c
      // See-through, so a side that cuts across the square still shows.
      ..drawPath(square, Paint()..color = line.color.withValues(alpha: 0.25))
      ..drawPath(square, line);
  }

  // ── 3D — schematic ─────────────────────────────────────────────────────

  void _drawCube(Canvas c, Rect box, Paint fill, Paint stroke) {
    final s = box.shortestSide * 0.66;
    final off = s * 0.32;
    final tl = Offset(
      box.center.dx - s / 2 - off / 2,
      box.center.dy - s / 2 + off / 2,
    );
    final tr = tl + Offset(s, 0);
    final bl = tl + Offset(0, s);
    final br = tl + Offset(s, s);
    final tlBack = tl + Offset(off, -off);
    final trBack = tr + Offset(off, -off);
    final brBack = br + Offset(off, -off);

    // Front face.
    final front = Path()
      ..moveTo(tl.dx, tl.dy)
      ..lineTo(tr.dx, tr.dy)
      ..lineTo(br.dx, br.dy)
      ..lineTo(bl.dx, bl.dy)
      ..close();
    c
      ..drawPath(front, fill)
      ..drawPath(front, stroke);

    // Top face.
    final top = Path()
      ..moveTo(tl.dx, tl.dy)
      ..lineTo(tlBack.dx, tlBack.dy)
      ..lineTo(trBack.dx, trBack.dy)
      ..lineTo(tr.dx, tr.dy)
      ..close();
    c
      ..drawPath(top, fill)
      ..drawPath(top, stroke);

    // Right face.
    final right = Path()
      ..moveTo(tr.dx, tr.dy)
      ..lineTo(trBack.dx, trBack.dy)
      ..lineTo(brBack.dx, brBack.dy)
      ..lineTo(br.dx, br.dy)
      ..close();
    c
      ..drawPath(right, fill)
      ..drawPath(right, stroke);

    final color = markStroke(spec.faceMark);
    if (color != null) {
      c
        ..drawPath(front, _faceFill)
        ..drawPath(front, _markPaint(color));
    }
    final half = Offset(0, s / 2);
    _drawSlice(
      c,
      Path()..addPolygon([
        tl + half,
        tr + half,
        trBack + half,
        tlBack + half,
      ], true),
    );
  }

  /// The wash over a marked flat face.
  Paint get _faceFill => _wash(spec.faceMark);

  Paint _wash(DiagramMark mark) => Paint()
    ..color = mark == DiagramMark.asking ? kStepAskingSoft : kStepWorkedSoft;

  void _drawSphere(Canvas c, Rect box, Paint fill, Paint stroke) {
    final r = box.shortestSide / 2;
    c
      ..drawCircle(box.center, r, fill)
      ..drawCircle(box.center, r, stroke);
    // Equator ellipse (dashed look approximated as a thin line).
    final ellipse = Rect.fromCenter(
      center: box.center,
      width: r * 2,
      height: r * 0.6,
    );
    c.drawArc(ellipse, 0, 2 * math.pi, false, stroke);
    _drawSlice(c, Path()..addOval(ellipse));
    final color = markStroke(spec.outlineMark);
    if (color != null) c.drawCircle(box.center, r, _markPaint(color));
  }

  void _drawCylinder(Canvas c, Rect box, Paint fill, Paint stroke) {
    final w = box.width * 0.66;
    final h = box.height * 0.85;
    final topY = box.center.dy - h / 2;
    final botY = box.center.dy + h / 2;
    final left = box.center.dx - w / 2;
    final right = box.center.dx + w / 2;
    final ellipseH = w * 0.28;

    // Body fill.
    final body = Path()
      ..moveTo(left, topY)
      ..lineTo(left, botY)
      ..lineTo(right, botY)
      ..lineTo(right, topY)
      ..close();

    // Body fill + side walls.
    c
      ..drawPath(body, fill)
      ..drawLine(Offset(left, topY), Offset(left, botY), stroke)
      ..drawLine(Offset(right, topY), Offset(right, botY), stroke);

    // Top ellipse (full).
    final topEllipse = Rect.fromCenter(
      center: Offset(box.center.dx, topY),
      width: w,
      height: ellipseH,
    );
    c
      ..drawOval(topEllipse, fill)
      ..drawOval(topEllipse, stroke);

    // Bottom ellipse (front half — solid; back half — same stroke for
    // schematic clarity).
    final botEllipse = Rect.fromCenter(
      center: Offset(box.center.dx, botY),
      width: w,
      height: ellipseH,
    );
    c.drawArc(botEllipse, 0, math.pi, false, stroke);

    final color = markStroke(spec.faceMark);
    if (color != null) {
      c
        ..drawOval(topEllipse, _faceFill)
        ..drawOval(topEllipse, _markPaint(color))
        ..drawOval(botEllipse, _faceFill)
        ..drawOval(botEllipse, _markPaint(color));
    }
    _drawSlice(
      c,
      Path()..addOval(
        Rect.fromCenter(center: box.center, width: w, height: ellipseH),
      ),
    );
  }

  void _drawCone(Canvas c, Rect box, Paint fill, Paint stroke) {
    final w = box.width * 0.72;
    final h = box.height * 0.86;
    final apex = Offset(box.center.dx, box.center.dy - h / 2);
    final baseY = box.center.dy + h / 2;
    final left = Offset(box.center.dx - w / 2, baseY);
    final right = Offset(box.center.dx + w / 2, baseY);
    final ellipseH = w * 0.28;

    // Triangular fill.
    final body = Path()
      ..moveTo(apex.dx, apex.dy)
      ..lineTo(left.dx, left.dy)
      ..lineTo(right.dx, right.dy)
      ..close();
    c
      ..drawPath(body, fill)
      ..drawLine(apex, left, stroke)
      ..drawLine(apex, right, stroke);

    // Base ellipse.
    final baseEllipse = Rect.fromCenter(
      center: Offset(box.center.dx, baseY),
      width: w,
      height: ellipseH,
    );
    c
      ..drawOval(baseEllipse, fill)
      ..drawOval(baseEllipse, stroke);

    final color = markStroke(spec.faceMark);
    if (color != null) {
      c
        ..drawOval(baseEllipse, _faceFill)
        ..drawOval(baseEllipse, _markPaint(color));
    }
    // Halfway up, where the cone is half as wide.
    _drawSlice(
      c,
      Path()..addOval(
        Rect.fromCenter(
          center: box.center,
          width: w / 2,
          height: ellipseH / 2,
        ),
      ),
    );
  }

  // ── helpers ────────────────────────────────────────────────────────────

  void _drawLabel(Canvas canvas, String text, Offset pos) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: labelStyle),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(pos.dx - tp.width / 2, pos.dy - tp.height));
  }

  @override
  bool shouldRepaint(_ShapePainter old) =>
      old.spec != spec ||
      old.edgeColor != edgeColor ||
      old.fillColor != fillColor;
}
