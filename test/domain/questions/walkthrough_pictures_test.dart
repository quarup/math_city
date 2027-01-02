import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/domain/questions/generator_registry.dart';

void main() {
  final registry = GeneratorRegistry.defaultRegistry();

  test('proportional_relationship keeps one scale through its steps', () {
    for (var seed = 0; seed < 100; seed++) {
      final q = registry.generate(
        'proportional_relationship',
        random: Random(seed),
      );
      final plots = [
        q.diagram! as ScatterPlotSpec,
        for (final step in q.steps!) step.diagram! as ScatterPlotSpec,
      ];
      expect(
        {for (final p in plots) (p.maxX, p.maxY, p.yTickStep)},
        hasLength(1),
        reason: 'seed $seed',
      );
    }
  });

  test('a multiplication row that is typed whole shows one ?', () {
    for (var seed = 0; seed < 100; seed++) {
      final q = registry.generate(
        'mult_2digit_by_2digit',
        random: Random(seed),
      );
      for (final step in q.steps!) {
        final spec = step.diagram! as ColumnArithmeticSpec;
        for (final line in spec.workLines) {
          if (line.digits.contains('?')) {
            expect(line.digits.trim(), '?', reason: 'seed $seed');
          }
        }
      }
    }
  });
}
