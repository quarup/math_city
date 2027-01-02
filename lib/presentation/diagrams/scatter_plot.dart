import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/presentation/diagrams/coordinate_plane.dart';
import 'package:math_city/presentation/theme/walkthrough_colors.dart';

/// Renders a [ScatterPlotSpec] as a coordinate plot tuned for scatter
/// data: light grid, integer tick labels, optional axis labels along
/// the bottom and left, plain dot points (no letter labels), and an
/// optional dashed best-fit line clipped to the visible plot rect.
///
/// Visually distinct from the coordinate-plane widget — the grid is
/// fainter, the axes are heavier, and dots are filled circles without
/// per-point captions.
///
/// Walk-through states (plan.md Phase 15), all off by default: a point may
/// carry a [DiagramMark] and a label (placed where it covers nothing), or
/// be an open ring for a place that is not a data dot; the line of fit may
/// be marked and carry its equation; and marked horizontal or vertical
/// stretches (rise, run, a guide up from an x value) may be laid over the
/// plot.
class ScatterPlot extends StatelessWidget {
  const ScatterPlot({
    required this.spec,
    this.cellSize = 28,
    this.maxPlotHeight = 280,
    this.room,
    super.key,
  });

  final ScatterPlotSpec spec;
  final double cellSize;

  /// Cap on the plot rect's height. Y ranges here can span 50+ units
  /// (line-of-fit data), and a square-cell plot would then be four
  /// phone-screens tall — the y scale compresses independently instead.
  final double maxPlotHeight;

  /// The space the plot may fill, if known: the plot takes it, and the
  /// numbers keep their size.
  final Size? room;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const gutter = 28.0;
    final extraLeft = spec.yAxisLabel == null ? 0.0 : 18.0;
    final extraBottom = spec.xAxisLabel == null ? 0.0 : 18.0;
    final cols = spec.maxX - spec.minX;
    final rows = spec.maxY - spec.minY;
    return LayoutBuilder(
      builder: (context, constraints) {
        final space = room;
        final plotHeight = space == null
            ? maxPlotHeight
            : (space.height - 2 * gutter - extraBottom).clamp(140.0, 440.0);
        final availWidth = constraints.maxWidth.isFinite
            ? math.max(0, constraints.maxWidth - 2 * gutter - extraLeft)
            : double.infinity;
        final cap = space == null ? cellSize : cellSize * 2;
        // Square cells, as large as the space allows, unless y runs over
        // many more units than x: then the two scales part, and the plot
        // is about as wide as it is tall rather than a thin strip.
        var effective = math.min(cap, availWidth / cols);
        var effectiveY = math.min(effective, plotHeight / rows);
        if (rows > 2 * cols) {
          effectiveY = math.min(cap, plotHeight / rows);
          effective = math.min(availWidth, plotHeight * 1.15) / cols;
        } else if (cols <= 2 * rows) {
          effective = effectiveY;
        }
        final width = cols * effective;
        final height = rows * effectiveY;
        return SizedBox(
          width: width + 2 * gutter + extraLeft,
          height: height + 2 * gutter + extraBottom,
          child: CustomPaint(
            painter: _ScatterPlotPainter(
              spec: spec,
              cellSize: effective,
              cellSizeY: effectiveY,
              gutter: gutter,
              extraLeft: extraLeft,
              extraBottom: extraBottom,
              gridColor: theme.colorScheme.outlineVariant.withValues(
                alpha: 0.5,
              ),
              axisColor: theme.colorScheme.onSurface,
              pointColor: theme.colorScheme.primary,
              fitLineColor: theme.colorScheme.tertiary,
              haloColor: theme.colorScheme.surface,
              labelStyle: (theme.textTheme.labelSmall ?? const TextStyle())
                  .copyWith(fontSize: 13, letterSpacing: 0),
              axisLabelStyle:
                  (theme.textTheme.labelMedium ?? const TextStyle(fontSize: 12))
                      .copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        );
      },
    );
  }
}

class _ScatterPlotPainter extends CustomPainter {
  _ScatterPlotPainter({
    required this.spec,
    required this.cellSize,
    required this.cellSizeY,
    required this.gutter,
    required this.extraLeft,
    required this.extraBottom,
    required this.gridColor,
    required this.axisColor,
    required this.pointColor,
    required this.fitLineColor,
    required this.haloColor,
    required this.labelStyle,
    required this.axisLabelStyle,
  });

  final ScatterPlotSpec spec;
  final double cellSize;
  final double cellSizeY;
  final double gutter;
  final double extraLeft;
  final double extraBottom;
  final Color gridColor;
  final Color axisColor;
  final Color pointColor;
  final Color fitLineColor;
  final Color haloColor;
  final TextStyle labelStyle;
  final TextStyle axisLabelStyle;

  Offset _pixel(num x, num y) {
    final px = gutter + extraLeft + (x - spec.minX) * cellSize;
    final py = gutter + (spec.maxY - y) * cellSizeY;
    return Offset(px, py);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    final axisPaint = Paint()
      ..color = axisColor
      ..strokeWidth = 1.8;

    for (var x = spec.minX; x <= spec.maxX; x++) {
      canvas.drawLine(_pixel(x, spec.minY), _pixel(x, spec.maxY), gridPaint);
    }
    for (var y = spec.minY; y <= spec.maxY; y++) {
      canvas.drawLine(_pixel(spec.minX, y), _pixel(spec.maxX, y), gridPaint);
    }

    // Heavy axes along the bottom and left of the plot rect (not at 0
    // — scatter plots conventionally box the plotting area regardless
    // of where 0 falls).
    canvas
      ..drawLine(
        _pixel(spec.minX, spec.minY),
        _pixel(spec.maxX, spec.minY),
        axisPaint,
      )
      ..drawLine(
        _pixel(spec.minX, spec.minY),
        _pixel(spec.minX, spec.maxY),
        axisPaint,
      );
    // If 0 falls inside the range and isn't already the left/bottom edge,
    // bold those axes too.
    if (spec.minX < 0 && 0 <= spec.maxX) {
      canvas.drawLine(_pixel(0, spec.minY), _pixel(0, spec.maxY), axisPaint);
    }
    if (spec.minY < 0 && 0 <= spec.maxY) {
      canvas.drawLine(_pixel(spec.minX, 0), _pixel(spec.maxX, 0), axisPaint);
    }

    // Independent tick steps: a tall y range must not thin out the
    // x labels (a 0..10 x-axis with no labels at all was the result).
    final widest = [
      for (final n in [spec.minX, spec.maxX])
        _layout(signedNumber(n), labelStyle).width,
    ].reduce(math.max);
    final xStep = _tickStepFor(widest + 5, cellSize);
    final yStep = spec.yTickStep ?? _tickStepFor(15, cellSizeY);
    for (var x = spec.minX; x <= spec.maxX; x++) {
      if (x % xStep != 0) continue;
      _drawText(
        canvas,
        signedNumber(x),
        _pixel(x, spec.minY) + const Offset(0, 10),
        labelStyle,
      );
    }
    for (var y = spec.minY; y <= spec.maxY; y++) {
      if (y % yStep != 0) continue;
      final tp = _layout(signedNumber(y), labelStyle);
      tp.paint(
        canvas,
        _pixel(spec.minX, y) + Offset(-6 - tp.width, -tp.height / 2),
      );
    }

    if (spec.axisNames) {
      final style = axisLabelStyle.copyWith(fontSize: 16, color: axisColor);
      _drawText(
        canvas,
        'x',
        _pixel(spec.maxX, spec.minY) + const Offset(14, -3),
        style,
      );
      _drawText(
        canvas,
        'y',
        _pixel(spec.minX, spec.maxY) + const Offset(0, -16),
        style,
      );
    }
    if (spec.xAxisLabel != null) {
      final mid =
          (_pixel(spec.minX, spec.minY) + _pixel(spec.maxX, spec.minY)) / 2;
      _drawText(
        canvas,
        spec.xAxisLabel!,
        mid + Offset(0, 28 + extraBottom * 0.3),
        axisLabelStyle,
      );
    }
    if (spec.yAxisLabel != null) {
      final mid =
          (_pixel(spec.minX, spec.minY) + _pixel(spec.minX, spec.maxY)) / 2;
      canvas
        ..save()
        ..translate(mid.dx - 24, mid.dy)
        ..rotate(-math.pi / 2);
      _drawText(canvas, spec.yAxisLabel!, Offset.zero, axisLabelStyle);
      canvas.restore();
    }

    // Places the labels must keep clear of: every dot, and points along
    // the line of fit and the walk-through stretches.
    final busy = <Offset>[for (final p in spec.points) _pixel(p.x, p.y)];
    // Where the y axis crosses the plot, a label would be struck through.
    final innerAxis = spec.minX < 0 && 0 < spec.maxX;
    if (innerAxis) _sample(_pixel(0, spec.minY), _pixel(0, spec.maxY), busy);
    final plotRect = Rect.fromPoints(
      _pixel(spec.minX, spec.maxY),
      _pixel(spec.maxX, spec.minY),
    );

    final fit = spec.lineOfFit;
    (Offset, Offset)? fitVisible;
    if (fit != null) {
      fitVisible = _clipLineToRect(fit, plotRect);
      if (fitVisible != null) {
        final paint = Paint()
          ..color = markStroke(fit.mark) ?? fitLineColor
          ..strokeWidth = fit.mark == DiagramMark.none ? 2.4 : 3;
        _drawDashed(canvas, fitVisible.$1, fitVisible.$2, paint);
        _sample(fitVisible.$1, fitVisible.$2, busy);
      }
    }

    // Faint data dots lie under the stretches, so a dot that happens to
    // sit on the rise or the run is not taken for its end.
    final faintPaint = Paint()..color = pointColor.withValues(alpha: 0.35);
    for (final p in spec.points) {
      if (p.faint) canvas.drawCircle(_pixel(p.x, p.y), 4, faintPaint);
    }

    // Walk-through stretches. One with a value (rise, run) is a thick
    // solid stroke with the value beside it, on the side away from the
    // line of fit; one without is a dashed guide.
    final placed = <Rect>[];
    final markStyle = axisLabelStyle.copyWith(
      fontSize: 15,
      fontWeight: FontWeight.w700,
    );
    for (final seg in spec.segments) {
      final a = _pixel(seg.x1, seg.y1);
      final b = _pixel(seg.x2, seg.y2);
      final color = markStroke(seg.mark) ?? axisColor;
      final label = seg.label;
      if (label == null) {
        _drawDashed(
          canvas,
          a,
          b,
          Paint()
            ..color = color
            ..strokeWidth = 2.5,
        );
        _sample(a, b, busy);
        continue;
      }
      canvas.drawLine(
        a,
        b,
        Paint()
          ..color = color
          ..strokeWidth = 5
          ..strokeCap = StrokeCap.round,
      );
      _sample(a, b, busy);
      final vertical = seg.x1 == seg.x2;
      var mid = (a + b) / 2;
      // A run across the y axis: its value stands beside the axis.
      if (!vertical && innerAxis && (mid.dx - _pixel(0, 0).dx).abs() < 8) {
        mid = Offset.lerp(a, b, 0.75)!;
      }
      // Which side of the stretch the line of fit passes on.
      var side = 1.0;
      if (fitVisible != null) {
        final f1 = fitVisible.$1;
        final f2 = fitVisible.$2;
        if (vertical && (f2.dy - f1.dy).abs() > 1e-6) {
          final t = (mid.dy - f1.dy) / (f2.dy - f1.dy);
          if (f1.dx + t * (f2.dx - f1.dx) > mid.dx) side = -1;
        } else if (!vertical && (f2.dx - f1.dx).abs() > 1e-6) {
          final t = (mid.dx - f1.dx) / (f2.dx - f1.dx);
          if (f1.dy + t * (f2.dy - f1.dy) > mid.dy) side = -1;
        }
      }
      final style = markStyle.copyWith(color: markInk(seg.mark) ?? axisColor);
      final tp = _layout(label, style);
      final centre = vertical
          ? mid + Offset(side * (tp.width / 2 + 9), 0)
          : mid + Offset(0, side * (tp.height / 2 + 6));
      _drawHaloText(canvas, label, centre, style);
      placed.add(
        Rect.fromCenter(center: centre, width: tp.width, height: tp.height),
      );
    }

    // Data dots first, then the marked points over them.
    final pointPaint = Paint()..color = pointColor;
    for (final p in spec.points) {
      if (p.mark == DiagramMark.none && !p.ring && !p.faint) {
        canvas.drawCircle(_pixel(p.x, p.y), 5, pointPaint);
      }
    }
    for (final p in spec.points) {
      if (p.faint || (p.mark == DiagramMark.none && !p.ring)) continue;
      final centre = _pixel(p.x, p.y);
      final stroke = markStroke(p.mark) ?? axisColor;
      if (p.ring) {
        canvas
          ..drawCircle(
            centre,
            7,
            Paint()
              ..color = switch (p.mark) {
                DiagramMark.none => haloColor,
                DiagramMark.asking => kStepAskingSoft,
                DiagramMark.worked => kStepWorkedSoft,
              },
          )
          ..drawCircle(
            centre,
            7,
            Paint()
              ..color = stroke
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.5,
          );
      } else {
        if (p.mark == DiagramMark.asking) {
          canvas.drawCircle(
            centre,
            11,
            Paint()
              ..color = kStepAsking
              ..style = PaintingStyle.stroke
              ..strokeWidth = 3,
          );
        }
        canvas.drawCircle(centre, 5.5, Paint()..color = stroke);
      }
    }

    // Point labels, marked points first so they get the best spots.
    final labelled = [
      for (final p in spec.points)
        if (p.label != null && p.mark != DiagramMark.none) p,
      for (final p in spec.points)
        if (p.label != null && p.mark == DiagramMark.none) p,
    ];
    for (final p in labelled) {
      final style = markStyle.copyWith(color: markInk(p.mark) ?? axisColor);
      final tp = _layout(p.label!, style);
      final rect = _placeLabel(
        _pixel(p.x, p.y),
        Size(tp.width, tp.height),
        busy,
        placed,
        Offset.zero & size,
        plotRect.left,
      );
      placed.add(rect);
      _drawHaloText(canvas, p.label!, rect.center, style);
    }

    // The line's equation, in the corner of the plot with most room.
    final fitLabel = fit?.label;
    if (fit != null && fitLabel != null) {
      final style = markStyle.copyWith(
        fontSize: 16,
        color: markInk(fit.labelMark) ?? axisColor,
      );
      final tp = _layout(fitLabel, style);
      final w = tp.width + 12;
      final h = tp.height + 6;
      final inner = plotRect.deflate(4);
      Rect? best;
      var bestScore = double.negativeInfinity;
      for (final corner in [
        Rect.fromLTWH(inner.left, inner.top, w, h),
        Rect.fromLTWH(inner.right - w, inner.top, w, h),
        Rect.fromLTWH(inner.right - w, inner.bottom - h, w, h),
        Rect.fromLTWH(inner.left, inner.bottom - h, w, h),
      ]) {
        final score = _clearance(corner, busy, placed);
        if (score > bestScore) {
          bestScore = score;
          best = corner;
        }
      }
      final box = RRect.fromRectAndRadius(best!, const Radius.circular(6));
      final mark = fit.labelMark;
      canvas
        ..drawRRect(
          box,
          Paint()
            ..color = switch (mark) {
              DiagramMark.none => haloColor,
              DiagramMark.asking => kStepAskingSoft,
              DiagramMark.worked => kStepWorkedSoft,
            },
        )
        ..drawRRect(
          box,
          Paint()
            ..color = markStroke(mark) ?? markStroke(fit.mark) ?? fitLineColor
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        );
      _drawText(canvas, fitLabel, best.center, style);
    }
  }

  /// Adds points every few pixels along a–b to [into].
  void _sample(Offset a, Offset b, List<Offset> into) {
    final n = math.max(1, ((b - a).distance / 8).ceil());
    for (var i = 0; i <= n; i++) {
      into.add(Offset.lerp(a, b, i / n)!);
    }
  }

  /// How far [rect] is from everything in [busy], minus a heavy penalty
  /// for covering a label already in [placed].
  double _clearance(Rect rect, List<Offset> busy, List<Rect> placed) {
    var score = double.infinity;
    for (final o in busy) {
      final dx = math.max(0, math.max(rect.left - o.dx, o.dx - rect.right));
      final dy = math.max(0, math.max(rect.top - o.dy, o.dy - rect.bottom));
      score = math.min(score, math.sqrt(dx * dx + dy * dy));
    }
    // Past a comfortable gap more room is no better, so the first
    // (nearest) spot wins ties.
    score = math.min(score, 12);
    for (final r in placed) {
      if (rect.inflate(2).overlaps(r)) score -= 100;
    }
    return score;
  }

  /// The best spot for a label of [label] size beside the point at
  /// [centre]: clear of dots, lines and other labels, inside [bounds] and
  /// right of the y axis at [axisX].
  Rect _placeLabel(
    Offset centre,
    Size label,
    List<Offset> busy,
    List<Rect> placed,
    Rect bounds,
    double axisX,
  ) {
    final dx = label.width / 2 + 12;
    final dy = label.height / 2 + 10;
    final others = [
      for (final o in busy)
        if ((o - centre).distance > 1) o,
    ];
    Rect? best;
    var bestScore = double.negativeInfinity;
    for (final offset in [
      Offset(dx, -dy * 0.7),
      Offset(-dx, -dy * 0.7),
      Offset(dx, dy * 0.7),
      Offset(-dx, dy * 0.7),
      Offset(0, -dy - 2),
      Offset(0, dy + 2),
      Offset(dx + 2, 0),
      Offset(-dx - 2, 0),
    ]) {
      final rect = Rect.fromCenter(
        center: centre + offset,
        width: label.width,
        height: label.height,
      );
      var score = _clearance(rect, others, placed);
      if (rect.left < bounds.left ||
          rect.right > bounds.right ||
          rect.top < bounds.top ||
          rect.bottom > bounds.bottom) {
        score -= 200;
      }
      // Not over the y-axis numbers either.
      if (rect.left < axisX + 2) score -= 50;
      if (score > bestScore) {
        bestScore = score;
        best = rect;
      }
    }
    return best!;
  }

  TextPainter _layout(String text, TextStyle style) => TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
  )..layout();

  /// Text with a surface-colored halo behind it, so it stays legible over
  /// the grid and the dashed line.
  void _drawHaloText(
    Canvas canvas,
    String text,
    Offset centre,
    TextStyle style,
  ) {
    final halo = style.copyWith(
      foreground: Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeJoin = StrokeJoin.round
        ..color = haloColor,
    );
    _drawText(canvas, text, centre, halo);
    _drawText(canvas, text, centre, style);
  }

  /// How many units apart the numbers of an axis are, when one of them
  /// takes [need] pixels and a unit is [cell] pixels.
  int _tickStepFor(double need, double cell) {
    for (final step in const [1, 2, 5, 10, 20]) {
      if (step * cell >= need) return step;
    }
    return 50;
  }

  void _drawText(Canvas canvas, String text, Offset centre, TextStyle style) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(
      canvas,
      Offset(centre.dx - tp.width / 2, centre.dy - tp.height / 2),
    );
  }

  (Offset, Offset)? _clipLineToRect(ScatterPlotLineOfFit line, Rect rect) {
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
      for (final existing in hits) {
        if ((existing - o).distance < 0.5) return;
      }
      hits.add(o);
    }

    if (dx.abs() > 1e-9) {
      for (final xEdge in <double>[rect.left, rect.right]) {
        final t = (xEdge - p1.dx) / dx;
        final y = p1.dy + t * dy;
        if (inRect(xEdge, y)) tryAdd(Offset(xEdge, y));
      }
    }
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
  bool shouldRepaint(_ScatterPlotPainter old) =>
      old.spec != spec ||
      old.cellSize != cellSize ||
      old.cellSizeY != cellSizeY ||
      old.gridColor != gridColor ||
      old.axisColor != axisColor ||
      old.pointColor != pointColor ||
      old.fitLineColor != fitLineColor ||
      old.haloColor != haloColor;
}
