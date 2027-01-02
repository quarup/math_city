import 'package:flutter/material.dart';
import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/presentation/theme/walkthrough_colors.dart';

/// Renders a [RulerSpec] as a horizontal ruler: numbered tick marks at
/// every whole unit (with the unit label after the last one), shorter
/// unlabelled ticks at every subdivision, and a coloured "object" bar
/// drawn above the ruler from 0 to the marked length.
///
/// Sizes itself to the available width when constrained.
class Ruler extends StatelessWidget {
  const Ruler({
    required this.spec,
    this.height = 90,
    this.minWidthPerUnit = 38,
    super.key,
  });

  final RulerSpec spec;
  final double height;
  final double minWidthPerUnit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final labelStyle =
            theme.textTheme.labelSmall ?? const TextStyle(fontSize: 11);
        final unit = TextPainter(
          text: TextSpan(text: spec.unitLabel, style: labelStyle),
          textDirection: TextDirection.ltr,
        )..layout();
        // Room at the right for the end of the ruler and the unit.
        final right = _bodyEnd + _unitGap + unit.width + 4;
        final natural = spec.totalLength * minWidthPerUnit + _padLeft + right;
        final width = constraints.maxWidth.isFinite
            ? (constraints.maxWidth < natural ? constraints.maxWidth : natural)
            : natural;
        return SizedBox(
          width: width,
          height: height,
          child: CustomPaint(
            painter: _RulerPainter(
              spec: spec,
              barColor: theme.colorScheme.primary,
              edgeColor: theme.colorScheme.onSurface,
              tickColor: theme.colorScheme.onSurface,
              labelStyle: labelStyle,
              padRight: right,
            ),
          ),
        );
      },
    );
  }
}

/// How far the ruler's body goes on past its first and last tick, so their
/// numbers stand centered under them.
const double _bodyEnd = 10;

/// Space between the end of the ruler and its unit.
const double _unitGap = 5;

const double _padLeft = _bodyEnd + 4;

class _RulerPainter extends CustomPainter {
  _RulerPainter({
    required this.spec,
    required this.barColor,
    required this.edgeColor,
    required this.tickColor,
    required this.labelStyle,
    required this.padRight,
  });

  final RulerSpec spec;
  final Color barColor;
  final Color edgeColor;
  final Color tickColor;
  final TextStyle labelStyle;
  final double padRight;

  @override
  void paint(Canvas canvas, Size size) {
    const barTop = 10.0;
    const barHeight = 18.0;
    const rulerTop = 38.0;
    const rulerHeight = 32.0;

    final usableW = size.width - _padLeft - padRight;
    double xFor(num v) => _padLeft + (v / spec.totalLength) * usableW;

    // Coloured bar above the ruler representing the measured object.
    final markedDisplay = spec.markedLength / spec.subdivisions;
    final barRect = Rect.fromLTRB(
      xFor(0),
      barTop,
      xFor(markedDisplay),
      barTop + barHeight,
    );
    canvas.drawRect(barRect, Paint()..color = barColor);
    // Divide the bar at every whole unit so it reads as a row of
    // same-size unit blocks (measure_length_units asks the kid to
    // count them), not one undifferentiated strip.
    final dividerPaint = Paint()
      ..color = edgeColor.withValues(alpha: 0.55)
      ..strokeWidth = 1.2;
    for (var u = 1; u < markedDisplay; u++) {
      final x = xFor(u);
      canvas.drawLine(
        Offset(x, barTop),
        Offset(x, barTop + barHeight),
        dividerPaint,
      );
    }

    // Walk-through: each unit block of the bar outlined, to be counted.
    final blockColor = markStroke(spec.barMark);
    if (blockColor != null) {
      final blockPaint = Paint()
        ..color = blockColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3;
      for (var u = 0; u < markedDisplay; u++) {
        final right = u + 1 < markedDisplay ? u + 1 : markedDisplay;
        canvas.drawRect(
          Rect.fromLTRB(
            xFor(u),
            barTop,
            xFor(right),
            barTop + barHeight,
          ).deflate(1.5),
          blockPaint,
        );
      }
    }

    // Ruler body.
    final rulerRect = Rect.fromLTRB(
      xFor(0) - _bodyEnd,
      rulerTop,
      xFor(spec.totalLength) + _bodyEnd,
      rulerTop + rulerHeight,
    );
    canvas.drawRect(
      rulerRect,
      Paint()
        ..color = edgeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );

    final tickPaint = Paint()
      ..color = tickColor
      ..strokeWidth = 1.2;

    final totalSubdivs = spec.totalLength * spec.subdivisions;
    for (var i = 0; i <= totalSubdivs; i++) {
      final v = i / spec.subdivisions;
      final x = xFor(v);
      final isWhole = i % spec.subdivisions == 0;
      final tickH = isWhole ? 12.0 : 6.0;
      canvas.drawLine(
        Offset(x, rulerTop),
        Offset(x, rulerTop + tickH),
        tickPaint,
      );
      if (isWhole) {
        // Walk-through: a tick the kid has read off keeps a green number.
        final found = spec.marks.any(
          (m) => m.position == i && m.mark == DiagramMark.worked,
        );
        final at = Offset(x, rulerTop + tickH + 8);
        if (found) {
          canvas.drawCircle(at, 8.5, Paint()..color = kStepWorkedSoft);
        }
        _drawLabel(
          canvas,
          '${v.toInt()}',
          at,
          style: found
              ? labelStyle.copyWith(
                  color: kStepWorkedDeep,
                  fontWeight: FontWeight.bold,
                )
              : null,
        );
      }
    }

    // Walk-through: lines dropped from the bar onto the ruler.
    for (final m in spec.marks) {
      final color = markStroke(m.mark);
      if (color == null) continue;
      final x = xFor(m.position / spec.subdivisions);
      final paint = Paint()
        ..color = color
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round;
      const top = barTop - 7;
      const bottom = rulerTop + 13;
      if (m.mark == DiagramMark.worked) {
        canvas.drawLine(Offset(x, top), Offset(x, bottom), paint);
      } else {
        for (var y = top; y < bottom; y += 8) {
          final end = y + 4.5 < bottom ? y + 4.5 : bottom;
          canvas.drawLine(Offset(x, y), Offset(x, end), paint);
        }
      }
    }
    // Unit label after the end of the ruler.
    _drawLabel(
      canvas,
      spec.unitLabel,
      Offset(
        xFor(spec.totalLength) + _bodyEnd + _unitGap,
        rulerTop + rulerHeight / 2,
      ),
      alignLeft: true,
    );
  }

  void _drawLabel(
    Canvas canvas,
    String text,
    Offset pos, {
    bool alignLeft = false,
    TextStyle? style,
  }) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: style ?? labelStyle),
      textDirection: TextDirection.ltr,
    )..layout();
    final dx = alignLeft ? pos.dx : pos.dx - tp.width / 2;
    tp.paint(canvas, Offset(dx, pos.dy - tp.height / 2));
  }

  @override
  bool shouldRepaint(_RulerPainter old) =>
      old.spec != spec ||
      old.barColor != barColor ||
      old.edgeColor != edgeColor ||
      old.tickColor != tickColor;
}
