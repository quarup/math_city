import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/presentation/theme/walkthrough_colors.dart';

/// Renders a [DoubleNumberLineSpec] as two horizontal number lines
/// stacked vertically with corresponding tick positions. Top and
/// bottom share the same horizontal ticks so the kid sees the i-th
/// tick on each line as one proportional pair.
class DoubleNumberLine extends StatelessWidget {
  const DoubleNumberLine({
    required this.spec,
    this.height = 158,
    this.minWidth = 240,
    super.key,
  });

  final DoubleNumberLineSpec spec;
  final double height;
  final double minWidth;

  @override
  Widget build(BuildContext context) {
    assert(
      spec.topValues.length == spec.bottomValues.length,
      'top and bottom values must align (same length)',
    );
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth.isFinite
            ? constraints.maxWidth.clamp(minWidth, double.infinity)
            : minWidth;
        return SizedBox(
          width: w,
          height: height,
          child: CustomPaint(
            painter: _DoubleNumberLinePainter(
              spec: spec,
              edge: theme.colorScheme.onSurface,
              labelStyle:
                  theme.textTheme.bodyMedium ?? const TextStyle(fontSize: 14),
              titleStyle:
                  theme.textTheme.labelLarge ?? const TextStyle(fontSize: 14),
            ),
          ),
        );
      },
    );
  }
}

class _DoubleNumberLinePainter extends CustomPainter {
  _DoubleNumberLinePainter({
    required this.spec,
    required this.edge,
    required this.labelStyle,
    required this.titleStyle,
  });

  final DoubleNumberLineSpec spec;
  final Color edge;
  final TextStyle labelStyle;
  final TextStyle titleStyle;

  /// From a line to the middle of its name: past the tick numbers, with a
  /// gap, so the name is not read as part of them.
  static const double _titleOffset = 38;

  @override
  void paint(Canvas canvas, Size size) {
    const padX = 24.0;
    final usableW = size.width - 2 * padX;
    final stroke = Paint()
      ..color = edge
      ..strokeWidth = 1.4;

    final n = spec.topValues.length;
    double xAt(int i) => padX + (i / (n - 1)) * usableW;

    // A titled line needs room for BOTH its title row and its tick
    // labels — 30px put the title's centre 2px from the canvas edge and
    // clipped it to the bottom halves of its glyphs.
    final topY = (spec.topLabel != null) ? 50.0 : 24.0;
    final botY = size.height - ((spec.bottomLabel != null) ? 50.0 : 24.0);

    // Axes.
    canvas
      ..drawLine(Offset(padX, topY), Offset(size.width - padX, topY), stroke)
      ..drawLine(Offset(padX, botY), Offset(size.width - padX, botY), stroke);

    // Ticks + labels.
    for (var i = 0; i < n; i++) {
      final x = xAt(i);
      canvas
        ..drawLine(Offset(x, topY - 5), Offset(x, topY + 5), stroke)
        ..drawLine(Offset(x, botY - 5), Offset(x, botY + 5), stroke);
      _drawText(
        canvas,
        '${spec.topValues[i]}',
        Offset(x, topY - 14),
        labelStyle,
      );
      final blank = i == spec.bottomBlankIndex;
      final blankInk = blank ? markInk(spec.bottomBlankMark) : null;
      if (blankInk != null) {
        // The value a step asks for: a `?` in an orange box.
        final box = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(x, botY + 15),
            width: 24,
            height: 20,
          ),
          const Radius.circular(5),
        );
        canvas
          ..drawRRect(box, Paint()..color = kStepAskingSoft)
          ..drawRRect(
            box,
            Paint()
              ..color = markStroke(spec.bottomBlankMark)!
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2,
          );
      }
      _drawText(
        canvas,
        blank ? '?' : '${spec.bottomValues[i]}',
        Offset(x, botY + 14),
        blankInk == null
            ? labelStyle
            : labelStyle.copyWith(
                color: blankInk,
                fontWeight: FontWeight.w800,
              ),
      );
    }

    // Walk-through: the step from each bottom value to the next, as an
    // arc over the gap with what is added written on it.
    final hopColor = markStroke(spec.bottomHopMark);
    if (hopColor != null) {
      final hopPaint = Paint()
        ..color = hopColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5;
      final half = (xAt(1) - xAt(0)) / 2;
      final rise = math.min<double>(half, 14);
      for (var i = 0; i < n - 1; i++) {
        final cx = xAt(i) + half;
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(cx, botY - 6),
            width: half * 2 - 6,
            height: rise * 2,
          ),
          math.pi,
          math.pi,
          false,
          hopPaint,
        );
        final label = spec.bottomHopLabel;
        if (label != null) {
          _drawText(
            canvas,
            label,
            Offset(cx, botY - 6 - rise - 10),
            labelStyle.copyWith(
              color: markInk(spec.bottomHopMark),
              fontWeight: FontWeight.w800,
            ),
          );
        }
      }
    }

    if (spec.topLabel != null) {
      _drawText(
        canvas,
        spec.topLabel!,
        Offset(padX, topY - _titleOffset),
        titleStyle,
        alignLeft: true,
      );
    }
    if (spec.bottomLabel != null) {
      _drawText(
        canvas,
        spec.bottomLabel!,
        Offset(padX, botY + _titleOffset),
        titleStyle,
        alignLeft: true,
      );
    }
  }

  void _drawText(
    Canvas canvas,
    String text,
    Offset pos,
    TextStyle style, {
    bool alignLeft = false,
  }) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    final dx = alignLeft ? pos.dx : pos.dx - tp.width / 2;
    tp.paint(canvas, Offset(dx, pos.dy - tp.height / 2));
  }

  @override
  bool shouldRepaint(_DoubleNumberLinePainter old) =>
      old.spec != spec || old.edge != edge;
}
