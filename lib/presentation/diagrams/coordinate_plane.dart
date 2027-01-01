import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/presentation/theme/walkthrough_colors.dart';

/// Renders a [CoordinatePlaneSpec] as a grid with labelled axes and a set
/// of marked, optionally-lettered points. Used by `plot_*_quadrant`,
/// `read_first_quadrant`, and (later) transformations / graph generators.
///
/// [cellSize] is the *requested* pixel size of each grid cell. The widget
/// shrinks below this value to fit the available width when the parent
/// constraint is narrower than the natural size — important for the
/// `[-8, 8]` grid (17 cells × 24 px = 408 px, which exceeds typical
/// phone widths). It never grows beyond the requested size.
class CoordinatePlane extends StatelessWidget {
  const CoordinatePlane({required this.spec, this.cellSize = 24, super.key});

  final CoordinatePlaneSpec spec;
  final double cellSize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const gutter = 24.0;
    final cols = spec.maxX - spec.minX;
    final rows = spec.maxY - spec.minY;
    return LayoutBuilder(
      builder: (context, constraints) {
        // Auto-shrink cellSize when the parent is narrower than the
        // natural grid size. Never grow beyond the requested cellSize.
        var effective = cellSize;
        if (constraints.maxWidth.isFinite) {
          final perCell = (constraints.maxWidth - 2 * gutter) / cols;
          if (perCell > 0) effective = math.min(effective, perCell);
        }
        final width = cols * effective;
        final height = rows * effective;
        return SizedBox(
          width: width + 2 * gutter,
          height: height + 2 * gutter,
          child: CustomPaint(
            painter: _CoordinatePlanePainter(
              spec: spec,
              cellSize: effective,
              gutter: gutter,
              gridColor: theme.colorScheme.outlineVariant,
              axisColor: theme.colorScheme.onSurface,
              pointColor: theme.colorScheme.primary,
              haloColor: theme.colorScheme.surface,
              solidLineColor: theme.colorScheme.primary,
              dashedLineColor: theme.colorScheme.tertiary,
              labelStyle:
                  theme.textTheme.labelSmall ?? const TextStyle(fontSize: 11),
              pointLabelStyle:
                  (theme.textTheme.labelMedium ?? const TextStyle(fontSize: 13))
                      .copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
            ),
          ),
        );
      },
    );
  }
}

class _CoordinatePlanePainter extends CustomPainter {
  _CoordinatePlanePainter({
    required this.spec,
    required this.cellSize,
    required this.gutter,
    required this.gridColor,
    required this.axisColor,
    required this.pointColor,
    required this.haloColor,
    required this.solidLineColor,
    required this.dashedLineColor,
    required this.labelStyle,
    required this.pointLabelStyle,
  });

  final CoordinatePlaneSpec spec;
  final double cellSize;
  final double gutter;
  final Color gridColor;
  final Color axisColor;
  final Color pointColor;
  final Color haloColor;
  final Color solidLineColor;
  final Color dashedLineColor;
  final TextStyle labelStyle;
  final TextStyle pointLabelStyle;

  // Pixel coordinate of a grid (x, y) value. (minX, minY) sits at the
  // bottom-left of the drawable area; y is flipped because Flutter's
  // y axis points down.
  Offset _pixel(num x, num y) {
    final px = gutter + (x - spec.minX) * cellSize;
    final py = gutter + (spec.maxY - y) * cellSize;
    return Offset(px, py);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    final axisPaint = Paint()
      ..color = axisColor
      ..strokeWidth = 1.6;

    // Grid lines parallel to the y axis (vertical), one per integer x.
    for (var x = spec.minX; x <= spec.maxX; x++) {
      canvas.drawLine(_pixel(x, spec.minY), _pixel(x, spec.maxY), gridPaint);
    }
    // Grid lines parallel to the x axis (horizontal), one per integer y.
    for (var y = spec.minY; y <= spec.maxY; y++) {
      canvas.drawLine(_pixel(spec.minX, y), _pixel(spec.maxX, y), gridPaint);
    }
    // Bold the axes whenever 0 falls inside the visible range.
    if (spec.minX <= 0 && 0 <= spec.maxX) {
      canvas.drawLine(_pixel(0, spec.minY), _pixel(0, spec.maxY), axisPaint);
    }
    if (spec.minY <= 0 && 0 <= spec.maxY) {
      canvas.drawLine(_pixel(spec.minX, 0), _pixel(spec.maxX, 0), axisPaint);
    }

    // Tick labels along x and y. Place x-labels below the bottom edge and
    // y-labels left of the left edge. Skip 0 on each axis to avoid label
    // collisions at the origin.
    for (var x = spec.minX; x <= spec.maxX; x++) {
      if (x == 0) continue;
      _drawLabel(canvas, '$x', _pixel(x, spec.minY) + const Offset(0, 10));
    }
    for (var y = spec.minY; y <= spec.maxY; y++) {
      if (y == 0) continue;
      _drawLabel(canvas, '$y', _pixel(spec.minX, y) + const Offset(-10, 0));
    }
    // Origin label "0" sits in the corner where both axes meet.
    if (spec.minX <= 0 && 0 <= spec.maxX && spec.minY <= 0 && 0 <= spec.maxY) {
      _drawLabel(canvas, '0', _pixel(0, 0) + const Offset(-8, 8));
    }

    // The polygon edges, lines and axes: what a walk-through label should
    // not sit on when it has the choice.
    final strokes = <(Offset, Offset)>[];

    // Polygons (drawn first, beneath lines and points). Each polygon is
    // auto-closed (last vertex → first).
    for (final poly in spec.polygons) {
      final path = Path();
      for (var i = 0; i < poly.vertices.length; i++) {
        final v = poly.vertices[i];
        final p = _pixel(v.x, v.y);
        if (i == 0) {
          path.moveTo(p.dx, p.dy);
        } else {
          path.lineTo(p.dx, p.dy);
        }
      }
      path.close();
      for (var i = 0; i < poly.vertices.length; i++) {
        final a = poly.vertices[i];
        final b = poly.vertices[(i + 1) % poly.vertices.length];
        strokes.add((_pixel(a.x, a.y), _pixel(b.x, b.y)));
      }
      switch (poly.style) {
        case CoordinatePlanePolygonStyle.solid:
          final fillPaint = Paint()
            ..color = solidLineColor.withValues(alpha: 0.18)
            ..style = PaintingStyle.fill;
          final strokePaint = Paint()
            ..color = solidLineColor
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2;
          canvas
            ..drawPath(path, fillPaint)
            ..drawPath(path, strokePaint);
        case CoordinatePlanePolygonStyle.dashed:
          // Draw each edge as a dashed segment (no fill).
          final paint = Paint()
            ..color = dashedLineColor
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2;
          for (var i = 0; i < poly.vertices.length; i++) {
            final a = poly.vertices[i];
            final b = poly.vertices[(i + 1) % poly.vertices.length];
            _drawDashed(canvas, _pixel(a.x, a.y), _pixel(b.x, b.y), paint);
          }
      }
    }

    // Lines (drawn beneath points so the dots stay on top). Extrapolate
    // each line to the visible plot rect by intersecting it with all
    // four sides and keeping the two intersections that fall inside.
    final plotRect = Rect.fromLTRB(
      _pixel(spec.minX, spec.maxY).dx,
      _pixel(spec.minX, spec.maxY).dy,
      _pixel(spec.maxX, spec.minY).dx,
      _pixel(spec.maxX, spec.minY).dy,
    );
    for (final line in spec.lines) {
      final visible = _clipLineToRect(line, plotRect);
      if (visible == null) continue;
      strokes.add(visible);
      final paint = Paint()
        ..color = line.style == CoordinatePlaneLineStyle.solid
            ? solidLineColor
            : dashedLineColor
        ..strokeWidth = 2.4;
      switch (line.style) {
        case CoordinatePlaneLineStyle.solid:
          canvas.drawLine(visible.$1, visible.$2, paint);
        case CoordinatePlaneLineStyle.dashed:
          _drawDashed(canvas, visible.$1, visible.$2, paint);
      }
    }

    // Walk-through state. Labels placed so far and the strokes and dots
    // they must keep clear of; only used while a walk-through is on the
    // plane, so a plain question draws exactly as before.
    final walking =
        spec.segments.isNotEmpty ||
        spec.points.any((p) => p.mark != DiagramMark.none);
    final taken = <Rect>[];
    // Every dot, with its ring when the step asks about it.
    final dots = [
      for (final p in spec.points)
        Rect.fromCircle(
          center: _pixel(p.x, p.y),
          radius: p.mark == DiagramMark.asking ? 14 : 6,
        ),
    ];
    final segmentLabelStyle = pointLabelStyle.copyWith(fontSize: 16);
    // Strokes as rows of small boxes (a slanted one has no useful
    // bounding box), plus the `0` at the origin.
    final soft = <Rect>[];
    if (walking) {
      final hasX = spec.minY <= 0 && 0 <= spec.maxY;
      final hasY = spec.minX <= 0 && 0 <= spec.maxX;
      if (hasX) strokes.add((_pixel(spec.minX, 0), _pixel(spec.maxX, 0)));
      if (hasY) strokes.add((_pixel(0, spec.minY), _pixel(0, spec.maxY)));
      if (hasX && hasY) {
        soft.add(
          Rect.fromCenter(
            center: _pixel(0, 0) + const Offset(-8, 8),
            width: 10,
            height: 12,
          ),
        );
      }
      for (final (a, b) in strokes) {
        final length = (b - a).distance;
        if (length < 1) continue;
        for (var d = 0.0; d <= length; d += 5) {
          soft.add(
            Rect.fromCircle(center: a + (b - a) * (d / length), radius: 1.5),
          );
        }
      }
    }
    // How bad a label at [r] is: on a dot, a walk-through stroke or
    // another label is far worse than on a line of the picture.
    double cost(Rect r, {int? ownDot}) {
      var c = 0.0;
      for (final t in taken) {
        if (r.overlaps(t)) c += 100;
      }
      for (final (j, dot) in dots.indexed) {
        if (j != ownDot && r.overlaps(dot)) c += 100;
      }
      for (final t in soft) {
        if (r.overlaps(t)) c += 3;
      }
      return c;
    }

    // The cheapest of [spots] (earlier ones win a tie), and whether it
    // still lies on a line of the picture and needs a plate behind it.
    (Offset, bool) best(Iterable<Offset> spots, Size box, {int? ownDot}) {
      Offset? pick;
      var least = double.infinity;
      for (final (i, o) in spots.indexed) {
        final c = cost((o & box).inflate(2), ownDot: ownDot) + i * 0.5;
        if (c < least) {
          least = c;
          pick = o;
        }
      }
      final onLine = soft.any((pick! & box).overlaps);
      return (pick, onLine);
    }

    // Walk-through segments (rise, run, a side, the way to a point): a
    // thick stroke, with its value (or `?`) beside it on a halo so it
    // reads over the grid.
    for (final seg in spec.segments) {
      if (seg.x1 == seg.x2 && seg.y1 == seg.y2) continue;
      final a = _pixel(seg.x1, seg.y1);
      final b = _pixel(seg.x2, seg.y2);
      canvas.drawLine(
        a,
        b,
        // Unmarked: a thin dark stroke, so it is not taken for the green
        // of something worked out.
        Paint()
          ..color = markStroke(seg.mark) ?? axisColor.withValues(alpha: 0.75)
          ..strokeWidth = seg.mark == DiagramMark.none ? 3 : 5
          ..strokeCap = StrokeCap.round,
      );
      // The stroke, as a row of small boxes (a slanted one has no useful
      // bounding box).
      final length = (b - a).distance;
      for (var d = 0.0; d <= length; d += 6) {
        taken.add(
          Rect.fromCircle(center: a + (b - a) * (d / length), radius: 2.5),
        );
      }
    }
    for (final seg in spec.segments) {
      final label = seg.label;
      if (label == null || (seg.x1 == seg.x2 && seg.y1 == seg.y2)) continue;
      final a = _pixel(seg.x1, seg.y1);
      final b = _pixel(seg.x2, seg.y2);
      final style = segmentLabelStyle.copyWith(
        color: markInk(seg.mark) ?? pointColor,
      );
      final tp = TextPainter(
        text: TextSpan(text: label, style: style),
        textDirection: TextDirection.ltr,
      )..layout();
      // The label's top-left corner when it sits beside the point [t] of
      // the way along the stretch, on its usual side or the other one.
      Offset spot(double t, {required bool usual}) {
        final at = a + (b - a) * t;
        if (seg.x1 == seg.x2) {
          // Beside a vertical stretch: right of it unless flipped.
          final right = usual != seg.labelFlipped;
          return Offset(
            right ? at.dx + 10 : at.dx - 10 - tp.width,
            at.dy - tp.height / 2,
          );
        }
        // Under a horizontal stretch unless flipped; above a slanted one.
        final slanted = seg.y1 != seg.y2;
        final above = usual == (slanted != seg.labelFlipped);
        return Offset(
          at.dx - tp.width / 2,
          (above ? at.dy - 14 : at.dy + 14) - tp.height / 2,
        );
      }

      // On the plot (a hair into the left gutter is fine), and not on the
      // tick labels under it.
      bool fits(Offset o) =>
          o.dx >= plotRect.left - 3 &&
          o.dx + tp.width <= size.width &&
          o.dy >= 0 &&
          o.dy + tp.height <= plotRect.bottom + 2;
      // The middle of the usual side, unless a dot or another label is
      // there or it leaves the plot: then the other side, then along.
      final spots = [
        spot(0.5, usual: true),
        spot(0.5, usual: false),
        spot(0.3, usual: true),
        spot(0.7, usual: true),
        spot(0.3, usual: false),
        spot(0.7, usual: false),
      ];
      final fitting = spots.where(fits).toList();
      final (topLeft, onLine) = best(
        fitting.isEmpty ? [spots.first] : fitting,
        tp.size,
      );
      if (onLine) _paintPlate(canvas, topLeft & tp.size);
      _paintHaloText(canvas, tp, label, style, topLeft);
      taken.add(topLeft & tp.size);
    }

    // Marked points. Draw the dot first; if the point has a label, render
    // it just above-right of the dot so it never overlaps the dot itself.
    final pointPaint = Paint()..color = pointColor;
    for (final (i, p) in spec.points.indexed) {
      final centre = _pixel(p.x, p.y);
      if (p.mark == DiagramMark.asking) {
        // Dashed guides down to the x axis and across to the y axis (or
        // the plot edge when 0 is off the grid), and a ring on the point.
        if (p.guides) {
          final guide = Paint()
            ..color = kStepAsking
            ..strokeWidth = 2.5;
          final ax = spec.minX <= 0 && 0 <= spec.maxX ? 0 : spec.minX;
          final ay = spec.minY <= 0 && 0 <= spec.maxY ? 0 : spec.minY;
          _drawDashed(canvas, centre, _pixel(p.x, ay), guide);
          _drawDashed(canvas, centre, _pixel(ax, p.y), guide);
        }
        canvas.drawCircle(
          centre,
          12,
          Paint()
            ..color = kStepAsking
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3,
        );
      }
      canvas.drawCircle(centre, 5, pointPaint);
      final label = p.label;
      if (label == null) continue;
      final style = p.mark == DiagramMark.none
          ? pointLabelStyle
          : pointLabelStyle.copyWith(
              fontSize: 15,
              color: markInk(p.mark),
            );
      if (!walking) {
        _drawTextStyled(
          canvas,
          label,
          centre + const Offset(8, -12),
          style,
          alignLeft: true,
        );
        continue;
      }
      // In a walk-through a label may be long (`A (2, 3)`) and shares the
      // plane with segment labels: take the first of four spots around
      // the dot that stays on the plot and clear of everything else.
      final tp = TextPainter(
        text: TextSpan(text: label, style: style),
        textDirection: TextDirection.ltr,
      )..layout();
      final up = centre.dy - 12 - tp.height / 2;
      final down = centre.dy + 12 - tp.height / 2;
      final spots = [
        Offset(centre.dx + 8, up),
        Offset(centre.dx - 8 - tp.width, up),
        Offset(centre.dx + 8, down),
        Offset(centre.dx - 8 - tp.width, down),
        Offset(centre.dx - tp.width / 2, up - 10),
        Offset(centre.dx - tp.width / 2, down + 10),
        Offset(centre.dx + 12, centre.dy - tp.height / 2),
        Offset(centre.dx - 12 - tp.width, centre.dy - tp.height / 2),
      ];
      bool onPlot(Offset o) =>
          o.dx >= plotRect.left &&
          o.dx + tp.width <= size.width &&
          o.dy >= 0 &&
          o.dy + tp.height <= plotRect.bottom + 2;
      final onPlotSpots = spots.where(onPlot).toList();
      final (topLeft, onLine) = best(
        onPlotSpots.isEmpty ? [spots.first] : onPlotSpots,
        tp.size,
        ownDot: i,
      );
      if (p.mark == DiagramMark.none) {
        tp.paint(canvas, topLeft);
      } else {
        if (onLine) _paintPlate(canvas, topLeft & tp.size);
        _paintHaloText(canvas, tp, label, style, topLeft);
      }
      taken.add(topLeft & tp.size);
    }
  }

  /// A surface-colored plate behind a walk-through label that has to sit
  /// on a line of the picture, so the line does not strike it through.
  void _paintPlate(Canvas canvas, Rect box) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(box.inflate(2), const Radius.circular(4)),
      Paint()..color = haloColor.withValues(alpha: 0.9),
    );
  }

  /// [text] at [topLeft] with a surface-colored halo behind it. [tp] is
  /// the already laid-out painter of the same text and style.
  void _paintHaloText(
    Canvas canvas,
    TextPainter tp,
    String text,
    TextStyle style,
    Offset topLeft,
  ) {
    final halo = style.copyWith(
      foreground: Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeJoin = StrokeJoin.round
        ..color = haloColor,
    );
    (TextPainter(
      text: TextSpan(text: text, style: halo),
      textDirection: TextDirection.ltr,
    )..layout()).paint(canvas, topLeft);
    tp.paint(canvas, topLeft);
  }

  void _drawLabel(Canvas canvas, String text, Offset centre) {
    _drawTextStyled(canvas, text, centre, labelStyle);
  }

  void _drawTextStyled(
    Canvas canvas,
    String text,
    Offset anchor,
    TextStyle style, {
    bool alignLeft = false,
  }) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    final dx = alignLeft ? anchor.dx : anchor.dx - tp.width / 2;
    final dy = anchor.dy - tp.height / 2;
    tp.paint(canvas, Offset(dx, dy));
  }

  /// Compute the two endpoints where [line] (an infinite line through
  /// two distinct points) crosses [rect]. Returns null if the line
  /// misses the rect entirely.
  (Offset, Offset)? _clipLineToRect(CoordinatePlaneLine line, Rect rect) {
    final p1 = _pixel(line.x1, line.y1);
    final p2 = _pixel(line.x2, line.y2);
    final dx = p2.dx - p1.dx;
    final dy = p2.dy - p1.dy;
    final hits = <Offset>[];

    bool inRect(double x, double y) =>
        x >= rect.left - 0.001 &&
        x <= rect.right + 0.001 &&
        y >= rect.top - 0.001 &&
        y <= rect.bottom + 0.001;

    void tryAdd(Offset o) {
      // De-dup near-corner intersections (a horizontal line through a
      // corner hits both a vertical and a horizontal edge at the same
      // pixel — keep only one).
      for (final existing in hits) {
        if ((existing - o).distance < 0.5) return;
      }
      hits.add(o);
    }

    // Vertical sides: solve x = rect.left and x = rect.right for t.
    if (dx.abs() > 1e-9) {
      for (final xEdge in <double>[rect.left, rect.right]) {
        final t = (xEdge - p1.dx) / dx;
        final y = p1.dy + t * dy;
        if (inRect(xEdge, y)) tryAdd(Offset(xEdge, y));
      }
    }
    // Horizontal sides: solve y = rect.top and y = rect.bottom for t.
    if (dy.abs() > 1e-9) {
      for (final yEdge in <double>[rect.top, rect.bottom]) {
        final t = (yEdge - p1.dy) / dy;
        final x = p1.dx + t * dx;
        if (inRect(x, yEdge)) tryAdd(Offset(x, yEdge));
      }
    }
    if (hits.length < 2) return null;
    return (hits.first, hits[1]);
  }

  /// Draw a dashed segment along the line from [a] to [b].
  void _drawDashed(Canvas canvas, Offset a, Offset b, Paint paint) {
    const dashLen = 6.0;
    const gapLen = 4.0;
    final total = (b - a).distance;
    if (total < 1) return;
    final dir = Offset((b.dx - a.dx) / total, (b.dy - a.dy) / total);
    var travelled = 0.0;
    var drawing = true;
    while (travelled < total) {
      final step = drawing ? dashLen : gapLen;
      final segEnd = travelled + step > total ? total : travelled + step;
      if (drawing) {
        canvas.drawLine(a + dir * travelled, a + dir * segEnd, paint);
      }
      travelled = segEnd;
      drawing = !drawing;
    }
  }

  @override
  bool shouldRepaint(_CoordinatePlanePainter old) =>
      old.spec != spec ||
      old.cellSize != cellSize ||
      old.gridColor != gridColor ||
      old.axisColor != axisColor ||
      old.pointColor != pointColor ||
      old.solidLineColor != solidLineColor ||
      old.dashedLineColor != dashedLineColor;
}
