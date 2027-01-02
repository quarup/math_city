import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/presentation/diagrams/picture_graph.dart';
import 'package:math_city/presentation/theme/walkthrough_colors.dart';

/// Renders a [CoordinatePlaneSpec] as a grid with labelled axes and a set
/// of marked, optionally-lettered points. Used by `plot_*_quadrant`,
/// `read_first_quadrant`, and (later) transformations / graph generators.
///
/// The grid takes the space it is offered: the full width, and the height
/// of [room] when the caller knows it. Without a [room] it is laid out at
/// a natural size of about [cellSize] per cell. Numbers and letters keep
/// their size; where the cells get too small for a number each, every
/// second one is written.
class CoordinatePlane extends StatelessWidget {
  const CoordinatePlane({
    required this.spec,
    this.cellSize = 24,
    this.room,
    super.key,
  });

  final CoordinatePlaneSpec spec;
  final double cellSize;

  /// The space the plane may fill, if known.
  final Size? room;

  /// Space around the grid: numbers left and below, a little air (and the
  /// axis names) right and above.
  static const _margins = EdgeInsets.fromLTRB(28, 18, 20, 24);

  /// The plot is at least this long on its longer side without a [room].
  static const double _naturalSide = 260;

  /// Limits of a cell when there is a [room]. Below the smaller one the
  /// caller scales the whole picture down instead.
  static const double _smallestCell = 11;
  static const double _largestCell = 52;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cols = spec.maxX - spec.minX;
    final rows = spec.maxY - spec.minY;
    final footer = spec.footer;
    final space = room;
    final plane = LayoutBuilder(
      builder: (context, constraints) {
        var effective = space == null
            ? math.max(cellSize, _naturalSide / math.max(cols, rows))
            : ((space.height -
                          _margins.vertical -
                          (footer.isEmpty ? 0 : DiagramFooter.height)) /
                      rows)
                  .clamp(_smallestCell, _largestCell);
        if (constraints.maxWidth.isFinite) {
          final perCell = (constraints.maxWidth - _margins.horizontal) / cols;
          if (perCell > 0) effective = math.min(effective, perCell);
        }
        return SizedBox(
          width: cols * effective + _margins.horizontal,
          height: rows * effective + _margins.vertical,
          child: CustomPaint(
            painter: _CoordinatePlanePainter(
              spec: spec,
              cellSize: effective,
              origin: _margins.topLeft,
              gridColor: theme.colorScheme.outlineVariant,
              axisColor: theme.colorScheme.onSurface,
              pointColor: theme.colorScheme.primary,
              haloColor: theme.colorScheme.surface,
              solidLineColor: theme.colorScheme.primary,
              dashedLineColor: theme.colorScheme.tertiary,
              labelStyle: (theme.textTheme.labelSmall ?? const TextStyle())
                  .copyWith(fontSize: 13, letterSpacing: 0),
              pointLabelStyle:
                  (theme.textTheme.labelMedium ?? const TextStyle()).copyWith(
                    fontSize: 16,
                    // The label's box is its letters: room around it is
                    // what the placing below is about.
                    height: 1.1,
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
            ),
          ),
        );
      },
    );
    if (footer.isEmpty) return plane;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        plane,
        DiagramFooter(text: footer, mark: spec.footerMark),
      ],
    );
  }
}

/// [n] with a true minus sign, as an axis number.
String signedNumber(int n) => n < 0 ? '\u2212${-n}' : '$n';

class _CoordinatePlanePainter extends CustomPainter {
  _CoordinatePlanePainter({
    required this.spec,
    required this.cellSize,
    required this.origin,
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

  /// Where the plot's top-left corner is.
  final Offset origin;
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
    final px = origin.dx + (x - spec.minX) * cellSize;
    final py = origin.dy + (spec.maxY - y) * cellSize;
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

    // Numbers along x (under the bottom edge) and y (left of the left
    // edge), without 0: that one is at the origin. Where cells are small
    // the numbers shrink a little, then only every second one is written.
    final widest = [
      for (final n in [spec.minX, spec.maxX])
        _layout(signedNumber(n), labelStyle).width,
    ].reduce(math.max);
    final shrink = (cellSize / (widest + 5)).clamp(0.78, 1.0);
    final tickStyle = labelStyle.copyWith(
      fontSize: (labelStyle.fontSize ?? 13) * shrink,
      height: 1,
    );
    final xStep = widest * shrink + 3 > cellSize ? 2 : 1;
    final yStep = (tickStyle.fontSize ?? 13) > cellSize ? 2 : 1;
    for (var x = spec.minX; x <= spec.maxX; x++) {
      if (x == 0 || x % xStep != 0) continue;
      _drawTextStyled(
        canvas,
        signedNumber(x),
        _pixel(x, spec.minY) + const Offset(0, 12),
        tickStyle,
      );
    }
    for (var y = spec.minY; y <= spec.maxY; y++) {
      if (y == 0 || y % yStep != 0) continue;
      final tp = _layout(signedNumber(y), tickStyle);
      tp.paint(
        canvas,
        _pixel(spec.minX, y) + Offset(-6 - tp.width, -tp.height / 2),
      );
    }
    final hasX = spec.minY <= 0 && 0 <= spec.maxY;
    final hasY = spec.minX <= 0 && 0 <= spec.maxX;
    if (spec.axisNames) {
      final nameStyle = pointLabelStyle.copyWith(color: axisColor);
      _drawTextStyled(
        canvas,
        'x',
        _pixel(spec.maxX, hasX ? 0 : spec.minY) + const Offset(12, -4),
        nameStyle,
      );
      _drawTextStyled(
        canvas,
        'y',
        _pixel(hasY ? 0 : spec.minX, spec.maxY) + const Offset(11, -8),
        nameStyle,
      );
    }

    // The polygon edges, lines and axes: what a walk-through label should
    // not sit on when it has the choice.
    final strokes = <(Offset, Offset)>[];
    final insides = <Path>[];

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
      insides.add(path);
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

    // Labels placed so far and the strokes and dots they must keep clear
    // of.
    final taken = <Rect>[];
    final words = <Rect>[];
    // Every dot, with its ring when the step asks about it.
    final dots = [
      for (final p in spec.points)
        Rect.fromCircle(
          center: _pixel(p.x, p.y),
          radius: p.mark == DiagramMark.asking ? 14 : 6,
        ),
    ];
    final segmentLabelStyle = pointLabelStyle;
    // Strokes as rows of small boxes (a slanted one has no useful
    // bounding box).
    final soft = <Rect>[];
    void soften((Offset, Offset) stroke) {
      final (a, b) = stroke;
      final length = (b - a).distance;
      if (length < 1) return;
      for (var d = 0.0; d <= length; d += 5) {
        soft.add(
          Rect.fromCircle(center: a + (b - a) * (d / length), radius: 1.5),
        );
      }
    }

    strokes.forEach(soften);
    for (final seg in spec.segments) {
      soften((_pixel(seg.x1, seg.y1), _pixel(seg.x2, seg.y2)));
    }
    // The `0` goes in the corner under and left of the origin, or in
    // another one when something is drawn there. When the origin is the
    // corner of the plot it stands outside, clear of everything.
    if (hasX && hasY) {
      final tp = _layout('0', tickStyle);
      const d = 9.0;
      Rect? zero;
      var least = 1 << 20;
      for (final o in const [
        Offset(-d, d),
        Offset(d, d),
        Offset(-d, -d),
        Offset(d, -d),
      ]) {
        final box = Rect.fromCenter(
          center: _pixel(0, 0) + o,
          width: tp.width,
          height: tp.height,
        );
        final hits =
            soft.where(box.inflate(1).overlaps).length +
            3 * dots.where(box.overlaps).length;
        if (hits < least) {
          least = hits;
          zero = box;
        }
      }
      tp.paint(canvas, zero!.topLeft);
      taken.add(zero);
    }
    if (hasX) soften((_pixel(spec.minX, 0), _pixel(spec.maxX, 0)));
    if (hasY) soften((_pixel(0, spec.minY), _pixel(0, spec.maxY)));
    // How bad a label at [r] is: on a dot, a walk-through stroke or
    // another label is far worse than on a line of the picture or inside
    // a figure, or near another dot, which it could be taken for the
    // name of.
    double cost(Rect r, {int? ownDot}) {
      var c = 0.0;
      for (final t in taken) {
        if (r.overlaps(t)) c += 100;
      }
      for (final (j, dot) in dots.indexed) {
        if (j == ownDot) continue;
        if (r.overlaps(dot)) {
          c += 100;
        } else if (ownDot == null) {
          if (r.overlaps(dot.inflate(6))) c += 4;
        } else if ((r.center - dot.center).distance <
            1.1 * (r.center - dots[ownDot].center).distance) {
          c += 8;
        }
      }
      for (final t in soft) {
        if (r.overlaps(t)) c += 3;
      }
      // Side by side two labels read as one (`3 B`).
      final wide = Rect.fromLTRB(r.left - 10, r.top, r.right + 10, r.bottom);
      for (final w in words) {
        if (wide.overlaps(w)) c += 6;
      }
      for (final path in insides) {
        if (path.contains(r.center)) c += 8;
      }
      return c;
    }

    // The cheapest of [spots] (earlier ones win a tie), and whether it
    // still lies on a line of the picture and needs a plate behind it.
    (Offset, bool) best(Iterable<Offset> spots, Size box, {int? ownDot}) {
      Offset? pick;
      var least = double.infinity;
      for (final (i, o) in spots.indexed) {
        // The spots from the ninth on are further out: only when needed.
        final c =
            cost((o & box).inflate(2), ownDot: ownDot) +
            i * 0.5 +
            (i >= 8 ? 3 : 0);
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

    // The points, with the guides and the ring of the one asked about.
    final pointPaint = Paint()..color = pointColor;
    for (final p in spec.points) {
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
          for (final end in [_pixel(p.x, ay), _pixel(ax, p.y)]) {
            _drawDashed(canvas, centre, end, guide);
            soften((centre, end));
          }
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
    }

    // The name of point [i].
    void nameOf(int i) {
      final p = spec.points[i];
      final label = p.label;
      if (label == null) return;
      final centre = _pixel(p.x, p.y);
      // The first of these spots around the dot that stays on the plot
      // and is clear of everything else: a label may be long (`A (2, 3)`)
      // and shares the plane with figures, axes and segment labels.
      final style = pointLabelStyle.copyWith(color: markInk(p.mark));
      final tp = TextPainter(
        text: TextSpan(text: label, style: style),
        textDirection: TextDirection.ltr,
      )..layout();
      // A ringed dot is larger: its name stands outside the ring.
      final ring = p.mark == DiagramMark.asking ? 4 : 0;
      final up = centre.dy - 12 - ring - tp.height / 2;
      final down = centre.dy + 12 + ring - tp.height / 2;
      final side = 8 + ring;
      final spots = [
        Offset(centre.dx + side, up),
        Offset(centre.dx - side - tp.width, up),
        Offset(centre.dx + side, down),
        Offset(centre.dx - side - tp.width, down),
        Offset(centre.dx - tp.width / 2, up - 10),
        Offset(centre.dx - tp.width / 2, down + 10),
        Offset(centre.dx + 12 + ring, centre.dy - tp.height / 2),
        Offset(centre.dx - 12 - ring - tp.width, centre.dy - tp.height / 2),
        // Further out, when a figure or an axis crowds the dot.
        Offset(centre.dx + 15, up - 6),
        Offset(centre.dx - 15 - tp.width, up - 6),
        Offset(centre.dx + 15, down + 6),
        Offset(centre.dx - 15 - tp.width, down + 6),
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
      if (onLine && p.mark != DiagramMark.none) {
        _paintPlate(canvas, topLeft & tp.size);
      }
      _paintHaloText(canvas, tp, label, style, topLeft);
      taken.add(topLeft & tp.size);
      words.add(topLeft & tp.size);
    }

    // The point a step is about gets the best spot for its name, then the
    // values of the stretches, then the other names.
    for (final (i, p) in spec.points.indexed) {
      if (p.mark != DiagramMark.none) nameOf(i);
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
      // the way along the stretch, on its usual side or the other one,
      // and [far] further out than usual.
      Offset spot(double t, {required bool usual, double far = 0}) {
        final at = a + (b - a) * t;
        if (seg.x1 == seg.x2) {
          // Beside a vertical stretch: right of it unless flipped.
          final right = usual != seg.labelFlipped;
          return Offset(
            right ? at.dx + 10 + far : at.dx - 10 - far - tp.width,
            at.dy - tp.height / 2,
          );
        }
        // Under a horizontal stretch unless flipped; above a slanted one.
        final slanted = seg.y1 != seg.y2;
        final above = usual == (slanted != seg.labelFlipped);
        return Offset(
          at.dx - tp.width / 2,
          (above ? at.dy - 14 - far : at.dy + 14 + far) - tp.height / 2,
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
        // Far out, for a short stretch between a dot's ring and names.
        for (final far in const [0.0, 9.0, 20.0, 32.0])
          for (final usual in const [true, false])
            for (final t in const [0.5, 0.2, 0.8])
              spot(t, usual: usual, far: far),
      ];
      final fitting = spots.where(fits).toList();
      final (topLeft, onLine) = best(
        fitting.isEmpty ? [spots.first] : fitting,
        tp.size,
      );
      if (onLine) _paintPlate(canvas, topLeft & tp.size);
      _paintHaloText(canvas, tp, label, style, topLeft);
      taken.add(topLeft & tp.size);
      words.add(topLeft & tp.size);
    }
    for (final (i, p) in spec.points.indexed) {
      if (p.mark == DiagramMark.none) nameOf(i);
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

  TextPainter _layout(String text, TextStyle style) => TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
  )..layout();

  void _drawTextStyled(
    Canvas canvas,
    String text,
    Offset centre,
    TextStyle style,
  ) {
    final tp = _layout(text, style);
    tp.paint(canvas, centre - Offset(tp.width / 2, tp.height / 2));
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
