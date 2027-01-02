import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/domain/questions/fraction.dart';
import 'package:math_city/presentation/theme/walkthrough_colors.dart';

/// Renders a [DotPlotSpec] as a horizontal axis (with one tick per integer
/// from `minX` to `maxX`) and a vertical stack of dots above each tick
/// representing the count of that value in the data.
///
/// Sizes itself to fit the available width when the parent constraint is
/// narrower than the natural width.
///
/// Walk-through highlights ([DotPlotSpec.columnMarks], [DotPlotSpec.notes])
/// color single columns orange (asked about) or green (worked out), write
/// a count or value above a stack and a value under its tick, and keep
/// worked-out lines under the plot. The plot grows taller to hold them.
class DotPlot extends StatelessWidget {
  const DotPlot({
    required this.spec,
    this.tickSpacing = 36,
    this.dotRadius = 6,
    super.key,
  });

  final DotPlotSpec spec;
  final double tickSpacing;
  final double dotRadius;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const leftGutter = 16.0;
    const rightGutter = 16.0;
    const topGutter = 28.0;
    // 44 for ticks + axis label; the key line under it needs 18 more.
    final bottomGutter = spec.observationNoun == null ? 44.0 : 62.0;

    final ticks = spec.maxX - spec.minX + 1;
    final naturalWidth = (ticks - 1) * tickSpacing;

    final counts = <int, int>{};
    for (final v in spec.values) {
      counts[v] = (counts[v] ?? 0) + 1;
    }
    final tallestStack = counts.values.fold<int>(0, math.max);

    return LayoutBuilder(
      builder: (context, constraints) {
        var ts = tickSpacing;
        if (constraints.maxWidth.isFinite) {
          final avail = constraints.maxWidth - leftGutter - rightGutter;
          if (avail > 0 && naturalWidth > avail) {
            ts = avail / (ticks - 1);
          }
        }
        // Dots shrink with the tick spacing so neighbouring stacks never
        // merge into each other on a squeezed axis. 0.38·ts keeps a
        // visible gap (~a quarter of the spacing) between stacks at
        // consecutive ticks — at ts/2 the dots touched and two singles
        // read as one two-dot stack.
        final r = math.min(dotRadius, math.max(ts * 0.38, 2.5));
        final dotGap = r * 2.2;
        final usableW = (ticks - 1) * ts;
        final width = usableW + leftGutter + rightGutter;

        // Walk-through labels above the stacks, and the lines under the
        // plot. Both are laid out here because they change the height.
        final labelStyle =
            (theme.textTheme.labelMedium ?? const TextStyle(fontSize: 12))
                .copyWith(fontWeight: FontWeight.bold);
        final labels = _layoutLabels(
          spec: spec,
          counts: counts,
          style: labelStyle,
          defaultInk: theme.colorScheme.onSurface,
          xFor: (v) => leftGutter + (v - spec.minX) * ts,
          stackTop: (count) => count == 0 ? 0 : count * dotGap + _dotLift,
          dotRadius: r,
          width: width,
        );
        final labelsTop = labels.fold<double>(
          0,
          (top, l) => math.max(top, l.bottom + l.painter.height),
        );
        final noteLines = _layoutNotes(
          spec.notes,
          style: labelStyle.copyWith(fontSize: 13),
          defaultInk: theme.colorScheme.onSurface,
          width: width - 8,
        );

        final plotHeight = math.max(
          math.max(tallestStack, 1) * dotGap + _dotLift,
          labelsTop,
        );
        return SizedBox(
          width: width,
          height:
              plotHeight +
              topGutter +
              bottomGutter +
              noteLines.length * _noteLineHeight,
          child: CustomPaint(
            painter: _DotPlotPainter(
              spec: spec,
              counts: counts,
              tickSpacing: ts,
              dotRadius: r,
              dotGap: dotGap,
              plotHeight: plotHeight,
              leftGutter: leftGutter,
              topGutter: topGutter,
              axisColor: theme.colorScheme.onSurface,
              dotColor: theme.colorScheme.primary,
              labels: labels,
              noteLines: noteLines,
              notesTop: plotHeight + topGutter + bottomGutter,
              markedTickStyle:
                  (theme.textTheme.labelSmall ?? const TextStyle(fontSize: 11))
                      .copyWith(fontWeight: FontWeight.bold, fontSize: 12),
              titleStyle:
                  (theme.textTheme.titleSmall ?? const TextStyle(fontSize: 13))
                      .copyWith(fontWeight: FontWeight.bold),
              tickStyle:
                  theme.textTheme.labelSmall ?? const TextStyle(fontSize: 11),
              axisLabelStyle:
                  theme.textTheme.labelMedium ?? const TextStyle(fontSize: 12),
              keyStyle:
                  (theme.textTheme.labelSmall ?? const TextStyle(fontSize: 11))
                      .copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
        );
      },
    );
  }
}

/// How far the lowest dot of a stack floats above the axis: clear of the
/// ticks, which reach 5 up.
const double _dotLift = 7;

/// Height of one line of walk-through notes under the plot.
const double _noteLineHeight = 20;

/// A walk-through label above a stack, placed: its center x, and how far
/// its bottom edge is above the axis.
class _PlacedLabel {
  _PlacedLabel({
    required this.painter,
    required this.x,
    required this.columnX,
    required this.bottom,
    required this.stackTop,
  });

  final TextPainter painter;
  final double x;
  final double columnX;
  final double bottom;
  final double stackTop;

  Rect get rect => Rect.fromLTWH(
    x - painter.width / 2,
    bottom,
    painter.width,
    painter.height,
  );
}

/// Places every column label just above its own stack, then lifts it
/// until it is clear of the labels already placed and of the neighboring
/// stacks: on a squeezed axis two columns can be a few pixels apart.
/// Heights are measured upward from the axis.
List<_PlacedLabel> _layoutLabels({
  required DotPlotSpec spec,
  required Map<int, int> counts,
  required TextStyle style,
  required Color defaultInk,
  required double Function(int v) xFor,
  required double Function(int count) stackTop,
  required double dotRadius,
  required double width,
}) {
  final marks = [
    for (final m in spec.columnMarks)
      if (m.label != null) m,
  ]..sort((a, b) => a.value.compareTo(b.value));
  if (marks.isEmpty) return const [];

  final stacks = <int, Rect>{
    for (final e in counts.entries)
      e.key: Rect.fromLTRB(
        xFor(e.key) - dotRadius,
        0,
        xFor(e.key) + dotRadius,
        stackTop(e.value),
      ),
  };
  final placed = <_PlacedLabel>[];
  for (final m in marks) {
    final tp = TextPainter(
      text: TextSpan(
        text: m.label,
        style: style.copyWith(color: markInk(m.dots) ?? defaultInk),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    final columnX = xFor(m.value);
    final half = tp.width / 2;
    final x = half * 2 >= width ? width / 2 : columnX.clamp(half, width - half);
    final top = stackTop(counts[m.value] ?? 0);
    var bottom = top + 3;
    bool blocked() {
      final r = Rect.fromLTWH(x - half, bottom, tp.width, tp.height).inflate(2);
      if (placed.any((p) => p.rect.overlaps(r))) return true;
      return stacks.entries.any(
        (e) => e.key != m.value && e.value.overlaps(r),
      );
    }

    while (blocked()) {
      bottom += 4;
    }
    placed.add(
      _PlacedLabel(
        painter: tp,
        x: x,
        columnX: columnX,
        bottom: bottom,
        stackTop: top,
      ),
    );
  }
  return placed;
}

/// Breaks the notes into centered lines no wider than [width].
List<List<TextPainter>> _layoutNotes(
  List<DotPlotNote> notes, {
  required TextStyle style,
  required Color defaultInk,
  required double width,
}) {
  const gap = 18.0;
  final lines = <List<TextPainter>>[];
  var used = 0.0;
  for (final n in notes) {
    final tp = TextPainter(
      text: TextSpan(
        text: n.text,
        style: style.copyWith(color: markInk(n.mark) ?? defaultInk),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    if (lines.isEmpty || used + gap + tp.width > width) {
      lines.add([tp]);
      used = tp.width;
    } else {
      lines.last.add(tp);
      used += gap + tp.width;
    }
  }
  return lines;
}

class _DotPlotPainter extends CustomPainter {
  _DotPlotPainter({
    required this.spec,
    required this.counts,
    required this.tickSpacing,
    required this.dotRadius,
    required this.dotGap,
    required this.plotHeight,
    required this.leftGutter,
    required this.topGutter,
    required this.axisColor,
    required this.dotColor,
    required this.labels,
    required this.noteLines,
    required this.notesTop,
    required this.markedTickStyle,
    required this.titleStyle,
    required this.tickStyle,
    required this.axisLabelStyle,
    required this.keyStyle,
  });

  final DotPlotSpec spec;
  final Map<int, int> counts;
  final double tickSpacing;
  final double dotRadius;
  final double dotGap;
  final double plotHeight;
  final double leftGutter;
  final double topGutter;
  final Color axisColor;
  final Color dotColor;
  final List<_PlacedLabel> labels;
  final List<List<TextPainter>> noteLines;
  final double notesTop;
  final TextStyle markedTickStyle;
  final TextStyle titleStyle;
  final TextStyle tickStyle;
  final TextStyle axisLabelStyle;
  final TextStyle keyStyle;

  @override
  void paint(Canvas canvas, Size size) {
    final axisPaint = Paint()
      ..color = axisColor
      ..strokeWidth = 1.6;
    final dotPaint = Paint()..color = dotColor;

    final axisY = topGutter + plotHeight;
    final ticks = spec.maxX - spec.minX + 1;

    // Title centred over the plot.
    _drawText(
      canvas,
      spec.title,
      Offset(size.width / 2, topGutter / 2),
      titleStyle,
    );

    // Horizontal axis with tick marks at every integer.
    canvas.drawLine(
      Offset(leftGutter, axisY),
      Offset(leftGutter + (ticks - 1) * tickSpacing, axisY),
      axisPaint,
    );

    double xFor(int v) => leftGutter + (v - spec.minX) * tickSpacing;

    // Major ticks at whole-number positions (v % denominator == 0) get a
    // longer tick + numeric label. Minor ticks (subdivisions) get a short
    // tick only — kids learning line plots count the subdivisions
    // themselves rather than reading every fractional label.
    //
    // On a squeezed axis (say 0..47 in phone width) labelling every whole
    // number smears the labels into each other, so the labels are thinned
    // to a "nice" step that keeps them at least a label-width apart.
    final majorSpacing = tickSpacing * spec.denominator;
    var widest = 0.0;
    for (var v = spec.minX; v <= spec.maxX; v++) {
      if (v % spec.denominator != 0) continue;
      widest = math.max(widest, _measure('${v ~/ spec.denominator}').width);
    }
    var labelStep = 1;
    for (final s in const [1, 2, 5, 10, 20, 25, 50]) {
      labelStep = s;
      if (majorSpacing * s >= widest + 8) break;
    }
    // Walk-through: a marked tick shows `?` (asked) or its value (worked)
    // in the mark's color, on minor ticks too. Plain numbers that would
    // touch one are left out.
    final markedTicks = <int, TextPainter>{};
    for (final m in spec.columnMarks) {
      final ink = markInk(m.tick);
      if (ink == null) continue;
      markedTicks[m.value] = _measureWith(
        m.tick == DiagramMark.asking
            ? '?'
            : Fraction(m.value, spec.denominator).toMixed(),
        markedTickStyle.copyWith(color: ink),
      );
    }
    bool hiddenByMark(int v, double labelWidth) => markedTicks.entries.any(
      (e) =>
          (xFor(e.key) - xFor(v)).abs() < (e.value.width + labelWidth) / 2 + 10,
    );

    for (var v = spec.minX; v <= spec.maxX; v++) {
      final x = xFor(v);
      final isMajor = v % spec.denominator == 0;
      final marked = markedTicks[v];
      final tickLen = isMajor || marked != null ? 5.0 : 3.0;
      canvas.drawLine(
        Offset(x, axisY - tickLen),
        Offset(x, axisY + tickLen),
        marked == null
            ? axisPaint
            : (Paint()
                ..color = marked.text!.style!.color!
                ..strokeWidth = 2.6),
      );
      if (marked != null) {
        final left = (x - marked.width / 2).clamp(
          0.0,
          math.max(0.0, size.width - marked.width),
        );
        marked.paint(
          canvas,
          Offset(left.toDouble(), axisY + 14 - marked.height / 2),
        );
      } else if (isMajor && (v ~/ spec.denominator) % labelStep == 0) {
        final text = '${v ~/ spec.denominator}';
        if (markedTicks.isNotEmpty && hiddenByMark(v, _measure(text).width)) {
          continue;
        }
        _drawText(canvas, text, Offset(x, axisY + 14), tickStyle);
      }
    }

    // Walk-through: a hop over each part of the first unit.
    final hopColor = markStroke(spec.firstUnit);
    if (hopColor != null) {
      final hop = Paint()
        ..color = hopColor
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      for (var i = 0; i < spec.denominator; i++) {
        final from = xFor(spec.minX + i);
        final to = xFor(spec.minX + i + 1);
        canvas.drawArc(
          Rect.fromLTRB(from + 1.5, axisY - 20, to - 1.5, axisY + 8),
          math.pi,
          math.pi,
          false,
          hop,
        );
      }
    }

    // Axis label below the tick numbers.
    _drawText(
      canvas,
      spec.axisLabel,
      Offset(size.width / 2, axisY + 32),
      axisLabelStyle,
    );

    // Key below the axis label: a sample dot and what one dot means.
    // Without it nothing on screen says a dot is a family / a pencil,
    // and the reader is left to infer it from the prompt.
    final noun = spec.observationNoun;
    if (noun != null) {
      final label = '= 1 $noun';
      final tp = _measureWith(label, keyStyle);
      const keyGap = 6.0;
      final keyR = math.min<double>(dotRadius, 5);
      final totalW = keyR * 2 + keyGap + tp.width;
      final left = (size.width - totalW) / 2;
      final cy = axisY + 50;
      canvas.drawCircle(Offset(left + keyR, cy), keyR, dotPaint);
      tp.paint(canvas, Offset(left + keyR * 2 + keyGap, cy - tp.height / 2));
    }

    // Dots: stack `count` dots vertically above each integer with `count > 0`.
    final dotMarks = {for (final m in spec.columnMarks) m.value: m.dots};
    counts.forEach((v, count) {
      final x = xFor(v);
      final marked = markStroke(dotMarks[v] ?? DiagramMark.none);
      final paint = marked == null ? dotPaint : (Paint()..color = marked);
      // A lone marked dot on a squeezed axis is drawn a little bigger,
      // or its color cannot be made out.
      final radius = marked != null && count == 1
          ? math.max<double>(dotRadius, 4)
          : dotRadius;
      for (var i = 0; i < count; i++) {
        final cy = axisY - radius - i * dotGap - _dotLift;
        canvas.drawCircle(Offset(x, cy), radius, paint);
      }
    });

    // Walk-through labels above the stacks. One lifted clear of its
    // neighbors keeps a thin line back to its own column.
    for (final l in labels) {
      final ink = l.painter.text!.style!.color!;
      if (l.bottom - l.stackTop > 8 || (l.x - l.columnX).abs() > 1) {
        canvas.drawLine(
          Offset(l.columnX, axisY - l.stackTop - 2),
          Offset(l.x, axisY - l.bottom),
          Paint()
            ..color = ink.withValues(alpha: 0.5)
            ..strokeWidth = 1,
        );
      }
      l.painter.paint(
        canvas,
        Offset(
          l.x - l.painter.width / 2,
          axisY - l.bottom - l.painter.height,
        ),
      );
    }

    // Walk-through notes under the plot, each line centered.
    const noteGap = 18.0;
    for (final (i, line) in noteLines.indexed) {
      final natural =
          line.fold<double>(0, (w, tp) => w + tp.width) +
          noteGap * (line.length - 1);
      // A single note wider than the plot is shrunk to fit.
      final scale = math.min(1, (size.width - 8) / natural).toDouble();
      final cy = notesTop + (i + 0.5) * _noteLineHeight;
      canvas
        ..save()
        ..translate(size.width / 2, cy)
        ..scale(scale);
      var x = -natural / 2;
      for (final tp in line) {
        tp.paint(canvas, Offset(x, -tp.height / 2));
        x += tp.width + noteGap;
      }
      canvas.restore();
    }
  }

  void _drawText(Canvas canvas, String text, Offset centre, TextStyle style) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
      maxLines: 1,
      ellipsis: '…',
    )..layout();
    tp.paint(
      canvas,
      Offset(centre.dx - tp.width / 2, centre.dy - tp.height / 2),
    );
  }

  TextPainter _measure(String text) => _measureWith(text, tickStyle);

  TextPainter _measureWith(String text, TextStyle style) => TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
  )..layout();

  @override
  bool shouldRepaint(_DotPlotPainter old) =>
      old.spec != spec ||
      old.tickSpacing != tickSpacing ||
      old.dotRadius != dotRadius ||
      old.dotGap != dotGap ||
      old.plotHeight != plotHeight ||
      old.axisColor != axisColor ||
      old.dotColor != dotColor ||
      old.keyStyle != keyStyle;
}
