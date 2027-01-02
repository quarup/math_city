import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:math_city/domain/questions/generator_registry.dart';
import 'package:math_city/presentation/diagrams/diagram_renderer.dart';

void main() {
  test('pictures with tappable words bring up the hint, others do not', () {
    final registry = GeneratorRegistry.defaultRegistry();
    bool hint(String id) =>
        hasSpokenLabels(registry.generate(id, random: Random(1)).diagram!);
    expect(hint('order_three_objects_length'), isTrue);
    expect(hint('positional_words'), isTrue);
    expect(hint('transformations_translation'), isFalse);
  });
}
