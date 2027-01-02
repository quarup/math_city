import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/presentation/theme/walkthrough_colors.dart';

/// Renders a [ScaleSceneSpec]: an everyday object to scale beside a
/// grown-up or a finger, optionally with a ruler along it and with the
/// size of the player's wrong answer ([missed]) drawn at the same scale.
class ScaleScene extends StatelessWidget {
  const ScaleScene({
    required this.spec,
    this.missed = const [],
    this.height = 220,
    super.key,
  });

  final ScaleSceneSpec spec;

  /// Wrong answers given so far; the last one that is a size is drawn.
  final List<String> missed;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    String? wrong;
    for (final answer in missed) {
      final cm = spec.candidates[answer];
      if (cm != null && cm != spec.lengthCm) wrong = answer;
    }
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(
          painter: _ScaleScenePainter(
            spec: spec,
            wrong: wrong,
            ink: theme.colorScheme.onSurface,
            wrongInk: theme.colorScheme.error,
            textStyle:
                theme.textTheme.bodyMedium ?? const TextStyle(fontSize: 14),
          ),
        ),
      ),
    );
  }
}

/// How large each object is drawn across its measured direction, in
/// centimeters (the measured one comes from the spec).
const _thicknessCm = <SceneObject, double>{
  SceneObject.bed: 75,
  SceneObject.fork: 2.6,
  SceneObject.crayon: 1,
  SceneObject.swimmingPool: 700,
  SceneObject.pictureBook: 20,
  SceneObject.car: 145,
  SceneObject.pencil: 0.8,
  SceneObject.doorway: 90,
  SceneObject.paperClip: 0.8,
  SceneObject.schoolBus: 300,
  SceneObject.notebookPaper: 21,
  SceneObject.marker: 1.6,
};

class _ScaleScenePainter extends CustomPainter {
  _ScaleScenePainter({
    required this.spec,
    required this.wrong,
    required this.ink,
    required this.wrongInk,
    required this.textStyle,
  });

  final ScaleSceneSpec spec;
  final String? wrong;
  final Color ink;
  final Color wrongInk;
  final TextStyle textStyle;

  /// Room beside an upright object for the wrong answer and its words.
  static const _wrongUpRoom = 124.0;

  /// Free space at the right, for half of the ruler's last number and its
  /// unit.
  double get _edge => spec.showRuler && !spec.tall ? 46 : 12;

  /// Space between the helper and an object lying on the ground.
  double get _lyingGap => spec.showRuler ? 20 : 12;

  // The helper: a grown-up, or a finger standing on its base.
  double get _helperH => spec.inMeters ? 170 : 4.5;
  double get _helperW => spec.inMeters ? 50 : 1;
  String get _helperLabel => spec.inMeters ? 'grown-up' : '1 cm finger';

  /// Outlines thin out with the object, or a small one turns into a blot.
  double _stroke = 1.6;

  Paint get _line => Paint()
    ..color = ink
    ..style = PaintingStyle.stroke
    ..strokeWidth = _stroke
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round;

  @override
  void paint(Canvas canvas, Size size) {
    final length = spec.lengthCm.toDouble();
    final across = _thicknessCm[spec.object]!;
    final objW = spec.tall ? across : length;
    final objH = spec.tall ? length : across;
    final wrongCm = wrong == null ? null : spec.candidates[wrong]!.toDouble();
    // A size up to 12 times too big still fits by zooming out; beyond that
    // the object would vanish, so the bar runs off the picture instead. It
    // also does when there is a ruler to read, which zooming out would blur.
    final fits =
        wrongCm != null && wrongCm <= length * (spec.showRuler ? 1 : 12);
    final shownWrong = fits ? wrongCm : 0.0;

    const top = 22.0;
    const bottom = 20.0; // the helper's name
    const rulerRoom = 34.0;
    const wrongRoom = 40.0;
    final ruler = spec.showRuler;
    final name = _text(_helperLabel);
    // Room for the helper's name, never so much that the object has none.
    final helperMin = math.min<double>(name.width + 8, size.width * 0.3);

    double scale;
    double helperPx;
    if (spec.tall) {
      final h = size.height - top - bottom;
      scale = h / math.max(math.max(objH, _helperH), shownWrong);
      helperPx = math.max(helperMin, _helperW * scale);
      final room =
          size.width -
          helperPx -
          (ruler ? 40 : 12) -
          (wrong == null ? 0 : _wrongUpRoom);
      scale = math.min(scale, room / objW);
    } else {
      final h =
          size.height -
          top -
          math.max(bottom, ruler ? rulerRoom : 0) -
          (wrong == null ? 0 : wrongRoom);
      scale = h / math.max(objH, _helperH);
      final w = size.width - helperMin - _lyingGap - _edge;
      scale = math.min(scale, w / math.max(objW, shownWrong));
      helperPx = math.max(helperMin, _helperW * scale);
    }

    final wPx = objW * scale;
    final hPx = objH * scale;
    final used = spec.tall
        ? helperPx +
              (ruler ? 40 : 12) +
              wPx +
              (wrong == null ? 0 : _wrongUpRoom)
        : helperPx + _lyingGap + math.max(wPx, shownWrong * scale);
    final left = math.max<double>(
      0,
      (size.width - used - (spec.tall ? 0 : _edge)) / 2,
    );
    final contentH = math.max(
      math.max(hPx, _helperH * scale),
      spec.tall ? shownWrong * scale : 0,
    );
    final ground = spec.tall ? size.height - bottom : top + contentH;

    // Lying objects are short: center the whole scene in its box.
    final below = spec.tall
        ? bottom
        : math.max(bottom, ruler ? rulerRoom : 0) +
              (wrong == null ? 0 : wrongRoom);
    canvas
      ..save()
      ..translate(
        0,
        spec.tall ? 0 : math.max(0, (size.height - contentH - below) / 2 - top),
      );

    // The helper, with its name under it.
    final helper = Rect.fromLTWH(
      left + (helperPx - _helperW * scale) / 2,
      ground - _helperH * scale,
      _helperW * scale,
      _helperH * scale,
    );
    if (spec.inMeters) {
      _paintGrownUp(canvas, helper);
    } else {
      _paintFinger(canvas, helper);
    }
    name.paint(
      canvas,
      Offset(left + (helperPx - name.width) / 2, ground + 2),
    );

    final objLeft =
        left +
        helperPx +
        (!spec.tall
            ? _lyingGap
            : ruler
            ? 40
            : 12);
    final object = Rect.fromLTWH(objLeft, ground - hPx, wPx, hPx);
    _stroke = (object.longestSide * 0.02).clamp(0.4, 1.6);
    _paintObject(canvas, object);
    _stroke = 1.6;

    if (ruler) {
      if (spec.tall) {
        _paintRulerUp(canvas, objLeft - 8, ground, scale);
      } else {
        _paintRulerAlong(canvas, objLeft, ground + 6, scale);
      }
    }
    if (wrong != null) {
      if (spec.tall) {
        _paintWrongUp(canvas, object.right + 14, ground, scale, top, fits);
      } else {
        _paintWrongAlong(
          canvas,
          objLeft,
          ground + (ruler ? rulerRoom : bottom) + 4,
          scale,
          size.width,
          fits,
        );
      }
    }
    canvas.restore();
  }

  // ------------------------------------------------------------- ruler

  /// The ruler's units: centimeters per unit, the unit's short name, and
  /// how many units between labels.
  (double, String, int) get _units {
    final unit = spec.inMeters ? 100.0 : 1.0;
    final count = spec.lengthCm / unit;
    return (unit, spec.inMeters ? 'm' : 'cm', count <= 5 ? 1 : 5);
  }

  void _paintRulerAlong(Canvas canvas, double x0, double y, double scale) {
    final (unit, short, step) = _units;
    final count = (spec.lengthCm / unit).round();
    final paint = _line..color = kStepAsking;
    final end = x0 + count * unit * scale;
    canvas.drawLine(Offset(x0, y), Offset(end, y), paint..strokeWidth = 2);
    for (var i = 0; i <= count; i++) {
      final x = x0 + i * unit * scale;
      final labeled = i % step == 0 || i == count;
      canvas.drawLine(Offset(x, y), Offset(x, y + (labeled ? 9 : 5)), paint);
      if (!labeled) continue;
      final t = _text('$i', color: kStepAskingDeep);
      t.paint(canvas, Offset(x - t.width / 2, y + 9));
      if (i < count) continue;
      // The unit goes after the last number.
      _text(
        short,
        color: kStepAskingDeep,
      ).paint(canvas, Offset(x + t.width / 2 + 5, y + 9));
    }
  }

  void _paintRulerUp(Canvas canvas, double x, double ground, double scale) {
    final (unit, short, step) = _units;
    final count = (spec.lengthCm / unit).round();
    final paint = _line
      ..color = kStepAsking
      ..strokeWidth = 2;
    canvas.drawLine(
      Offset(x, ground),
      Offset(x, ground - count * unit * scale),
      paint,
    );
    for (var i = 0; i <= count; i++) {
      final y = ground - i * unit * scale;
      final labeled = i % step == 0 || i == count;
      canvas.drawLine(Offset(x, y), Offset(x - (labeled ? 9 : 5), y), paint);
      if (!labeled) continue;
      final t = _text('$i', color: kStepAskingDeep);
      t.paint(canvas, Offset(x - 11 - t.width, y - t.height / 2));
    }
    final t = _text(short, color: kStepAskingDeep);
    t.paint(canvas, Offset(x - t.width, ground + 2));
  }

  // ------------------------------------------------------ wrong answer

  void _paintWrongAlong(
    Canvas canvas,
    double x0,
    double y,
    double scale,
    double width,
    bool fits,
  ) {
    final cm = spec.candidates[wrong]!;
    final end = fits ? x0 + cm * scale : width - 2;
    _wrongBar(canvas, Rect.fromLTRB(x0, y, math.max(end, x0 + 2), y + 12));
    if (!fits) _arrow(canvas, Offset(end, y + 6), const Offset(-1, 0));
    final t = _text(
      fits ? '$wrong would be this long' : '$wrong goes way past here',
      color: wrongInk,
    );
    final x = math.min(x0, math.max<double>(0, width - t.width));
    t.paint(canvas, Offset(x, y + 13));
  }

  void _paintWrongUp(
    Canvas canvas,
    double x,
    double ground,
    double scale,
    double top,
    bool fits,
  ) {
    final cm = spec.candidates[wrong]!;
    final end = fits ? ground - cm * scale : 2.0;
    _wrongBar(
      canvas,
      Rect.fromLTRB(x, math.min(end, ground - 2), x + 12, ground),
    );
    if (!fits) _arrow(canvas, Offset(x + 6, end), const Offset(0, 1));
    final t = TextPainter(
      text: TextSpan(
        text: fits ? '$wrong would be this tall' : '$wrong goes way past here',
        style: textStyle.copyWith(color: wrongInk),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: _wrongUpRoom - 32);
    final y = math.max(top, math.min(end, ground - t.height));
    t.paint(canvas, Offset(x + 16, y));
  }

  void _wrongBar(Canvas canvas, Rect rect) => canvas
    ..drawRect(rect, Paint()..color = wrongInk.withValues(alpha: 0.18))
    ..drawRect(rect, _line..color = wrongInk);

  /// An arrowhead at [tip]; [back] points from the tip into the bar.
  void _arrow(Canvas canvas, Offset tip, Offset back) {
    final side = Offset(back.dy, back.dx) * 10;
    final base = tip + back * 14;
    canvas.drawPath(
      Path()
        ..moveTo(tip.dx, tip.dy)
        ..lineTo(base.dx + side.dx, base.dy + side.dy)
        ..lineTo(base.dx - side.dx, base.dy - side.dy)
        ..close(),
      Paint()..color = wrongInk,
    );
  }

  TextPainter _text(String text, {Color? color}) => TextPainter(
    text: TextSpan(
      text: text,
      style: textStyle.copyWith(
        color: color ?? ink,
        fontWeight: color == null ? null : FontWeight.w700,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();

  // ---------------------------------------------------------- drawings

  void _paintGrownUp(Canvas canvas, Rect r) {
    Offset at(double x, double y) =>
        Offset(r.left + x * r.width, r.top + y * r.height);
    final limb = Paint()
      ..color = const Color(0xFF6B5B95)
      ..strokeWidth = r.width * 0.2
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawLine(at(0.38, 0.55), at(0.36, 0.96), limb)
      ..drawLine(at(0.62, 0.55), at(0.64, 0.96), limb)
      ..drawLine(at(0.24, 0.24), at(0.1, 0.5), limb)
      ..drawLine(at(0.76, 0.24), at(0.9, 0.5), limb)
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromPoints(at(0.22, 0.18), at(0.78, 0.58)),
          Radius.circular(r.width * 0.18),
        ),
        Paint()..color = const Color(0xFF4F9D8F),
      )
      ..drawCircle(
        at(0.5, 0.085),
        r.height * 0.08,
        Paint()..color = const Color(0xFFC98F65),
      );
  }

  void _paintFinger(Canvas canvas, Rect r) {
    final shape = RRect.fromRectAndCorners(
      r,
      topLeft: Radius.circular(r.width / 2),
      topRight: Radius.circular(r.width / 2),
    );
    canvas
      ..drawRRect(shape, Paint()..color = const Color(0xFFC98F65))
      ..drawRRect(shape, _line)
      ..drawOval(
        Rect.fromLTWH(
          r.left + r.width * 0.22,
          r.top + r.width * 0.16,
          r.width * 0.56,
          r.width * 0.7,
        ),
        Paint()..color = const Color(0xFFF6DCCB),
      );
    for (final f in [0.5, 0.56]) {
      final y = r.top + r.height * f;
      canvas.drawLine(
        Offset(r.left + r.width * 0.2, y),
        Offset(r.right - r.width * 0.2, y),
        _line..strokeWidth = 1,
      );
    }
  }

  void _paintObject(Canvas canvas, Rect r) {
    Rect part(double l, double t, double ri, double b) => Rect.fromLTRB(
      r.left + l * r.width,
      r.top + t * r.height,
      r.left + ri * r.width,
      r.top + b * r.height,
    );
    Path path(List<(double, double)> points) => Path()
      ..addPolygon([
        for (final (x, y) in points)
          Offset(r.left + x * r.width, r.top + y * r.height),
      ], true);
    void fill(Rect rect, Color color, {double radius = 0}) {
      final rr = RRect.fromRectAndRadius(rect, Radius.circular(radius));
      canvas
        ..drawRRect(rr, Paint()..color = color)
        ..drawRRect(rr, _line);
    }

    void fillPath(Path p, Color color) => canvas
      ..drawPath(p, Paint()..color = color)
      ..drawPath(p, _line);

    void wheel(double x, double size) {
      final c = Offset(r.left + x * r.width, r.bottom - size);
      canvas
        ..drawCircle(c, size, Paint()..color = const Color(0xFF3B4048))
        ..drawCircle(c, size * 0.45, Paint()..color = const Color(0xFFC9CED6));
    }

    switch (spec.object) {
      case SceneObject.bed:
        fill(part(0, 0, 0.04, 1), const Color(0xFFA97142));
        fill(part(0.96, 0.35, 1, 1), const Color(0xFFA97142));
        fill(part(0.04, 0.62, 0.96, 0.82), const Color(0xFFA97142));
        fill(part(0.04, 0.42, 0.96, 0.64), Colors.white, radius: 3);
        fill(part(0.06, 0.28, 0.24, 0.46), Colors.white, radius: 4);
        fill(part(0.3, 0.36, 0.96, 0.66), const Color(0xFF7FB2E5), radius: 3);
      case SceneObject.fork:
        fill(
          part(0.34, 0.36, 1, 0.64),
          const Color(0xFFC9CED6),
          radius: r.height * 0.14,
        );
        fill(part(0.2, 0.05, 0.36, 0.95), const Color(0xFFC9CED6), radius: 4);
        for (final y in [0.05, 0.31, 0.57, 0.83]) {
          fill(part(0, y, 0.22, y + 0.12), const Color(0xFFC9CED6));
        }
      case SceneObject.crayon:
        fillPath(
          path([(0, 0.5), (0.14, 0.2), (0.14, 0.8)]),
          const Color(0xFFE2574C),
        );
        fill(part(0.12, 0, 1, 1), const Color(0xFFE2574C), radius: 2);
        fill(part(0.24, 0, 0.9, 1), const Color(0xFFF08A80));
      case SceneObject.swimmingPool:
        fill(r, const Color(0xFF8ED2EE), radius: 4);
        for (final y in [0.25, 0.5, 0.75]) {
          canvas.drawLine(
            Offset(r.left + 4, r.top + y * r.height),
            Offset(r.right - 4, r.top + y * r.height),
            _line..color = Colors.white,
          );
        }
      case SceneObject.pictureBook:
        fill(r, const Color(0xFFF2B84B), radius: 3);
        fill(part(0, 0, 0.1, 1), const Color(0xFFD08F23));
        fill(part(0.22, 0.12, 0.9, 0.3), Colors.white, radius: 2);
        canvas.drawCircle(
          part(0.22, 0.4, 0.9, 0.9).center,
          r.width * 0.22,
          Paint()..color = const Color(0xFF4F9D8F),
        );
      case SceneObject.car:
        fillPath(
          path([(0.2, 0.45), (0.32, 0.02), (0.68, 0.02), (0.84, 0.45)]),
          const Color(0xFFBFE3F2),
        );
        fill(
          part(0, 0.42, 1, 0.84),
          const Color(0xFFE2574C),
          radius: r.height * 0.12,
        );
        wheel(0.2, r.height * 0.2);
        wheel(0.8, r.height * 0.2);
      case SceneObject.pencil:
        fillPath(
          path([(0, 0.5), (0.1, 0), (0.1, 1)]),
          const Color(0xFFF1D3A8),
        );
        fill(part(0.1, 0, 0.9, 1), const Color(0xFFF2C230));
        fill(part(0.9, 0, 0.94, 1), const Color(0xFFC9CED6));
        fill(part(0.94, 0, 1, 1), const Color(0xFFF08A9B), radius: 2);
      case SceneObject.doorway:
        fill(r, const Color(0xFF8A5A33));
        fill(part(0.09, 0.04, 0.91, 1), const Color(0xFFD9A066));
        fill(part(0.22, 0.12, 0.78, 0.44), const Color(0xFFE8BC8A));
        fill(part(0.22, 0.56, 0.78, 0.9), const Color(0xFFE8BC8A));
        canvas.drawCircle(
          part(0.8, 0.48, 0.88, 0.52).center,
          math.max(1.5, r.width * 0.035),
          Paint()..color = ink,
        );
      case SceneObject.paperClip:
        final wire = Paint()
          ..color = const Color(0xFF5A6B7D)
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(1.2, r.height * 0.11);
        for (final part in [
          part(0.03, 0.06, 0.97, 0.94),
          part(0.14, 0.26, 0.86, 0.74),
        ]) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(part, Radius.circular(part.height / 2)),
            wire,
          );
        }
      case SceneObject.schoolBus:
        fill(
          part(0, 0, 1, 0.86),
          const Color(0xFFF2B830),
          radius: r.height * 0.1,
        );
        for (var i = 0; i < 7; i++) {
          final x = 0.04 + i * 0.135;
          fill(part(x, 0.14, x + 0.1, 0.42), const Color(0xFFBFE3F2));
        }
        canvas.drawLine(
          Offset(r.left, r.top + 0.58 * r.height),
          Offset(r.right, r.top + 0.58 * r.height),
          _line,
        );
        wheel(0.18, r.height * 0.15);
        wheel(0.8, r.height * 0.15);
      case SceneObject.notebookPaper:
        fill(r, Colors.white);
        for (var i = 1; i < 12; i++) {
          final x = r.left + r.width * (0.1 + i * 0.072);
          canvas.drawLine(
            Offset(x, r.top + 1),
            Offset(x, r.bottom - 1),
            _line
              ..color = const Color(0xFF9CC3E6)
              ..strokeWidth = 1,
          );
        }
        canvas.drawLine(
          Offset(r.left + 1, r.top + r.height * 0.16),
          Offset(r.right - 1, r.top + r.height * 0.16),
          _line..color = const Color(0xFFE2574C),
        );
      case SceneObject.marker:
        fill(part(0, 0.3, 0.08, 0.7), const Color(0xFF3D6FB6), radius: 2);
        fill(part(0.06, 0.12, 0.16, 0.88), const Color(0xFFC9CED6));
        fill(part(0.16, 0, 1, 1), Colors.white, radius: 3);
        fill(part(0.84, 0, 1, 1), const Color(0xFF3D6FB6), radius: 3);
    }
  }

  @override
  bool shouldRepaint(_ScaleScenePainter old) =>
      old.spec != spec || old.wrong != wrong || old.ink != ink;
}
