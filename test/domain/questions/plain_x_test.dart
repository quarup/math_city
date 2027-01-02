import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/domain/questions/generator_registry.dart';

void main() {
  test('one x is written "x", never "1x"', () {
    final registry = GeneratorRegistry.defaultRegistry();
    final oneX = RegExp(r'(?<![\d.,/])1[xy](?![a-z])');
    for (final id in registry.implementedConceptIds) {
      for (var seed = 0; seed < 150; seed++) {
        final q = registry.generate(id, random: Random(seed));
        final steps = q.steps ?? const [];
        final texts = [
          q.prompt,
          q.correctAnswer,
          ...q.distractors,
          ...q.explanation,
          for (final s in steps) ...[
            s.prompt,
            s.answer,
            ...s.distractors,
            if (s.diagram case WorkBoardSpec(:final lines))
              for (final line in lines) line.text,
          ],
        ];
        for (final t in texts) {
          expect(t, isNot(matches(oneX)), reason: '$id, seed $seed');
        }
      }
    }
  });
}
