import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/presentation/diagrams/picture_graph.dart';
import 'package:math_city/presentation/theme/walkthrough_colors.dart';

/// Renders a [BarChartSpec] as a vertical bar chart: title up top,
/// y-axis with gridlines every `scale` units on the left, one colored
/// bar per category, category label below each bar.
///
/// Sizes itself to fit the available width when the parent constraint is
/// narrower than the natural size (same approach as `CoordinatePlane`).
///
/// Walk-through states (plan.md Phase 15): a marked bar is orange (being
/// read) or green (read) with its note above it, a guide bar gets a dashed
/// level line across to the y-axis, and the axis numbers can be marked
/// while a step asks what they count by.
class BarChart extends StatelessWidget {
  const BarChart({
    required this.spec,
    this.barWidth = 36,
    this.barGap = 18,
    this.plotHeight = 180,
    this.room,
    super.key,
  });

  final BarChartSpec spec;
  final double barWidth;
  final double barGap;

  /// Height of the plot when there is no [room] to go by.
  final double plotHeight;

  /// The space the chart may fill, if known: the plot grows or shrinks to
  /// its height so that the numbers keep their size.
  final Size? room;

  /// Bars widen up to this much to use the width.
  static const _widest = 1.7;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const leftGutter = 36.0;
    const rightGutter = 12.0;
    const topGutter = 28.0;
    // Tall enough for two-line category labels ("paint cans" wraps).
    const bottomGutter = 42.0;
    final naturalBars =
        spec.labels.length * barWidth + (spec.labels.length + 1) * barGap;
    final footer = spec.footer;
    final space = room;
    final height = space == null
        ? plotHeight
        : (space.height -
                  topGutter -
                  bottomGutter -
                  (footer.isEmpty ? 0 : DiagramFooter.height))
              .clamp(130.0, 340.0);
    final chart = LayoutBuilder(
      builder: (context, constraints) {
        var stretch = 1.0;
        if (constraints.maxWidth.isFinite) {
          final availPlot = constraints.maxWidth - leftGutter - rightGutter;
          if (availPlot > 0) {
            stretch = math.min(_widest, availPlot / naturalBars);
          }
        }
        return SizedBox(
          width: naturalBars * stretch + leftGutter + rightGutter,
          height: height + topGutter + bottomGutter,
          child: CustomPaint(
            painter: _BarChartPainter(
              spec: spec,
              barWidth: barWidth * stretch,
              barGap: barGap * stretch,
              plotHeight: height,
              leftGutter: leftGutter,
              topGutter: topGutter,
              gridColor: theme.colorScheme.outlineVariant,
              axisColor: theme.colorScheme.onSurface,
              barColor: theme.colorScheme.primary,
              titleStyle: (theme.textTheme.titleSmall ?? const TextStyle())
                  .copyWith(fontSize: 16, fontWeight: FontWeight.bold),
              tickStyle: (theme.textTheme.labelSmall ?? const TextStyle())
                  .copyWith(fontSize: 13, letterSpacing: 0),
              labelStyle: (theme.textTheme.labelMedium ?? const TextStyle())
                  .copyWith(fontSize: 14, letterSpacing: 0),
            ),
          ),
        );
      },
    );
    if (footer.isEmpty) return chart;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        chart,
        DiagramFooter(text: footer, mark: spec.footerMark),
      ],
    );
  }
}

class _BarChartPainter extends CustomPainter {
  _BarChartPainter({
    required this.spec,
    required this.barWidth,
    required this.barGap,
    required this.plotHeight,
    required this.leftGutter,
    required this.topGutter,
    required this.gridColor,
    required this.axisColor,
    required this.barColor,
    required this.titleStyle,
    required this.tickStyle,
    required this.labelStyle,
  });

  final BarChartSpec spec;
  final double barWidth;
  final double barGap;
  final double plotHeight;
  final double leftGutter;
  final double topGutter;
  final Color gridColor;
  final Color axisColor;
  final Color barColor;
  final TextStyle titleStyle;
  final TextStyle tickStyle;
  final TextStyle labelStyle;

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    final axisPaint = Paint()
      ..color = axisColor
      ..strokeWidth = 1.6;
    final barPaint = Paint()..color = barColor;

    final plotLeft = leftGutter;
    final plotRight = size.width;
    final plotTop = topGutter;
    final plotBottom = topGutter + plotHeight;

    // Title centred over the plot area — with the full width to lay out
    // in, not one bar's worth ("Materials at the site" was ellipsised to
    // "Materi…" despite the card having room).
    _drawText(
      canvas,
      spec.title,
      Offset((plotLeft + plotRight) / 2, topGutter / 2),
      titleStyle,
      maxWidth: size.width,
    );

    // Horizontal gridlines at every multiple of scale up to maxY, plus
    // labels on the left for each tick.
    final ticks = spec.maxY ~/ spec.scale;
    double yFor(num v) => plotBottom - (v / spec.maxY) * plotHeight;
    final axisInk = markInk(spec.axisMark);
    if (spec.axisMark != DiagramMark.none) {
      // A soft strip behind the numbers, so "the numbers up the side" is
      // one thing to look at.
      final strip = RRect.fromRectAndRadius(
        Rect.fromLTRB(plotLeft - 26, plotTop - 9, plotLeft - 2, plotBottom + 9),
        const Radius.circular(6),
      );
      canvas
        ..drawRRect(
          strip,
          Paint()
            ..color = spec.axisMark == DiagramMark.asking
                ? kStepAskingSoft
                : kStepWorkedSoft,
        )
        ..drawRRect(
          strip,
          Paint()
            ..color = markStroke(spec.axisMark)!
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
    }
    // A tall scale on a low chart: smaller numbers first, then every
    // second one.
    final spacing = plotHeight / ticks;
    final numberSize = spacing.clamp(10, 13).toDouble();
    final numberStyle = tickStyle.copyWith(fontSize: numberSize, height: 1);
    final every = spacing < 9.5 ? 2 : 1;
    for (var i = 0; i <= ticks; i++) {
      final value = i * spec.scale;
      final y = yFor(value);
      canvas.drawLine(
        Offset(plotLeft, y),
        Offset(plotRight, y),
        i == 0 ? axisPaint : gridPaint,
      );
      if (i % every != 0) continue;
      _drawText(
        canvas,
        '$value',
        Offset(plotLeft - 14, y),
        axisInk == null
            ? numberStyle
            : numberStyle.copyWith(color: axisInk, fontWeight: FontWeight.bold),
      );
    }
    if (spec.axisNote.isNotEmpty) {
      // Left-aligned above the axis, clear of the centred title.
      final tp = TextPainter(
        text: TextSpan(
          text: spec.axisNote,
          style: tickStyle.copyWith(
            color: axisInk,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(2, topGutter / 2 - 6 - tp.height / 2));
    }
    // Bold left axis.
    canvas.drawLine(
      Offset(plotLeft, plotTop),
      Offset(plotLeft, plotBottom),
      axisPaint,
    );

    // A label that is one long word ("basketball") can't wrap, so when
    // the longest word is wider than a bar's slot every label shrinks to
    // fit rather than breaking mid-word into its neighbor.
    final slot = barWidth + barGap - 2;
    var widestWord = 0.0;
    for (final label in spec.labels) {
      for (final word in label.split(' ')) {
        final tp = TextPainter(
          text: TextSpan(text: word, style: labelStyle),
          textDirection: TextDirection.ltr,
        )..layout();
        widestWord = math.max(widestWord, tp.width);
      }
    }
    final fittedLabelStyle = widestWord > slot
        ? labelStyle.copyWith(
            // A little under the slot: at exactly its width the word
            // still broke before its last letter.
            fontSize: (labelStyle.fontSize ?? 12) * slot * 0.92 / widestWord,
          )
        : labelStyle;

    // Bars + category labels.
    for (var i = 0; i < spec.labels.length; i++) {
      final v = spec.values[i];
      final left = plotLeft + barGap + i * (barWidth + barGap);
      final top = yFor(v);
      final mark = i < spec.barMarks.length
          ? spec.barMarks[i]
          : DiagramMark.none;
      final stroke = markStroke(mark);
      if (v > 0) {
        canvas.drawRect(
          Rect.fromLTRB(left, top, left + barWidth, plotBottom),
          stroke == null ? barPaint : (Paint()..color = stroke),
        );
      }
      if (spec.guideBars.contains(i)) {
        _drawDashedLevel(canvas, plotLeft, left, top, stroke ?? kStepAsking);
      }
      final note = i < spec.barNotes.length ? spec.barNotes[i] : '';
      if (note.isNotEmpty) {
        _drawNote(canvas, note, Offset(left + barWidth / 2, top - 11), mark);
      }
      // Category label centred under the bar — two lines allowed, so
      // "paint cans" wraps instead of ellipsising to "paint c…".
      _drawText(
        canvas,
        spec.labels[i],
        Offset(left + barWidth / 2, plotBottom + 18),
        fittedLabelStyle,
        maxWidth: slot,
        maxLines: 2,
      );
    }
  }

  /// A dashed line at height [y] from the axis to the bar's left edge.
  void _drawDashedLevel(
    Canvas canvas,
    double fromX,
    double toX,
    double y,
    Color color,
  ) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.5;
    for (var x = fromX; x < toX; x += 8) {
      canvas.drawLine(Offset(x, y), Offset(math.min(x + 5, toX), y), paint);
    }
  }

  /// A bar's walk-through note on a soft pill, so a gridline behind it
  /// doesn't strike it through.
  void _drawNote(Canvas canvas, String text, Offset centre, DiagramMark mark) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: labelStyle.copyWith(
          fontSize: 15,
          fontWeight: FontWeight.bold,
          color: markInk(mark),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final pill = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: centre,
        width: math.max(tp.width + 8, 18),
        height: tp.height + 2,
      ),
      const Radius.circular(5),
    );
    canvas.drawRRect(
      pill,
      Paint()
        ..color = mark == DiagramMark.asking
            ? kStepAskingSoft
            : (mark == DiagramMark.worked
                  ? kStepWorkedSoft
                  : const Color(0xFFFFFFFF)),
    );
    tp.paint(
      canvas,
      Offset(centre.dx - tp.width / 2, centre.dy - tp.height / 2),
    );
  }

  void _drawText(
    Canvas canvas,
    String text,
    Offset centre,
    TextStyle style, {
    double? maxWidth,
    int maxLines = 1,
  }) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
      maxLines: maxLines,
      ellipsis: '…',
    )..layout(maxWidth: maxWidth ?? math.max(barWidth + barGap, 48));
    tp.paint(
      canvas,
      Offset(centre.dx - tp.width / 2, centre.dy - tp.height / 2),
    );
  }

  @override
  bool shouldRepaint(_BarChartPainter old) =>
      old.spec != spec ||
      old.barWidth != barWidth ||
      old.barGap != barGap ||
      old.plotHeight != plotHeight ||
      old.gridColor != gridColor ||
      old.axisColor != axisColor ||
      old.barColor != barColor;
}
