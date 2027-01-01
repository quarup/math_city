import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/presentation/theme/walkthrough_colors.dart';

/// Renders a [BoxPlotSpec] as one or more box-and-whisker plots stacked
/// vertically above a shared horizontal axis. Each row shows:
///   - left-side row label (e.g. "A" / "B"),
///   - whisker line min → Q1,
///   - filled box from Q1 to Q3 with a vertical median line,
///   - whisker line Q3 → max,
///   - small vertical end caps at min and max.
///
/// Walk-through highlights ([BoxPlotSummary.marks], [BoxPlotSummary.note])
/// color a part orange with a `?` above it (asked about) or green with its
/// value (worked out), and write a worked-out line under the box. Rows
/// grow taller to hold them; without them the plot is drawn as before.
class BoxPlot extends StatelessWidget {
  const BoxPlot({
    required this.spec,
    this.unitPx = 24,
    this.rowHeight = 56,
    super.key,
  });

  final BoxPlotSpec spec;
  final double unitPx;
  final double rowHeight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const leftGutter = 36.0;
    const rightGutter = 16.0;
    const topGutter = 28.0;
    const bottomGutter = 40.0;
    final spanUnits = spec.maxX - spec.minX;
    final naturalWidth = spanUnits * unitPx;

    return LayoutBuilder(
      builder: (context, constraints) {
        var px = unitPx;
        if (constraints.maxWidth.isFinite) {
          final avail = constraints.maxWidth - leftGutter - rightGutter;
          if (avail > 0 && naturalWidth > avail) {
            px = avail / spanUnits;
          }
        }
        final plotWidth = spanUnits * px;
        // Walk-through: room above the boxes for the values read off, and
        // under them for a worked-out line.
        final labelBand = spec.summaries.any((s) => s.marks.isNotEmpty)
            ? 14.0
            : 0.0;
        final noteBand = spec.summaries.any((s) => s.note != null) ? 14.0 : 0.0;
        final rowExtent = rowHeight + labelBand + noteBand;
        final plotHeight = spec.summaries.length * rowExtent;
        return SizedBox(
          width: plotWidth + leftGutter + rightGutter,
          height: plotHeight + topGutter + bottomGutter,
          child: CustomPaint(
            painter: _BoxPlotPainter(
              spec: spec,
              unitPx: px,
              rowHeight: rowHeight,
              rowExtent: rowExtent,
              labelBand: labelBand,
              markStyle:
                  (theme.textTheme.labelMedium ?? const TextStyle(fontSize: 12))
                      .copyWith(fontWeight: FontWeight.bold),
              leftGutter: leftGutter,
              topGutter: topGutter,
              axisColor: theme.colorScheme.onSurface,
              boxFillColor: theme.colorScheme.primary.withValues(alpha: 0.35),
              boxBorderColor: theme.colorScheme.primary,
              medianColor: theme.colorScheme.tertiary,
              titleStyle:
                  (theme.textTheme.titleSmall ?? const TextStyle(fontSize: 13))
                      .copyWith(fontWeight: FontWeight.bold),
              tickStyle:
                  theme.textTheme.labelSmall ?? const TextStyle(fontSize: 11),
              rowLabelStyle:
                  (theme.textTheme.labelMedium ?? const TextStyle(fontSize: 12))
                      .copyWith(fontWeight: FontWeight.bold),
              axisLabelStyle:
                  theme.textTheme.labelMedium ?? const TextStyle(fontSize: 12),
            ),
          ),
        );
      },
    );
  }
}

class _BoxPlotPainter extends CustomPainter {
  _BoxPlotPainter({
    required this.spec,
    required this.unitPx,
    required this.rowHeight,
    required this.rowExtent,
    required this.labelBand,
    required this.markStyle,
    required this.leftGutter,
    required this.topGutter,
    required this.axisColor,
    required this.boxFillColor,
    required this.boxBorderColor,
    required this.medianColor,
    required this.titleStyle,
    required this.tickStyle,
    required this.rowLabelStyle,
    required this.axisLabelStyle,
  });

  final BoxPlotSpec spec;
  final double unitPx;
  final double rowHeight;

  /// Height of one row including the walk-through bands; equals
  /// [rowHeight] when nothing is highlighted.
  final double rowExtent;

  /// Extra room above each box for the walk-through values.
  final double labelBand;
  final TextStyle markStyle;
  final double leftGutter;
  final double topGutter;
  final Color axisColor;
  final Color boxFillColor;
  final Color boxBorderColor;
  final Color medianColor;
  final TextStyle titleStyle;
  final TextStyle tickStyle;
  final TextStyle rowLabelStyle;
  final TextStyle axisLabelStyle;

  @override
  void paint(Canvas canvas, Size size) {
    final axisPaint = Paint()
      ..color = axisColor
      ..strokeWidth = 1.6;
    final whiskerPaint = Paint()
      ..color = boxBorderColor
      ..strokeWidth = 1.4;
    final boxFillPaint = Paint()..color = boxFillColor;
    final boxBorderPaint = Paint()
      ..color = boxBorderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    final medianPaint = Paint()
      ..color = medianColor
      ..strokeWidth = 2.4;

    final plotLeft = leftGutter;
    final plotRight = size.width;
    final plotTop = topGutter;
    final plotBottom = topGutter + spec.summaries.length * rowExtent;

    // Title centred over the plot.
    _drawText(
      canvas,
      spec.title,
      Offset((plotLeft + plotRight) / 2, topGutter / 2),
      titleStyle,
      // The whole plot's width: on a squeezed axis the per-tick limit cut
      // "Math test scores" down to "Math te…".
      maxWidth: plotRight - plotLeft,
    );

    double xFor(num v) => plotLeft + (v - spec.minX) * unitPx;

    // Each row: row label on the left, then box plot.
    for (var i = 0; i < spec.summaries.length; i++) {
      final s = spec.summaries[i];
      final rowMid = plotTop + i * rowExtent + labelBand + rowHeight / 2;
      final boxTop = rowMid - rowHeight * 0.30;
      final boxBottom = rowMid + rowHeight * 0.30;
      final capTop = rowMid - rowHeight * 0.18;
      final capBottom = rowMid + rowHeight * 0.18;

      // Row label left of the plot.
      if (s.label.isNotEmpty) {
        _drawText(
          canvas,
          s.label,
          Offset(plotLeft - 18, rowMid),
          rowLabelStyle,
        );
      }

      // Whiskers (min → Q1 and Q3 → max).
      canvas
        ..drawLine(
          Offset(xFor(s.min), rowMid),
          Offset(xFor(s.q1), rowMid),
          whiskerPaint,
        )
        ..drawLine(
          Offset(xFor(s.q3), rowMid),
          Offset(xFor(s.max), rowMid),
          whiskerPaint,
        )
        // End caps.
        ..drawLine(
          Offset(xFor(s.min), capTop),
          Offset(xFor(s.min), capBottom),
          whiskerPaint,
        )
        ..drawLine(
          Offset(xFor(s.max), capTop),
          Offset(xFor(s.max), capBottom),
          whiskerPaint,
        );

      // Box.
      final boxRect = Rect.fromLTRB(xFor(s.q1), boxTop, xFor(s.q3), boxBottom);
      canvas
        ..drawRect(boxRect, boxFillPaint)
        ..drawRect(boxRect, boxBorderPaint)
        // Median line inside the box.
        ..drawLine(
          Offset(xFor(s.median), boxTop),
          Offset(xFor(s.median), boxBottom),
          medianPaint,
        );

      _paintMarks(
        canvas,
        size,
        s,
        xFor: xFor,
        boxTop: boxTop,
        boxBottom: boxBottom,
        capTop: capTop,
        capBottom: capBottom,
        axisY: plotBottom,
      );
    }

    // Horizontal axis at the bottom of the plot area.
    canvas.drawLine(
      Offset(plotLeft, plotBottom),
      Offset(plotRight - (size.width - plotRight), plotBottom),
      axisPaint,
    );

    // Tick marks + labels at every multiple of tickStep inside [minX, maxX].
    final firstTick = _ceilToStep(spec.minX, spec.tickStep);
    for (var v = firstTick; v <= spec.maxX; v += spec.tickStep) {
      final x = xFor(v);
      canvas.drawLine(
        Offset(x, plotBottom - 4),
        Offset(x, plotBottom + 4),
        axisPaint,
      );
      _drawText(canvas, '$v', Offset(x, plotBottom + 14), tickStyle);
    }

    // Axis label below tick numbers.
    _drawText(
      canvas,
      spec.axisLabel,
      Offset((plotLeft + plotRight) / 2, plotBottom + 30),
      axisLabelStyle,
      maxWidth: plotRight - plotLeft,
    );
  }

  /// Walk-through highlights of one row: each marked part redrawn in its
  /// color with `?` or its value above it, and the row's note under the
  /// box.
  void _paintMarks(
    Canvas canvas,
    Size size,
    BoxPlotSummary s, {
    required double Function(num v) xFor,
    required double boxTop,
    required double boxBottom,
    required double capTop,
    required double capBottom,
    required double axisY,
  }) {
    final labels = <({double x, TextPainter tp})>[];
    for (final part in BoxPlotPart.values) {
      final mark = s.marks[part] ?? DiagramMark.none;
      final stroke = markStroke(mark);
      if (stroke == null) continue;
      final x = xFor(s.valueAt(part));
      final isCap = part == BoxPlotPart.min || part == BoxPlotPart.max;
      final paint = Paint()
        ..color = stroke
        ..strokeWidth = 3.4
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(
        Offset(x, isCap ? capTop : boxTop),
        Offset(x, isCap ? capBottom : boxBottom),
        paint,
      );
      if (mark == DiagramMark.asking) {
        // A dashed line down to the axis: where to read the number.
        final dash = Paint()
          ..color = stroke
          ..strokeWidth = 1.4;
        for (var y = (isCap ? capBottom : boxBottom) + 3; y < axisY; y += 6) {
          canvas.drawLine(
            Offset(x, y),
            Offset(x, math.min(y + 3, axisY)),
            dash,
          );
        }
      }
      labels.add((
        x: x,
        tp: TextPainter(
          text: TextSpan(
            text: mark == DiagramMark.asking ? '?' : '${s.valueAt(part)}',
            style: markStyle.copyWith(color: markInk(mark)),
          ),
          textDirection: TextDirection.ltr,
          maxLines: 1,
        )..layout(),
      ));
    }

    // Values above the box, centered on their part; two that would touch
    // (Q1 and Q3 of a narrow box) are pushed apart.
    const gap = 5.0;
    final lefts = [for (final l in labels) l.x - l.tp.width / 2];
    for (var i = 0; i + 1 < lefts.length; i++) {
      final overlap = lefts[i] + labels[i].tp.width + gap - lefts[i + 1];
      if (overlap > 0) {
        lefts[i] -= overlap / 2;
        lefts[i + 1] += overlap / 2;
      }
    }
    for (var i = 0; i < lefts.length; i++) {
      final floor = i == 0 ? 0.0 : lefts[i - 1] + labels[i - 1].tp.width + gap;
      lefts[i] = math.max(lefts[i], floor);
    }
    for (var i = lefts.length - 1; i >= 0; i--) {
      final ceiling = i == lefts.length - 1
          ? size.width - labels[i].tp.width
          : lefts[i + 1] - gap - labels[i].tp.width;
      lefts[i] = math.min(lefts[i], ceiling);
    }
    for (final (i, l) in labels.indexed) {
      l.tp.paint(canvas, Offset(lefts[i], boxTop - 4 - l.tp.height));
    }

    final note = s.note;
    if (note != null) {
      final tp = TextPainter(
        text: TextSpan(
          text: note,
          style: markStyle.copyWith(color: markInk(s.noteMark) ?? axisColor),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout();
      final mid = (xFor(s.q1) + xFor(s.q3)) / 2;
      final left = (mid - tp.width / 2).clamp(
        0.0,
        math.max(0.0, size.width - tp.width),
      );
      // On a soft plate so the dashed line or a whisker never runs
      // through the text.
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(left - 3, boxBottom + 3, tp.width + 6, tp.height),
          const Radius.circular(4),
        ),
        Paint()
          ..color = switch (s.noteMark) {
            DiagramMark.asking => kStepAskingSoft,
            DiagramMark.worked => kStepWorkedSoft,
            DiagramMark.none => const Color(0x00000000),
          },
      );
      tp.paint(canvas, Offset(left.toDouble(), boxBottom + 3));
    }
  }

  static int _ceilToStep(int n, int step) {
    if (n % step == 0) return n;
    final r = n % step;
    return n + (step - r);
  }

  void _drawText(
    Canvas canvas,
    String text,
    Offset centre,
    TextStyle style, {
    double? maxWidth,
  }) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: maxWidth ?? math.max(unitPx * 4, 64));
    tp.paint(
      canvas,
      Offset(centre.dx - tp.width / 2, centre.dy - tp.height / 2),
    );
  }

  @override
  bool shouldRepaint(_BoxPlotPainter old) =>
      old.spec != spec ||
      old.unitPx != unitPx ||
      old.rowHeight != rowHeight ||
      old.axisColor != axisColor ||
      old.boxFillColor != boxFillColor ||
      old.boxBorderColor != boxBorderColor ||
      old.medianColor != medianColor;
}
