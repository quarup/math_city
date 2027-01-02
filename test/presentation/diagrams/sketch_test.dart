import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/domain/questions/generator_registry.dart';
import 'package:math_city/presentation/diagrams/diagram_renderer.dart';
import 'package:math_city/presentation/diagrams/sketch.dart';

void main() {
  final registry = GeneratorRegistry.defaultRegistry();

  for (final id in const [
    'area_triangle',
    'area_parallelogram',
    'area_trapezoid',
    'parallel_lines_transversal',
  ]) {
    testWidgets('every step of $id has a sketch that fits', (tester) async {
      for (var seed = 0; seed < 40; seed++) {
        final steps = registry.generate(id, random: Random(seed)).steps!;
        for (final step in steps) {
          final spec = step.diagram! as SketchSpec;
          await tester.pumpWidget(
            MaterialApp(
              home: Center(child: DiagramRenderer(spec: spec)),
            ),
          );
          expect(tester.takeException(), isNull);
          final size = tester.getSize(find.byType(Sketch));
          expect(size.width, 300);
          expect(size.height, lessThan(260));
          for (final line in spec.caption) {
            expect(find.text(line.text), findsOneWidget);
          }
        }
      }
    });
  }
}
