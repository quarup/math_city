import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:math_city/domain/questions/generator_registry.dart';
import 'package:math_city/domain/questions/question_source.dart';

import '../../support/bundled_questions.dart';

void main() {
  final bundled = loadBundledQuestions();
  final source = QuestionSource(
    registry: GeneratorRegistry.defaultRegistry(),
    datasetByConcept: bundled,
  );

  test('a bundled place-value question never repeats the asked digit', () {
    for (final id in const [
      'place_value_2digit',
      'place_value_3digit',
      'place_value_multidigit',
    ]) {
      expect(
        source.datasetPoolSize(id),
        greaterThan(bundled[id]!.length ~/ 2),
      );
      for (var seed = 0; seed < 400; seed++) {
        final q = source.generate(id, random: Random(seed));
        final number = RegExp(
          r'\d{2,}',
        ).firstMatch(q.prompt.replaceAll(',', ''))![0]!;
        expect(
          q.correctAnswer.allMatches(number).length,
          1,
          reason: q.prompt,
        );
      }
    }
  });

  test('a bundled decimal rounding says why', () {
    for (final item in bundled['round_decimals']!) {
      final q = QuestionSource.fromDataset(item);
      final number = RegExp(r'\d+\.\d+').firstMatch(q.prompt)?[0];
      if (number == null || q.explanation.length < 2) continue;
      expect(
        q.explanation.first,
        contains(
          double.parse(number) > double.parse(q.correctAnswer)
              ? 'round down'
              : 'round up',
        ),
        reason: q.prompt,
      );
    }
  });
}
