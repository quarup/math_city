import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:math_city/domain/questions/diagram_spec.dart';
import 'package:math_city/domain/questions/generator_registry.dart';
import 'package:math_city/presentation/diagrams/scale_scene.dart';

/// Every object `estimate_length` asks about, with its two step pictures.
Map<SceneObject, List<ScaleSceneSpec>> _scenes() {
  final registry = GeneratorRegistry.defaultRegistry();
  return {
    for (var seed = 0; seed < 200; seed++)
      ...() {
        final q = registry.generate('estimate_length', random: Random(seed));
        final specs = [
          for (final s in q.steps!) s.diagram! as ScaleSceneSpec,
        ];
        return {specs.first.object: specs};
      }(),
  };
}

void main() {
  final scenes = _scenes();

  test('every object is drawn, at the size the question says', () {
    expect(scenes.keys.toSet(), SceneObject.values.toSet());
    for (final specs in scenes.values) {
      for (final spec in specs) {
        expect(spec.candidates, hasLength(4));
        expect(spec.candidates.values, contains(spec.lengthCm));
      }
    }
  });

  testWidgets('paints every object with every wrong answer', (tester) async {
    for (final specs in scenes.values) {
      for (final spec in specs) {
        for (final answer in [
          null,
          ...spec.candidates.keys.where(
            (a) => spec.candidates[a] != spec.lengthCm,
          ),
        ]) {
          for (final width in [300.0, 358.0]) {
            await tester.pumpWidget(
              MaterialApp(
                home: Center(
                  child: SizedBox(
                    width: width,
                    child: ScaleScene(spec: spec, missed: [?answer]),
                  ),
                ),
              ),
            );
            expect(tester.takeException(), isNull);
          }
        }
      }
    }
  });
}
