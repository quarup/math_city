import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/presentation/theme/walkthrough_colors.dart';
import 'package:math_city/presentation/widgets/speech.dart';

/// Renders a [PositionalSceneSpec] as two objects placed in the named
/// spatial relation, so the K kid sees the scene rather than inferring the
/// position from prepositional phrases in the prompt.
///
/// The picture grows into [room] when the caller knows it. "Inside" is an
/// open box seen from the front, with the subject standing in it.
class PositionalScene extends StatelessWidget {
  const PositionalScene({required this.spec, this.room, super.key});

  final PositionalSceneSpec spec;

  /// The space the scene may fill, if known.
  final Size? room;

  static const double _smallest = 44;
  static const double _largest = 84;
  static const double _gap = 6;

  /// The size of an object that lets the whole scene fit [room], within
  /// limits; the caller scales the scene down if it is still too large.
  double _objectSize() {
    final space = room;
    if (space == null) return _smallest;
    // Height and width of the scene in object sizes, plus what its words
    // and the ring take.
    final (tall, wide, words) = switch (spec.relation) {
      PositionRelation.above || PositionRelation.below => (2.4, 1.4, 64.0),
      PositionRelation.beside => (1.2, 3.4, 34.0),
      PositionRelation.inside => (1.8, 3.6, 64.0),
    };
    return [
      (space.height - words) / tall,
      space.width / wide,
      _largest,
    ].reduce(math.min).clamp(_smallest, _largest);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final object = _objectSize();
    final labelStyle = (theme.textTheme.labelSmall ?? const TextStyle())
        .copyWith(fontSize: (object / 4).clamp(11, 16));

    final ring = markStroke(spec.subjectMark);
    final plainSubject = _Object(
      label: spec.subjectLabel,
      size: object,
      fill: theme.colorScheme.primary.withValues(alpha: 0.30),
      labelStyle: labelStyle,
    );
    // Walk-through: a ring round the subject.
    final subject = ring == null
        ? plainSubject
        : DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              border: Border.all(color: ring, width: 3),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
              child: plainSubject,
            ),
          );
    final reference = _Object(
      label: spec.referenceLabel,
      size: object,
      fill: theme.colorScheme.secondary.withValues(alpha: 0.20),
      labelStyle: labelStyle,
    );

    switch (spec.relation) {
      case PositionRelation.above:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            subject,
            const SizedBox(height: _gap),
            reference,
          ],
        );
      case PositionRelation.below:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            reference,
            const SizedBox(height: _gap),
            subject,
          ],
        );
      case PositionRelation.beside:
        return Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            reference,
            const SizedBox(width: _gap),
            subject,
          ],
        );
      case PositionRelation.inside:
        // No reference emoji: a box emoji next to the subject read as
        // "below". The drawn box holds the subject instead.
        final wall = object * 0.3;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomPaint(
              painter: _OpenBoxPainter(
                wall: wall,
                flap: object * _OpenBoxPainter.flapShare,
                edge: theme.colorScheme.onSurface,
              ),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  object * _OpenBoxPainter.flapShare + wall,
                  wall * 1.1,
                  object * _OpenBoxPainter.flapShare + wall,
                  wall * 0.3,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minWidth: object * 1.9),
                  child: Center(
                    widthFactor: 1,
                    heightFactor: 1,
                    child: subject,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),
            SpokenLabel(spec.referenceLabel, style: labelStyle),
          ],
        );
    }
  }
}

/// An open cardboard box seen from the front: the back wall, the floor,
/// ceiling and sides leading to it, and a flap folded out on either side.
class _OpenBoxPainter extends CustomPainter {
  const _OpenBoxPainter({
    required this.wall,
    required this.flap,
    required this.edge,
  });

  /// Width of a flap, in object sizes.
  static const double flapShare = 0.42;

  /// How far the back wall is set in from the front opening.
  final double wall;
  final double flap;
  final Color edge;

  static const Color _back = Color(0xFFF3E3C8);
  static const Color _floor = Color(0xFFE6CBA0);
  static const Color _side = Color(0xFFC79F6B);
  static const Color _ceiling = Color(0xFFB98F5B);
  static const Color _flap = Color(0xFFE0BF92);

  @override
  void paint(Canvas canvas, Size size) {
    final front = Rect.fromLTRB(flap, 0, size.width - flap, size.height);
    final back = Rect.fromLTRB(
      front.left + wall,
      front.top + wall * 0.8,
      front.right - wall,
      // Deep enough for the subject's name to stand on the floor.
      front.bottom - wall * 1.7,
    );
    final line = Paint()
      ..color = edge
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 2;
    void face(Color color, List<Offset> corners) {
      final path = Path()..addPolygon(corners, true);
      canvas
        ..drawPath(path, Paint()..color = color)
        ..drawPath(path, line);
    }

    face(_back, [
      back.topLeft,
      back.topRight,
      back.bottomRight,
      back.bottomLeft,
    ]);
    face(_ceiling, [
      front.topLeft,
      front.topRight,
      back.topRight,
      back.topLeft,
    ]);
    face(_floor, [
      back.bottomLeft,
      back.bottomRight,
      front.bottomRight,
      front.bottomLeft,
    ]);
    face(_side, [
      front.topLeft,
      back.topLeft,
      back.bottomLeft,
      front.bottomLeft,
    ]);
    face(_side, [
      front.topRight,
      back.topRight,
      back.bottomRight,
      front.bottomRight,
    ]);
    final drop = wall * 0.5;
    face(_flap, [
      front.topLeft,
      Offset(1, front.top + drop),
      Offset(1, front.bottom - drop * 0.4),
      front.bottomLeft,
    ]);
    face(_flap, [
      front.topRight,
      Offset(size.width - 1, front.top + drop),
      Offset(size.width - 1, front.bottom - drop * 0.4),
      front.bottomRight,
    ]);
  }

  @override
  bool shouldRepaint(_OpenBoxPainter old) =>
      old.wall != wall || old.flap != flap || old.edge != edge;
}

/// Emoji glyph for each object the positional generator can name. A
/// K-age pre-reader can't decode a labelled rectangle — the picture has
/// to BE the object. Falls back to the labelled box for unknown labels.
const Map<String, String> _emojiFor = {
  'butterfly': '🦋',
  'flower': '🌸',
  'cat': '🐱',
  'chair': '🪑',
  'toy': '🧸',
  'box': '📦',
  'lamp': '💡',
  'bed': '🛏️',
  'bird': '🐦',
  'tree': '🌳',
  'dog': '🐶',
  'sofa': '🛋️',
  'doll': '🪆',
  'teddy bear': '🧸',
  'pencil': '✏️',
  'case': '👝',
};

class _Object extends StatelessWidget {
  const _Object({
    required this.label,
    required this.size,
    required this.fill,
    required this.labelStyle,
  });

  final String label;

  /// The emoji's font size.
  final double size;
  final Color fill;
  final TextStyle labelStyle;

  @override
  Widget build(BuildContext context) {
    final emoji = _emojiFor[label];
    final name = SpokenLabel(
      label,
      style: labelStyle,
      textAlign: TextAlign.center,
    );
    if (emoji != null) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: TextStyle(fontSize: size, height: 1.15)),
          name,
        ],
      );
    }
    return Container(
      width: size * 2,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: fill,
        border: Border.all(
          color: Theme.of(context).colorScheme.onSurface,
          width: 1.2,
        ),
      ),
      child: name,
    );
  }
}
