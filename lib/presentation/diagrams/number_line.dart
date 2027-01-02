import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/presentation/theme/walkthrough_colors.dart';

/// Renders a [NumberLineSpec] with tick marks, labels, marked points,
/// and optional hop arcs.
class NumberLine extends StatelessWidget {
  const NumberLine({required this.spec, this.height = 100, super.key});

  final NumberLineSpec spec;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      height: height,
      child: CustomPaint(
        painter: _NumberLinePainter(
          spec: spec,
          lineColor: theme.colorScheme.onSurface,
          markColor: theme.colorScheme.primary,
          hopColor: theme.colorScheme.tertiary,
          textStyle:
              theme.textTheme.bodyMedium ?? const TextStyle(fontSize: 14),
        ),
        size: Size.infinite,
      ),
    );
  }
}

class _NumberLinePainter extends CustomPainter {
  _NumberLinePainter({
    required this.spec,
    required this.lineColor,
    required this.markColor,
    required this.hopColor,
    required this.textStyle,
  });

  final NumberLineSpec spec;
  final Color lineColor;
  final Color markColor;
  final Color hopColor;
  final TextStyle textStyle;

  @override
  void paint(Canvas canvas, Size size) {
    const padX = 24.0;
    final usableW = size.width - 2 * padX;
    final lineY = size.height * 0.65;

    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 2;

    canvas.drawLine(
      Offset(padX, lineY),
      Offset(size.width - padX, lineY),
      linePaint,
    );

    double xFor(num v) {
      final t = (v - spec.min) / (spec.max - spec.min);
      return padX + t * usableW;
    }

    // Ticks at every division; labels only at whole-number values, thinned
    // so neighbouring labels never overprint. Fractional ticks stay bare —
    // rounding them ("0.3" under a mark at 1/3) prints a false value, and
    // labelling every tick lets the answer be read off the axis instead of
    // counted.
    final wholeTicks = <int>[];
    for (var i = 0; i <= spec.divisions; i++) {
      final v = spec.min + (spec.max - spec.min) * i / spec.divisions;
      final x = xFor(v);
      canvas.drawLine(Offset(x, lineY - 6), Offset(x, lineY + 6), linePaint);
      if ((v - v.round()).abs() < 1e-9) wholeTicks.add(i);
    }

    // Walk-through ticks: their labels go down first (the one being asked
    // about, then the latest found), and any label that would overprint
    // one already drawn is left out, the axis's own labels included.
    final taken = <Rect>[];
    bool place(String text, double x, {Color? color}) {
      final tp = _measure(text, color: color);
      final rect = Rect.fromCenter(
        center: Offset(x, lineY + 18),
        width: tp.width,
        height: tp.height,
      );
      if (taken.any((r) => r.inflate(3).overlaps(rect))) return false;
      taken.add(rect);
      tp.paint(canvas, rect.topLeft);
      return true;
    }

    final stepTicks = [
      ...spec.ticks.where((t) => t.mark == DiagramMark.asking),
      ...spec.ticks.reversed.where((t) => t.mark != DiagramMark.asking),
    ];
    for (final t in stepTicks) {
      final x = xFor(t.value);
      final color = markStroke(t.mark);
      if (color != null) {
        canvas.drawLine(
          Offset(x, lineY - 9),
          Offset(x, lineY + 9),
          Paint()
            ..color = color
            ..strokeWidth = 3
            ..strokeCap = StrokeCap.round,
        );
      }
      final label = t.label;
      if (label != null) place(label, x, color: markInk(t.mark));
    }

    final labelled = spec.labelledValues;
    if (labelled != null) {
      for (final v in labelled) {
        place(_formatValue(v), xFor(v));
      }
    } else if (wholeTicks.isNotEmpty) {
      double num2x(int i) =>
          xFor(spec.min + (spec.max - spec.min) * i / spec.divisions);
      // Widest label ("-10" is wider than "8") + breathing room decides
      // how many whole-number labels fit.
      var maxLabelW = 0.0;
      for (final i in wholeTicks) {
        final v = spec.min + (spec.max - spec.min) * i / spec.divisions;
        maxLabelW = math.max(maxLabelW, _measure(_formatValue(v)).width);
      }
      final minGap = maxLabelW + 8;
      final wholeSpacing = wholeTicks.length > 1
          ? num2x(wholeTicks[1]) - num2x(wholeTicks[0])
          : double.infinity;
      var step = 1;
      for (final s in const [1, 2, 5, 10, 20, 25, 50, 100]) {
        step = s;
        if (wholeSpacing * s >= minGap) break;
      }
      for (var k = 0; k < wholeTicks.length; k++) {
        final i = wholeTicks[k];
        final v = spec.min + (spec.max - spec.min) * i / spec.divisions;
        if (v.round() % step != 0) continue;
        place(_formatValue(v), num2x(i));
      }
    }

    // Walk-through brackets above the line, stacked upward in list order.
    for (final (k, span) in spec.spans.indexed) {
      final color = markStroke(span.mark) ?? lineColor;
      final y = lineY - 14 - 26.0 * k;
      final x1 = xFor(math.min(span.from, span.to));
      final x2 = xFor(math.max(span.from, span.to));
      final paint = Paint()
        ..color = color
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round;
      canvas
        ..drawLine(Offset(x1, y), Offset(x2, y), paint)
        ..drawLine(Offset(x1, y - 4), Offset(x1, y + 5), paint)
        ..drawLine(Offset(x2, y - 4), Offset(x2, y + 5), paint);
      final label = span.label;
      if (label != null) {
        final tp = _measure(label, color: markInk(span.mark));
        final left = math.max<double>(
          0,
          math.min((x1 + x2) / 2 - tp.width / 2, size.width - tp.width),
        );
        tp.paint(canvas, Offset(left, y - 5 - tp.height));
      }
    }

    // Marked points
    final markPaint = Paint()..color = markColor;
    for (final p in spec.markedPoints) {
      canvas.drawCircle(Offset(xFor(p), lineY), 6, markPaint);
      // A dot a step asks about gets an orange ring.
      final asked = spec.ticks.any(
        (t) => t.mark == DiagramMark.asking && (t.value - p).abs() < 1e-9,
      );
      if (asked) {
        canvas.drawCircle(
          Offset(xFor(p), lineY),
          9,
          Paint()
            ..color = kStepAsking
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5,
        );
      }
    }

    // Hops (arcs)
    final hopPaint = Paint()
      ..color = hopColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final hopLabels = <Rect>[];
    for (final (i, hop) in spec.hops.indexed) {
      final fromX = xFor(hop.from);
      final toX = xFor(hop.to);
      final cx = (fromX + toX) / 2;
      final radius = (toX - fromX).abs() / 2;
      // A long hop on a wide screen would arc off the top of the canvas
      // (and take its label with it): flatten it to the room there is.
      // A walk-through hop of one or two ticks still has to show as an
      // arch, so it is drawn taller than it is wide.
      final stepColor = markStroke(hop.mark);
      final rise = math.max(
        math.min(radius, lineY - 18),
        stepColor == null ? 0.0 : 8.0,
      );
      final rect = Rect.fromCenter(
        center: Offset(cx, lineY),
        width: radius * 2,
        height: rise * 2,
      );
      canvas.drawArc(
        rect,
        math.pi,
        math.pi,
        false,
        stepColor == null
            ? hopPaint
            : (Paint()
                ..color = stepColor
                ..style = PaintingStyle.stroke
                ..strokeWidth = 3),
      );
      if (hop.label != null) {
        final tp = _measure(hop.label!, color: markInk(hop.mark));
        // The label sits over the middle of the arch. Over a walk-through
        // hop narrower than its label it starts at the hop's foot and
        // runs the way the hop goes, clear of the hop before it; and it
        // moves up past any hop label already there.
        final narrow = stepColor != null && radius * 2 < tp.width - 2;
        // The next hop's arch starts right beside the label of a small one:
        // once that small hop is made, its label makes way.
        if (radius * 2 < tp.width + 8 &&
            hop.mark == DiagramMark.worked &&
            i < spec.hops.length - 1) {
          continue;
        }
        final forward = toX >= fromX;
        final left = !narrow
            ? cx - tp.width / 2
            : forward
            ? fromX + 3
            : fromX - 3 - tp.width;
        var rect = Rect.fromLTWH(
          left,
          lineY - rise - 8 - tp.height / 2,
          tp.width,
          tp.height,
        );
        if (stepColor != null) {
          while (rect.top > 0 &&
              hopLabels.any((r) => r.inflate(1).overlaps(rect))) {
            rect = rect.translate(0, -tp.height - 2);
          }
          hopLabels.add(rect);
        }
        tp.paint(canvas, rect.topLeft);
      }
    }
  }

  /// [color] is a walk-through ink: such a label is also bold.
  TextPainter _measure(String text, {Color? color}) => TextPainter(
    text: TextSpan(
      text: text,
      style: color == null
          ? textStyle
          : textStyle.copyWith(
              color: color,
              fontSize: (textStyle.fontSize ?? 12) + 1,
              fontWeight: FontWeight.w800,
            ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();

  static String _formatValue(num v) {
    final text = v == v.toInt() ? '${v.toInt()}' : v.toStringAsFixed(1);
    // A true minus, as in the prompts and the walk-through labels.
    return text.replaceFirst('-', '−');
  }

  @override
  bool shouldRepaint(_NumberLinePainter old) =>
      old.spec != spec ||
      old.lineColor != lineColor ||
      old.markColor != markColor ||
      old.hopColor != hopColor;
}
