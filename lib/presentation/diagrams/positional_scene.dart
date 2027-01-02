import 'package:flutter/material.dart';
import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/presentation/theme/walkthrough_colors.dart';
import 'package:math_city/presentation/widgets/speech.dart';

/// Renders a [PositionalSceneSpec] as two labelled rectangles placed in
/// the named spatial relation, so the K kid sees the scene rather than
/// inferring the position from prepositional phrases in the prompt.
class PositionalScene extends StatelessWidget {
  const PositionalScene({
    required this.spec,
    this.subjectSize = const Size(70, 32),
    this.referenceSize = const Size(120, 48),
    this.gap = 6,
    super.key,
  });

  final PositionalSceneSpec spec;
  final Size subjectSize;
  final Size referenceSize;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final subjectStyle = theme.colorScheme.primary;
    final referenceStyle = theme.colorScheme.secondary;
    final labelStyle =
        theme.textTheme.labelSmall ?? const TextStyle(fontSize: 11);
    final edge = theme.colorScheme.onSurface;

    final ring = markStroke(spec.subjectMark);
    final plainSubject = _Box(
      label: spec.subjectLabel,
      size: subjectSize,
      fill: subjectStyle.withValues(alpha: 0.30),
      edge: edge,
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
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              child: plainSubject,
            ),
          );
    final reference = _Box(
      label: spec.referenceLabel,
      size: referenceSize,
      fill: referenceStyle.withValues(alpha: 0.20),
      edge: edge,
      labelStyle: labelStyle,
    );

    switch (spec.relation) {
      case PositionRelation.above:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            subject,
            SizedBox(height: gap),
            reference,
          ],
        );
      case PositionRelation.below:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            reference,
            SizedBox(height: gap),
            subject,
          ],
        );
      case PositionRelation.beside:
        return Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            reference,
            SizedBox(width: gap),
            subject,
          ],
        );
      case PositionRelation.inside:
        // The reference grows into a labelled container with the subject
        // box inside it — stacking both centred boxes printed the two
        // labels on top of each other.
        return Container(
          width: referenceSize.width + 48,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: referenceStyle.withValues(alpha: 0.20),
            border: Border.all(color: edge, width: 1.2),
          ),
          // No reference EMOJI here: drawing a box emoji next to the
          // subject stacked the two pictures and read as "below". The
          // bordered container itself plays the box/case, with the
          // subject emoji visibly inside it.
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SpokenLabel(spec.referenceLabel, style: labelStyle),
              SizedBox(height: gap),
              subject,
            ],
          ),
        );
    }
  }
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

class _Box extends StatelessWidget {
  const _Box({
    required this.label,
    required this.size,
    required this.fill,
    required this.edge,
    required this.labelStyle,
  });

  final String label;
  final Size size;
  final Color fill;
  final Color edge;
  final TextStyle labelStyle;

  @override
  Widget build(BuildContext context) {
    final emoji = _emojiFor[label];
    if (emoji != null) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 44)),
          SpokenLabel(label, style: labelStyle, textAlign: TextAlign.center),
        ],
      );
    }
    return Container(
      width: size.width,
      height: size.height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: fill,
        border: Border.all(color: edge, width: 1.2),
      ),
      child: SpokenLabel(label, style: labelStyle, textAlign: TextAlign.center),
    );
  }
}
