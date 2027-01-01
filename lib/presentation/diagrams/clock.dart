import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/presentation/theme/walkthrough_colors.dart';

/// Renders a [ClockSpec] as an analog clock face.
class Clock extends StatelessWidget {
  const Clock({required this.spec, this.size = 180, super.key});

  final ClockSpec spec;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final face = SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _ClockPainter(
          spec: spec,
          faceColor: theme.colorScheme.surface,
          rimColor: theme.colorScheme.outline,
          tickColor: theme.colorScheme.onSurface,
          hourHandColor: theme.colorScheme.primary,
          minuteHandColor: theme.colorScheme.tertiary,
          textStyle:
              theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ) ??
              const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        ),
      ),
    );
    if (spec.notes.isEmpty) return face;
    // Walk-through: what has been read off so far, under the face.
    final noteStyle =
        theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold) ??
        const TextStyle(fontSize: 14, fontWeight: FontWeight.bold);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        face,
        const SizedBox(height: 4),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final note in spec.notes)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: switch (note.mark) {
                    DiagramMark.none => null,
                    DiagramMark.asking => kStepAskingSoft,
                    DiagramMark.worked => kStepWorkedSoft,
                  },
                  border: Border.all(
                    color: markStroke(note.mark) ?? theme.colorScheme.outline,
                    width: 1.5,
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  note.text,
                  style: noteStyle.copyWith(
                    color: markInk(note.mark) ?? theme.colorScheme.onSurface,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _ClockPainter extends CustomPainter {
  _ClockPainter({
    required this.spec,
    required this.faceColor,
    required this.rimColor,
    required this.tickColor,
    required this.hourHandColor,
    required this.minuteHandColor,
    required this.textStyle,
  });

  final ClockSpec spec;
  final Color faceColor;
  final Color rimColor;
  final Color tickColor;
  final Color hourHandColor;
  final Color minuteHandColor;
  final TextStyle textStyle;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 4;

    // Face
    canvas
      ..drawCircle(center, radius, Paint()..color = faceColor)
      ..drawCircle(
        center,
        radius,
        Paint()
          ..color = rimColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );

    // Walk-through: the stretches of the rim being counted, over the rim
    // and under the ticks so the minute marks stay countable.
    for (final arc in spec.arcs) {
      final color = markStroke(arc.mark);
      if (color == null || arc.toMinute == arc.fromMinute) continue;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius - 3),
        -math.pi / 2 + arc.fromMinute * math.pi / 30,
        (arc.toMinute - arc.fromMinute) * math.pi / 30,
        false,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 7,
      );
    }

    // Hour numerals 1–12
    for (var h = 1; h <= 12; h++) {
      final theta = -math.pi / 2 + h * math.pi / 6;
      final r = radius * 0.78;
      final pos = Offset(
        center.dx + r * math.cos(theta),
        center.dy + r * math.sin(theta),
      );
      // Walk-through: the hour the kid read off stays ringed in green.
      final found = spec.hourHandMark == DiagramMark.worked && h == spec.hour;
      if (found) {
        canvas
          ..drawCircle(pos, 12, Paint()..color = kStepWorkedSoft)
          ..drawCircle(
            pos,
            12,
            Paint()
              ..color = kStepWorked
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2,
          );
      }
      final tp = TextPainter(
        text: TextSpan(
          text: '$h',
          style: textStyle.copyWith(
            color: found ? kStepWorkedDeep : tickColor,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(pos.dx - tp.width / 2, pos.dy - tp.height / 2));
    }

    // Minute ticks
    final tickPaint = Paint()
      ..color = tickColor
      ..strokeWidth = 1.4;
    for (var m = 0; m < 60; m++) {
      final theta = -math.pi / 2 + m * math.pi / 30;
      final outer = Offset(
        center.dx + radius * math.cos(theta),
        center.dy + radius * math.sin(theta),
      );
      final innerR = m % 5 == 0 ? radius - 8 : radius - 4;
      final inner = Offset(
        center.dx + innerR * math.cos(theta),
        center.dy + innerR * math.sin(theta),
      );
      canvas.drawLine(inner, outer, tickPaint);
    }

    // Hour hand: angle accounts for minute progress.
    final hour12 = spec.hour % 12;
    final hourAngle = -math.pi / 2 + (hour12 + spec.minute / 60) * math.pi / 6;
    final hourTip = Offset(
      center.dx + radius * 0.5 * math.cos(hourAngle),
      center.dy + radius * 0.5 * math.sin(hourAngle),
    );
    final minAngle = -math.pi / 2 + spec.minute * math.pi / 30;
    final minuteTip = Offset(
      center.dx + radius * 0.66 * math.cos(minAngle),
      center.dy + radius * 0.66 * math.sin(minAngle),
    );
    // Walk-through: a glow behind the hand a step asks about, so it
    // stands out from the other hand whatever their colors.
    for (final (mark, tip, width) in [
      (spec.hourHandMark, hourTip, 15.0),
      (spec.minuteHandMark, minuteTip, 13.0),
    ]) {
      if (mark != DiagramMark.asking) continue;
      canvas.drawLine(
        center,
        tip,
        Paint()
          ..color = kStepAsking.withValues(alpha: 0.35)
          ..strokeWidth = width
          ..strokeCap = StrokeCap.round,
      );
    }

    // The hands. The minute hand stops short of the numeral ring
    // (numerals sit at 0.78R; a 0.78R hand printed its tip on top of them).
    canvas
      ..drawLine(
        center,
        hourTip,
        Paint()
          ..color = markStroke(spec.hourHandMark) ?? hourHandColor
          ..strokeWidth = 5
          ..strokeCap = StrokeCap.round,
      )
      ..drawLine(
        center,
        minuteTip,
        Paint()
          ..color = markStroke(spec.minuteHandMark) ?? minuteHandColor
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round,
      )
      // Center pin
      ..drawCircle(center, 4, Paint()..color = tickColor);
  }

  @override
  bool shouldRepaint(_ClockPainter old) =>
      old.spec != spec ||
      old.faceColor != faceColor ||
      old.rimColor != rimColor ||
      old.tickColor != tickColor ||
      old.hourHandColor != hourHandColor ||
      old.minuteHandColor != minuteHandColor;
}
