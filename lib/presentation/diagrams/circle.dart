import 'package:flutter/material.dart';
import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/presentation/theme/walkthrough_colors.dart';

/// Renders a [CircleSpec] as a circle at a fixed visual size with
/// optional radius / diameter line and numeric labels. Used by
/// `circle_circumference` and `area_circle`.
///
/// In a walk-through step the spec's marks color the part in question
/// (the radius, the line all the way across, the edge, the inside) orange
/// while it is asked about and green once it is worked out.
class Circle extends StatelessWidget {
  const Circle({required this.spec, this.size = 180, super.key});

  final CircleSpec spec;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _CirclePainter(
          spec: spec,
          edge: theme.colorScheme.onSurface,
          fill: theme.colorScheme.primary.withValues(alpha: 0.12),
          radiusColor: theme.colorScheme.primary,
          labelStyle:
              theme.textTheme.labelMedium ?? const TextStyle(fontSize: 12),
        ),
      ),
    );
  }
}

class _CirclePainter extends CustomPainter {
  _CirclePainter({
    required this.spec,
    required this.edge,
    required this.fill,
    required this.radiusColor,
    required this.labelStyle,
  });

  final CircleSpec spec;
  final Color edge;
  final Color fill;
  final Color radiusColor;
  final TextStyle labelStyle;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = Offset(size.width / 2, size.height / 2);
    final r = size.shortestSide / 2 - 18;
    final fillPaint = Paint()
      ..color = switch (spec.insideMark) {
        DiagramMark.none => fill,
        DiagramMark.asking => kStepAskingSoft,
        DiagramMark.worked => kStepWorkedSoft,
      };
    final stroke = Paint()
      ..color = markStroke(spec.rimMark) ?? edge
      ..strokeWidth = spec.rimMark == DiagramMark.none ? 1.6 : 4
      ..style = PaintingStyle.stroke;
    canvas
      ..drawCircle(centre, r, fillPaint)
      ..drawCircle(centre, r, stroke)
      // Centre dot.
      ..drawCircle(centre, 2.4, Paint()..color = edge);

    final diameterColor = markStroke(spec.diameterMark);
    if (diameterColor != null) {
      // Walk-through: the line all the way across, in the mark's color.
      canvas.drawLine(
        Offset(centre.dx - r, centre.dy),
        Offset(centre.dx + r, centre.dy),
        Paint()
          ..color = diameterColor
          ..strokeWidth = 3.5
          ..strokeCap = StrokeCap.round,
      );
      _drawText(
        canvas,
        spec.diameterMark == DiagramMark.worked
            ? 'd = ${2 * spec.radius}'
            : 'd = ?',
        Offset(centre.dx, centre.dy + 16),
        color: markInk(spec.diameterMark),
      );
    } else if (spec.showDiameter) {
      final diaStroke = Paint()
        ..color = radiusColor
        ..strokeWidth = 2;
      canvas.drawLine(
        Offset(centre.dx - r, centre.dy),
        Offset(centre.dx + r, centre.dy),
        diaStroke,
      );
      _drawText(
        canvas,
        'd = ${2 * spec.radius}',
        Offset(centre.dx, centre.dy + 14),
      );
    }

    if (spec.showRadius) {
      final marked = spec.radiusMark != DiagramMark.none;
      final radStroke = Paint()
        ..color = markStroke(spec.radiusMark) ?? radiusColor
        ..strokeWidth = marked ? 3.5 : 2
        ..strokeCap = marked ? StrokeCap.round : StrokeCap.butt;
      canvas.drawLine(centre, Offset(centre.dx + r, centre.dy), radStroke);
      _drawText(
        canvas,
        'r = ${spec.radius}',
        Offset(centre.dx + r / 2, centre.dy - (marked ? 14 : 12)),
        color: markInk(spec.radiusMark),
      );
    }

    final note = spec.workedNote;
    if (note != null) {
      _drawText(
        canvas,
        note,
        Offset(centre.dx, centre.dy + r * 0.55),
        color: kStepWorkedDeep,
      );
    }
  }

  /// [color] set means a walk-through label: bigger, bold, in that color.
  void _drawText(Canvas canvas, String text, Offset centre, {Color? color}) {
    final style = color == null
        ? labelStyle
        : labelStyle.copyWith(
            color: color,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          );
    final tp = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(
      canvas,
      Offset(centre.dx - tp.width / 2, centre.dy - tp.height / 2),
    );
  }

  @override
  bool shouldRepaint(_CirclePainter old) =>
      old.spec != spec ||
      old.edge != edge ||
      old.fill != fill ||
      old.radiusColor != radiusColor;
}
